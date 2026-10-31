package org.luaj.vm2.lib;

import mfserver.main.*;import mfserver.util.*;
import io.netty.channel.embedded.EmbeddedChannel;
import java.nio.file.*;import java.nio.charset.StandardCharsets;import java.util.*;

/** Run in an isolated working directory; no real configuration/database is used. */
public class VerifyLuaEvents {
 static void check(boolean ok,String why){if(!ok)throw new AssertionError(why);}
 static void write(Path file,String code)throws Exception{Files.write(file,code.getBytes(StandardCharsets.UTF_8));}
 public static void main(String[]args)throws Exception{
  if(Files.exists(Paths.get("src")))throw new IllegalStateException("Use an isolated test directory");
  Files.createDirectories(Paths.get("minigames"));Files.createDirectories(Paths.get("events"));Files.createDirectories(Paths.get("data"));
  Path config=Paths.get("data/lua-events.json");byte[] previous=Files.exists(config)?Files.readAllBytes(config):null;
  Path event=Paths.get("events/discovery-event.lua"),bad=Paths.get("events/invalid-event.lua"),game=Paths.get("minigames/discovery-game.lua");
  MFServer server=new MFServer();MFServer.instance=server;MFServer.channel=new EmbeddedChannel();MFServer.colMiniOyun=null;
  VerifyLuaApi.ControlRoom room=new VerifyLuaApi.ControlRoom(server);
  try{
   write(config,"{\"active\":[]}");write(event,"eventLoaded=true; function eventLoop() end");write(game,"gameLoaded=true");
   server.update_modules();
   check(MFServer.MINIGAMES.containsKey("discovery-game")&&!MFServer.MINIGAMES.containsKey("discovery-event"),"Events never enter minigame discovery");
   check(MFServer.luaEventNames().contains("discovery-event")&&MFServer.activeLuaEventNames().isEmpty(),"Copied event is discovered but inactive");
   check(!ModuleRooms.list(server).contains("discovery-event")&&new Room(server,"en-#discovery-event").LUAFile==null,"Events cannot be listed or loaded as minigames");
   check(!room.startNextLuaEvent(),"No event executes before activation");
   MFServer.setLuaEventActive("discovery-event",true);check(MFServer.activeLuaEventNames().contains("discovery-event"),"Explicit activation");
   check(new String(Files.readAllBytes(config),StandardCharsets.UTF_8).contains("discovery-event"),"Activation persists");
   server.update_modules();check(MFServer.nextActiveLuaEvent().equals("discovery-event"),"Activation survives configuration reload");
   check(room.startNextLuaEvent(),"Existing event runner starts selected event");
   long until=System.currentTimeMillis()+3000;
   while(System.currentTimeMillis()<until&&(room.l_room==null||room.l_room.global==null||!room.l_room.global.get("eventLoaded").toboolean()))Thread.sleep(5);
   check(room.l_room!=null&&room.l_room.t instanceof LUA_THREAD2&&room.l_room.global.get("eventLoaded").toboolean()&&room.l_room.eventAd.equals("discovery-event"),"Real event code and event identity");
   check(veritabani.LuaData.getFileOwner(room.l_room).equals("event:discovery-event"),"Event data is isolated from minigame/author data at startup");
   L_Room current=room.l_room;MFServer.setLuaEventActive("discovery-event",false);
   check(MFServer.nextActiveLuaEvent()==null&&current==room.l_room&&current.t.isAlive(),"Disabling prevents future launches without killing current round");
   write(bad,"function broken(");byte[] saved=Files.readAllBytes(config);
   try{MFServer.setLuaEventActive("invalid-event",true);throw new AssertionError("Invalid event activated");}catch(org.luaj.vm2.LuaError expected){}
   check(MFServer.activeLuaEventNames().isEmpty()&&Arrays.equals(saved,Files.readAllBytes(config)),"Invalid activation preserves configuration");
   try{MFServer.luaEventPath("../outside");throw new AssertionError("Traversal allowed");}catch(java.io.IOException expected){}
   System.out.println("LUA_EVENTS_OK separate=true hiddenFromMinigames=true inactiveByDefault=true explicitActivation=true persistent=true realRunner=true invalidRejected=true");
  }finally{
   if(room.l_room!=null){LUA_THREAD t=room.l_room.t;t.interrupted=true;t.interrupt();t.join(2000);room.closeLua();}
   Files.deleteIfExists(event);Files.deleteIfExists(bad);Files.deleteIfExists(game);
   if(previous==null)Files.deleteIfExists(config);else Files.write(config,previous);
  }
  System.exit(0);
 }
}
