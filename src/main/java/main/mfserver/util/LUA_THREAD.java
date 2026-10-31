/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package mfserver.util;

import org.luaj.vm2.Globals;
import org.luaj.vm2.LuaError;
import org.luaj.vm2.LuaValue;
import org.luaj.vm2.lib.L_Room;
import org.luaj.vm2.lib.jse.JsePlatform;
import veritabani.SRC;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Iterator;
import java.util.List;
import java.util.concurrent.BlockingDeque;
import java.util.concurrent.LinkedBlockingDeque;
import java.util.concurrent.TimeUnit;

/**
 * @author sevendr
 */
public class LUA_THREAD extends Thread {

    public L_Room l_room;
    public volatile boolean interrupted;
    public volatile long time;
    public final BlockingDeque<Event> events = new LinkedBlockingDeque<>(1024);
    public List<Event> events2 = Collections.synchronizedList(new ArrayList<Event>());
    private SRC cb;
    public int limit=0;
    public String developer="";
    private long nextSlowEventLog;
    private org.luaj.vm2.Prototype prepared;
    public final java.util.concurrent.CountDownLatch startup = new java.util.concurrent.CountDownLatch(1);
    public volatile String startupError;
    private final java.util.concurrent.atomic.AtomicLong droppedEvents = new java.util.concurrent.atomic.AtomicLong();
    private volatile long nextQueueWarning;
    /** Nonblocking backpressure for client-driven events and asynchronous callbacks. */
    public boolean enqueue(Event event) {
        if (interrupted) return false;
        if (events.offer(event)) return true;
        droppedEvents.incrementAndGet();
        long now = System.nanoTime();
        if (now >= nextQueueWarning) {
            nextQueueWarning = now + TimeUnit.SECONDS.toNanos(10);
            java.util.logging.Logger.getLogger(LUA_THREAD.class.getName()).warning("Lua event queue full; discarded=" + droppedEvents.get());
        }
        return false;
    }

    private void logSlowEvent(String event, long started) {
        long elapsed = System.nanoTime() - started;
        long now = System.nanoTime();
        if (elapsed < TimeUnit.MILLISECONDS.toNanos(30) || now < nextSlowEventLog) return;
        nextSlowEventLog = now + TimeUnit.SECONDS.toNanos(10);
        java.util.logging.Logger.getLogger(LUA_THREAD.class.getName()).info(
                "Lua slow event module=" + l_room.room.LUAFile + " room=" + l_room.room.name
                        + " event=" + event + " elapsedMs=" + TimeUnit.NANOSECONDS.toMillis(elapsed));
    }

    public LUA_THREAD(L_Room l_room, SRC cb) {
        this.l_room = l_room;
        // Publish before start(): top-level script code may create timers.
        l_room.t = this;
        this.time = System.currentTimeMillis();
        this.cb = cb;
        this.limit=15_000;
    }

    public LUA_THREAD(L_Room room, SRC cb, org.luaj.vm2.Prototype prepared) {
        this(room, cb);
        this.prepared = prepared;
    }

    public static org.luaj.vm2.Prototype compileFile(String file) throws IOException {
        java.nio.file.Path path = mfserver.main.MFServer.luaSourcePath(file);
        if (java.nio.file.Files.size(path) > 8L * 1024 * 1024) throw new IOException("Lua file exceeds 8 MiB: " + file);
        try (java.io.InputStream input = java.nio.file.Files.newInputStream(path)) {
            return org.luaj.vm2.compiler.LuaC.instance.compile(input, "@" + file);
        }
    }

    private void failedStartup(Exception error) {
        startupError = error.toString();
        L_Room failed = this.l_room;
        if (failed != null && failed.room != null && failed.room.l_room == failed) {
            mfserver.main.Room owner = failed.room;
            owner.closeLua();
            owner.isMinigame = false;
            owner.server.threads.remove(this);
        }
        startup.countDown();
    }

