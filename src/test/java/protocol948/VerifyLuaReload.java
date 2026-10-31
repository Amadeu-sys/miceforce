package org.luaj.vm2.lib;

import mfserver.main.*;import mfserver.util.*;import veritabani.*;
import io.netty.channel.embedded.EmbeddedChannel;
import java.nio.file.*;import java.nio.charset.StandardCharsets;import java.util.*;import java.util.concurrent.*;

public class VerifyLuaReload {
 static void check(boolean ok,String why){if(!ok)throw new AssertionError(why);}
 static void write(Path file,String code)throws Exception{Files.write(file,code.getBytes(StandardCharsets.UTF_8));}
 static boolean packet(VerifyLuaApi.Client p,int a,int b){return p.packets.stream().anyMatch(x->x.length>=2&&(x[0]&255)==a&&(x[1]&255)==b);}
 public static void main(String[]args)throws Exception{
  MFServer server=new MFServer();MFServer.instance=server;MFServer.channel=new EmbeddedChannel();
  for(String file:args)LUA_THREAD.compileFile(file);
  Path source=Files.createTempFile(Paths.get("minigames"),"reload-regression-",".lua");
  String moduleName=source.getFileName().toString().replace(".lua","");
  Path legacy=Paths.get(MFServer.moduleFile(moduleName+"-legacy"));
  Path legacyOld=Files.createTempFile(Paths.get("minigames"),"legacy-input-",".lua");
  VerifyLuaApi.ControlRoom room=new VerifyLuaApi.ControlRoom(server),other=new VerifyLuaApi.ControlRoom(server);
  MiniOyun prior=MFServer.MINIGAMES.get(moduleName);
  try{
   String initial="generation=1; system.newTimer(function() end,1000,true); ui.addTextArea(717,'old',nil,0,0,50,20); system.bindKeyboard('ReloadTest',32,true,true); system.bindMouse('ReloadTest',true); tfm.exec.addShamanObject(1,20,30); function eventLoop() end";
   write(source,initial);room.LUAFile=source.toString();other.LUAFile=source.toString();
   MiniOyun registry=new MiniOyun();registry.moduleName=moduleName;registry.path=source.toString();registry.owner="Idekas";registry.luaCode="generation=999";
   write(legacyOld,"generation=7");
   MiniOyun imported=new MiniOyun();imported.moduleName=moduleName+"-legacy";imported.path=legacyOld.toString();imported.luaCode="generation=999";
   List<MiniOyun> records=Arrays.asList(registry,imported);
   MFServer.colMiniOyun=VerifyLuaApi.jdbcProxy(com.mongodb.client.MongoCollection.class,(obj,m,a)->{
    if(m.getName().equals("updateOne"))return com.mongodb.client.result.UpdateResult.acknowledged(1,1L,null);
    if(m.getName().equals("find"))return VerifyLuaApi.jdbcProxy(com.mongodb.client.FindIterable.class,(o,f,args2)->{
     if(f.getName().equals("iterator")){Iterator<MiniOyun> it=records.iterator();return VerifyLuaApi.jdbcProxy(com.mongodb.client.MongoCursor.class,(c,q,aa)->q.getName().equals("hasNext")?it.hasNext():q.getName().equals("next")?it.next():null);}return null;
    });return null;
   });
   server.update_modules();check(new String(Files.readAllBytes(source),StandardCharsets.UTF_8).equals(initial),"DB cannot overwrite an existing file");
   check(Files.exists(legacy)&&new String(Files.readAllBytes(legacy),StandardCharsets.UTF_8).equals("generation=7"),"Missing canonical file imported from its previous file, not DB code");write(legacy,"generation=8");server.update_modules();check(new String(Files.readAllBytes(legacy),StandardCharsets.UTF_8).equals("generation=8"),"Migration never overwrites canonical edits");
   check(registry.path.equals(MFServer.moduleFile(moduleName))&&imported.path.equals(MFServer.moduleFile(imported.moduleName))&&registry.luaCode==null,"Every registration uses the single directory, without cached code");
   VerifyLuaApi.Client player=new VerifyLuaApi.Client(server,"ReloadTest",99155);player.room=room;
   room.clients.put("ReloadTest",player);room.clients_p.put(99155,player);
   room.create_lua(ignored->{});other.create_lua(ignored->{});
   LUA_THREAD first=room.l_room.t,untouched=other.l_room.t;
   check(first.startup.await(5,TimeUnit.SECONDS)&&first.startupError==null,"First script starts");
   check(untouched.startup.await(5,TimeUnit.SECONDS)&&untouched.startupError==null,"Other room starts");
   L_Room old=room.l_room;check(!first.events2.isEmpty()&&old.text_list.contains(717),"Old timers/UI exist");
   player.kullanici.yetki=1;new Command(player).command("reloadlua");check(room.l_room==old&&!first.interrupted,"Ordinary account cannot reload a module");
   write(source,"function invalid(");String result=room.reloadLua();
   check(room.l_room==old&&first.isAlive()&&!first.interrupted,"Syntax error preserves previous execution");
   check(result.contains(source.toString())&&result.contains("1"),"Compilation diagnostic includes file/line");
   write(source,"generation=2; function eventLoop() end");player.packets.clear();result=room.reloadLua();
   check(result.startsWith("Lua recargado")&&room.l_room!=old&&room.l_room.global.get("generation").toint()==2,"Edited file runs without restarting server/player");
   check(!first.isAlive()&&first.events.isEmpty()&&first.events2.isEmpty()&&!server.threads.contains(first),"Previous execution fully stopped and timers/queue/registry cleaned");
   check(packet(player,29,22)&&packet(player,29,2)&&packet(player,29,3)&&packet(player,4,8),"Old textarea, keyboard, mouse and object removed");
   check(other.l_room.t==untouched&&untouched.isAlive()&&other.l_room.global.get("generation").toint()==1,"Other room is untouched");
   // Stop a busy Lua callback cooperatively, rather than starting overlapping VMs.
   write(source,"generation=3; function eventLoop() while true do end end");result=room.reloadLua();check(result.startsWith("Lua recargado"),"Busy-callback fixture started");
   LUA_THREAD busy=room.l_room.t;Thread.sleep(30);write(source,"generation=4; function eventLoop() end");result=room.reloadLua();check(result.startsWith("Lua recargado")&&!busy.isAlive(),"Busy old Lua stops before replacement");
   Files.delete(source);L_Room last=room.l_room;result=room.reloadLua();check(room.l_room==last&&last.t.isAlive(),"Missing file leaves running module intact");
   write(source,"generation=5; ui.addTextArea(718,'failed',nil,0,0,40,20); error('startup regression')");
   result=room.reloadLua();check(result.contains("Error al inicializar")&&result.contains("startup regression")&&room.l_room==null,"Runtime initialization failure is explicit and cleaned up");
   write(source,"generation=6; function eventLoop() end");result=room.reloadLua();check(result.startsWith("Lua recargado")&&room.l_room.global.get("generation").toint()==6,"A corrected module can be reloaded after startup failure");
   try{LUA_THREAD.compileFile("src/main/java/anything.lua");throw new AssertionError("Outside source allowed");}catch(java.io.IOException expected){}
   try{MFServer.luaSourcePath("minigames/local/old.lua");throw new AssertionError("Nested source allowed");}catch(java.io.IOException expected){}
   System.out.println("LUA_RELOAD_OK fileAuthority=true legacyImportOnce=true invalidKeepsOld=true cleanup=true otherRoomsUntouched=true busyStop=true missingKeepsOld=true");
  }finally{
   for(Room target:Arrays.asList(room,other))if(target.l_room!=null){LUA_THREAD t=target.l_room.t;t.interrupted=true;t.interrupt();t.join(2000);target.closeLua();}
   Files.deleteIfExists(source);Files.deleteIfExists(legacy);Files.deleteIfExists(legacyOld);MFServer.MINIGAMES.remove(moduleName+"-legacy");if(prior==null)MFServer.MINIGAMES.remove(moduleName);else MFServer.MINIGAMES.put(moduleName,prior);
  }
  System.exit(0);
 }
}
