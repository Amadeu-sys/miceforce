package org.luaj.vm2.lib;

import java.nio.file.*;
import java.util.*;
import org.luaj.vm2.*;
import org.luaj.vm2.lib.jse.JsePlatform;
import mfserver.main.*;
import mfserver.util.*;
import io.netty.channel.embedded.EmbeddedChannel;

/** Loads the imported UNO unchanged against real API bindings, without database writes. */
public final class VerifyUno {
    public static void main(String[] args) throws Exception {
        MFServer server=new MFServer(); MFServer.channel=new EmbeddedChannel();
        VerifyLuaApi.ControlRoom game=new VerifyLuaApi.ControlRoom(server);
        game.name="EN-#uno";game.outname="#uno";game.LUAFile="minigames/uno.lua";
        game.Map=null; // A fresh production room has no map before module initialization.
        List<String> maps=new ArrayList<>(),messages=new ArrayList<>();
        for(int i=0;i<2;i++){
            VerifyLuaApi.Client client=new VerifyLuaApi.Client(server,i==0?"Idekas":"Opponent",i+1);
            client.room=game;game.clients.put(client.kullanici.isim,client);game.clients_p.put(i+1,client);
        }
        VerifyLuaApi.LuaRoom lua=new VerifyLuaApi.LuaRoom(game){
            void newGame(String code,Boolean flipped,int perm,String title){maps.add(code);}
            public void loadPlayerData(String name){t.events.add(new Event("eventPlayerDataLoaded",new LuaValue[]{LuaValue.valueOf(name),LuaValue.valueOf("")}));}
            public void savePlayerData(String name,String data){}
            void chatMessage(String message,String name){messages.add(message);}
        };
        game.l_room=lua;LUA_THREAD worker=new LUA_THREAD(lua,null);
        Globals globals=JsePlatform.standardGlobals(lua);lua.global=globals;lua.playerList=lua.getPlayerList();
        VerifyLuaApi.script(globals,"__unoNow=1792857600000; os.time=function() return __unoNow end");
        VerifyLuaApi.script(globals,"assert(tfm.get.room.currentMap==0 and tfm.get.room.xmlMapInfo==nil)");
        try(java.io.InputStream input=Files.newInputStream(Paths.get(args[0]))){globals.load(input,"@minigames/uno.lua","t",globals).call();}
        drain(worker,globals);
        VerifyLuaApi.check(!maps.isEmpty()&&maps.get(0).startsWith("<C>"),"UNO requests its embedded map");
        game.Map=new VanillaMap(1);game.Map.xml=maps.get(0);globals.get("eventNewGame").call();drain(worker,globals);
        for(int tick=0;tick<16;tick++){
            globals.set("__unoNow",LuaValue.valueOf(1792857600000d+tick*500));
            globals.get("eventLoop").call(LuaValue.valueOf(tick*500),LuaValue.valueOf(120000-tick*500));drain(worker,globals);
        }
        VerifyLuaApi.script(globals,"local r=tfm.get.room; local mt=getmetatable(r); mt.__index=function(t,k) if k=='customUnoField' then return 42 end end; assert(r.playerList.Idekas and r.name=='en-#uno' and r.customUnoField==42); r.localValue='kept'; assert(r.localValue=='kept')");
        game.Map.id=9876;
        VerifyLuaApi.script(globals,"assert(tfm.get.room.currentMap==9876, 'Room map became stale after metatable replacement')");
        VerifyLuaApi.Client owner=(VerifyLuaApi.Client)game.clients.get("Idekas");int before=owner.packets.size();
        globals.get("eventTextAreaCallback").invoke(LuaValue.varargsOf(new LuaValue[]{LuaValue.valueOf(4001),LuaValue.valueOf("Idekas"),LuaValue.valueOf("menu")}));
        VerifyLuaApi.check(owner.packets.size()>before,"UNO menu emits interface packets");
        VerifyLuaApi.script(globals,"assert(PLAYER.Idekas and PLAYER.Opponent, 'UNO players missing'); assert(not ERROR, 'UNO stopped')");
        for(String message:messages)VerifyLuaApi.check(!message.contains("[ERROR]"),"UNO reported: "+message);
        System.out.println("UNO_RUNTIME_OK players=2 embeddedMap=true loops=16 menu=true messages="+messages.size());
    }
    static void drain(LUA_THREAD worker,Globals globals){
        Event event;int count=0;
        while((event=worker.events.poll())!=null){if(++count>200)throw new AssertionError("Unbounded UNO events");LuaValue callback=globals.get(event.fonksiyon);if(callback.isfunction())callback.invoke(event.degerler);}
    }
}