    public void processTimers(long now) {
        if (interrupted) return;
        ArrayList<Event> snapshot;
        synchronized (events2) {
            snapshot = new ArrayList<>(events2);
        }
        for (Event event : snapshot) {
            if (interrupted) return;
            synchronized (events2) {
                if (!events2.contains(event) || event.deadline > now) continue;
                if (event.loop) event.deadline = now + event.time;
                else events2.remove(event);
            }
            // User callbacks may cancel this/another timer or create one.
            // Never iterate the live list while invoking user code.
            event.fonk.invoke(event.degerler);
            if (interrupted) break;
        }
    }


    @Override
    public void run() {
        try { runScript(); }
        finally {
            L_Room active = this.l_room;
            // An explicit stop may belong to reloadLua, which owns cleanup after join().
            if (!interrupted && active != null && active.room != null && active.room.l_room == active) active.room.closeLua();
            startup.countDown();
        }
    }

    private void runScript() {
        this.setName("LUA Thread " + this.l_room.toString());
        boolean hasLoop = false;
        l_room.playerList=l_room.getPlayerList();

        this.time = System.currentTimeMillis();
        Globals globals = JsePlatform.standardGlobals(this.l_room);

        try {

            this.l_room.global = globals;
            LuaValue chunk = new org.luaj.vm2.LuaClosure(prepared != null ? prepared : compileFile(this.l_room.room.LUAFile), globals);
            prepared = null;

            this.time = System.currentTimeMillis();

            try {
                chunk.call();
            } catch (Exception ex) {
                if (interrupted) return;
                java.util.logging.Logger.getLogger(LUA_THREAD.class.getName()).log(
                        java.util.logging.Level.WARNING, "Lua module failed to start: " + l_room.room.LUAFile, ex);
                // this.l_room.sendLuaMessage(ex.getMessage());
                failedStartup(ex);
                // this.l_room.sendError(ex.getMessage());
                return;

            }

        } catch (Exception ex) {
            if (interrupted) return;
            java.util.logging.Logger.getLogger(LUA_THREAD.class.getName()).log(
                    java.util.logging.Level.WARNING, "Lua module failed to compile/load: " + l_room.room.LUAFile, ex);
            this.l_room.sendLuaMessage(ex.getMessage());
            failedStartup(ex);
            return;
        }
        if (!this.l_room.custom) {

                this.l_room.room.NewRound();

        }
        if (cb != null) cb.onResult(null);
        this.cb = null;
        startup.countDown();
        LuaValue loop = globals.get("eventLoop");

        hasLoop = loop != LuaValue.NIL;
        this.time = System.currentTimeMillis();

        l_room.playerList=l_room.getPlayerList();
        long lastLoop = 0;
        int eventCount = 0;
        while (!l_room.get_interrupted()) {
            try {
                l_room.playerList=l_room.getPlayerList();
                while (!l_room.get_interrupted()) {
                    if (eventCount++ > 50)
                        break;
                    processTimers(System.currentTimeMillis());
                    Event event = events.poll(5, TimeUnit.MILLISECONDS);
                    if (event == null)
                        break;
                    LuaValue fonk = this.l_room.global.get(event.fonksiyon);
                    if (!fonk.isnil()) {
                        long eventStarted = System.nanoTime();
                        fonk.invoke(event.degerler);
                        logSlowEvent(event.fonksiyon, eventStarted);
                    }

                }
                if (hasLoop && System.currentTimeMillis() - lastLoop >= this.l_room.eventMs) {
                    l_room.isLooping=true;
                    LuaValue[] l = this.l_room.room.getRoundTime2();
                    long loopStarted = System.nanoTime();
                    loop.call(l[0], l[1]);
                    logSlowEvent("eventLoop", loopStarted);
                    lastLoop = System.currentTimeMillis();
                    l_room.isLooping=false;
                }
                this.l_room.call_count.set(0);
                this.time = System.currentTimeMillis();
                eventCount = 0;
            } catch (Exception ex) {
                if (interrupted) return;
                this.l_room.sendError(ex);

                break;
            }
        }
        if (!interrupted && this.l_room != null && this.l_room.room != null
                && this.l_room.room.l_room == this.l_room) {
            this.l_room.room.closeLua();
        }

    }

}
