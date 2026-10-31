package org.luaj.vm2.lib;

import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.*;
import org.luaj.vm2.*;
import org.luaj.vm2.lib.jse.JsePlatform;
import mfserver.main.*;
import mfserver.util.*;
import io.netty.channel.embedded.EmbeddedChannel;

/** Reproduces startup I/O completing before the first map notification. */
public final class VerifyPowersStartup {
    public static void main(String[] args) throws Exception {
        Path source=Paths.get(args[0]);
        com.google.gson.JsonObject files=new com.google.gson.JsonParser().parse(new String(Files.readAllBytes(source.toAbsolutePath().getParent().getParent().resolve("data/powers/initial-files.json")),StandardCharsets.UTF_8)).getAsJsonObject().getAsJsonObject("files");
        MFServer server=new MFServer();MFServer.channel=new EmbeddedChannel();
        VerifyLuaApi.ControlRoom game=new VerifyLuaApi.ControlRoom(server);game.name="EN-#powers";game.outname="#powers";game.LUAFile="minigames/powers.lua";game.Map=new VanillaMap(1);
        VerifyLuaApi.Client player=new VerifyLuaApi.Client(server,"Idekas",1);player.room=game;game.clients.put("Idekas",player);game.clients_p.put(1,player);
        final long[] clock={1792857600000L},roundStart={clock[0]},changedAt={clock[0]};final int[] seconds={120},maps={0};final boolean[] customMap={false};List<String> messages=new ArrayList<>();
        VerifyLuaApi.LuaRoom lua=new VerifyLuaApi.LuaRoom(game){
            void newGame(String code,Boolean flipped,int perm,String title){
                game.Map=new mfserver.util.map();game.Map.id=(code==null||code.equals("null"))?1:Integer.parseInt(code.replace("@",""));game.Map.xml="<C/>";game.Map.name="Test";
                if(code!=null&&!code.equals("null"))customMap[0]=true;
                seconds[0]=120;roundStart[0]=changedAt[0]=clock[0];maps[0]++;t.events.add(new Event("eventNewGame"));
            }
            void setGameTime(int time,boolean add){seconds[0]=time;changedAt[0]=clock[0];}
            void playerVictory(String name){}
            void chatMessage(String message,String target){messages.add(message);}
            public void loadPlayerData(String name){t.events.add(new Event("eventPlayerDataLoaded",new LuaValue[]{LuaValue.valueOf(name),LuaValue.valueOf("")}));}
            public void savePlayerData(String name,String value){}
            public synchronized boolean requestLuaFile(int id,String value){if(value==null)t.events.add(new Event("eventFileLoaded",new LuaValue[]{LuaValue.valueOf(""+id),LuaValue.valueOf(files.get(""+id).getAsString())}));return true;}
        };
        game.l_room=lua;LUA_THREAD worker=new LUA_THREAD(lua,null);Globals globals=JsePlatform.standardGlobals(lua);lua.global=globals;lua.playerList=lua.getPlayerList();
        VerifyLuaApi.script(globals,"__clock=1792857600000;os.time=function() return __clock end");
        try(java.io.InputStream input=Files.newInputStream(source)){globals.load(input,"@powers-startup","t",globals).call();}
        lua.newGame("null",false,-1,""); // LUA_THREAD starts the initial round after chunk.call().
        if(args.length>1&&args[1].equals("priority")){
            for(Event event:worker.events)if("eventNewGame".equals(event.fonksiyon)){worker.events.remove(event);worker.events.addFirst(event);break;}
        }
        for(int tick=0;tick<120;tick++){
            clock[0]=1792857600000L+500*tick;globals.set("__clock",LuaValue.valueOf((double)clock[0]));
            VerifyUno.drain(worker,globals);
            globals.get("eventLoop").call(LuaValue.valueOf(clock[0]-roundStart[0]),LuaValue.valueOf(Math.max(0,seconds[0]*1000-(clock[0]-changedAt[0]))));
        }
        long glitches=messages.stream().filter(m->m.contains("EVT_L")).count();
        System.out.println("POWERS_STARTUP maps="+maps[0]+" EVT_L="+glitches+" mapFirst="+(args.length>1&&args[1].equals("priority")));
        VerifyLuaApi.check(customMap[0],"Powers advances from bootstrap to a prepared map");
        VerifyLuaApi.check(glitches==0,"Original module startup must avoid a premature round warning");
    }
}


