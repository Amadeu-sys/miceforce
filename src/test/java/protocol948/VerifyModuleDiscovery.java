package org.luaj.vm2.lib;

import mfserver.main.*;import mfserver.util.*;import veritabani.*;
import io.netty.channel.embedded.EmbeddedChannel;
import java.nio.file.*;import java.nio.charset.StandardCharsets;import java.util.*;import java.util.concurrent.*;

/** Proves file-only installation, command loading and live removal without a module DB row. */
public class VerifyModuleDiscovery {
 static void check(boolean value,String why){if(!value)throw new AssertionError(why);}
 static void write(Path file,String code)throws Exception{Files.write(file,code.getBytes(StandardCharsets.UTF_8));}
 public static void main(String[] args)throws Exception{
  MFServer server=new MFServer();MFServer.instance=server;MFServer.channel=new EmbeddedChannel();
  MFServer.colMiniOyun=null;
  MFServer.colCommandLog=VerifyLuaApi.jdbcProxy(com.mongodb.client.MongoCollection.class,(o,m,a)->null);
  String name="autolua"+UUID.randomUUID().toString().replace("-","");
  Path file=Paths.get("minigames",name+".lua"),suffix=Paths.get("minigames",name+"2.lua");
  Path mixed=Paths.get("minigames",name.toUpperCase(Locale.ROOT)+"case.LUA");
  Path nested=Files.createTempDirectory(Paths.get("minigames"),"ignored-discovery-");
  Path nestedLua=nested.resolve(name+"nested.lua");
  VerifyLuaApi.ControlRoom running=new VerifyLuaApi.ControlRoom(server);
  try{
   Room deferred=new Room(server,"en-#"+name);check(deferred.LUAFile==null,"Room created before file exists");
   write(file,"generation=1; function eventLoop() end");write(suffix,"generation=22");write(mixed,"generation=33");write(nestedLua,"generation=99");
   server.update_modules();
   Room villagePlus=new Room(server,"en-#village+");
   check("villageplus".equals(villagePlus.LuaKey)&&"minigames/villageplus.lua".equals(villagePlus.LUAFile)&&villagePlus.is801Room&&!villagePlus.autoNewGame&&villagePlus.noShaman,"Village+ keeps its own Lua and social-room engine");
   check("villageplus".equals(new Room(server,"en-#village+2").LuaKey),"Village+ numbered room resolves alias");
   check("minigames/villageplus.lua".equals(new Room(server,"en-#villageplus").LUAFile),"Canonical Village+ room keeps its selected module");
   check(ModuleRooms.discover(deferred)&&deferred.isMinigame&&deferred.LUAFile.equals("minigames/"+name+".lua"),"Existing room discovers a later file on next arrival");
   check(MFServer.MINIGAMES.containsKey(name)&&MFServer.MINIGAMES.get(name).path.equals("minigames/"+name+".lua"),"File discovered without Mongo collection/registration");
   check(!MFServer.MINIGAMES.containsKey(name+"nested"),"Only the single root directory is scanned");
   Room route=new Room(server,"en-#"+name+"1");
   check(route.isMinigame&&name.equals(route.LuaKey)&&route.LUAFile.equals("minigames/"+name+".lua"),"New room resolves newly placed file");
   route=new Room(server,"es-#"+name+"2");check((name+"2").equals(route.LuaKey),"Exact/longest module wins over numeric prefix");
   route=new Room(server,"es-#"+name.toUpperCase(Locale.ROOT)+"case");check(route.isMinigame&&route.LUAFile.equals("minigames/"+mixed.getFileName()),"Case-insensitive name preserves actual filename");
   VerifyLuaApi.Client player=new VerifyLuaApi.Client(server,"AutoloadTest",99222);player.room=running;player.kullanici.yetki=10;
   running.clients.put("AutoloadTest",player);running.clients_p.put(99222,player);
   new Command(player).command("module "+name);
   LUA_THREAD worker=running.l_room.t;check(worker.startup.await(5,TimeUnit.SECONDS)&&worker.startupError==null&&running.l_room.global.get("generation").toint()==1,"/module loads file without registration");
   write(file,"generation=2; function eventLoop() end");check(running.reloadLua().startsWith("Lua recargado")&&running.l_room.global.get("generation").toint()==2,"Hot reload reads file-only module update");
   L_Room lua=running.l_room;check(LuaData.getFileOwner(lua).equals("module:minigames/"+name+".lua"),"New module has its own persistent-data namespace");
   server.rooms.put("test",running);String listing=ModuleRooms.list(server);
   check(listing.contains("<VP>#"+name+" <BL>: 1")&&!listing.endsWith("\n"),"List discovers files and shows live player count with existing colors/spacing");
   Files.delete(file);listing=ModuleRooms.list(server);
   check(!MFServer.MINIGAMES.containsKey(name)&&!listing.contains("<VP>#"+name+" <BL>"),"Removing file removes discovery entry");
   check(lua==running.l_room&&lua.t.isAlive()&&lua.global.get("generation").toint()==2,"A running room is not stopped by directory discovery");
   check(LuaData.getFileOwner(lua).equals("module:minigames/"+name+".lua"),"Running data namespace remains stable after file removal");
   System.out.println("LUA_DISCOVERY_OK noDatabaseRow=true room=true moduleCommand=true hotReload=true case=true longestMatch=true listCounts=true removal=true");
  }finally{
   if(running.l_room!=null){LUA_THREAD t=running.l_room.t;t.interrupted=true;t.interrupt();t.join(2000);running.closeLua();}
   Files.deleteIfExists(file);Files.deleteIfExists(suffix);Files.deleteIfExists(mixed);Files.deleteIfExists(nestedLua);Files.deleteIfExists(nested);MFServer.refreshModuleFiles();
  }
  System.exit(0);
 }
}
