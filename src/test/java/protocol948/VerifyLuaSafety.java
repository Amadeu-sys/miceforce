package org.luaj.vm2.lib;

import mfserver.main.*;
import mfserver.util.*;
import org.luaj.vm2.*;
import org.luaj.vm2.lib.jse.JsePlatform;
import io.netty.channel.embedded.EmbeddedChannel;
import java.util.concurrent.atomic.AtomicReference;

/** Bounded adversarial inputs only; no real database/account writes. */
public final class VerifyLuaSafety {
 static void check(boolean ok,String message){if(!ok)throw new AssertionError(message);}
 static void script(Globals g,String code){g.load(code,"@lua-safety").call();}
 public static void main(String[]args)throws Exception{
  MFServer server=new MFServer();MFServer.instance=server;MFServer.channel=new EmbeddedChannel();
  VerifyLuaApi.ControlRoom room=new VerifyLuaApi.ControlRoom(server);
  L_Room lua=new L_Room(room);room.l_room=lua;LUA_THREAD worker=new LUA_THREAD(lua,null);
  Globals g=JsePlatform.standardGlobals(lua);lua.global=g;
  script(g,"assert(io==nil and package==nil and require==nil and loadfile==nil and dofile==nil and luajava==nil); assert(os.execute==nil and os.exit==nil and os.getenv==nil); assert(debug.sethook==nil and debug.getregistry==nil)");
  script(g,"assert(string.rep('x',-1)=='');assert(string.rep('',2147483647)=='');assert(string.rep('ab',3,':')=='ab:ab:ab');assert(not pcall(string.rep,'xx',2147483647)); assert(not pcall(string.rep,'x',8388609)); assert(not pcall(table.unpack,{},-2147483648,2147483647)); assert(not pcall(string.byte,string.rep('a',65537),1,65537)); assert(table.concat({[2147483647]='end'},'',2147483647,2147483647)=='end')");
  script(g,"local s=string.rep('a',4194305);assert(not pcall(function()return s..s end)); assert(not pcall(function()return table.concat({s,s}) end)); assert(not pcall(function()return string.gsub(string.rep('a',1024),'a*a*a*a*a*a*a*a*a*b','') end)); local function recurse(n)return 1+recurse(n+1)end; assert(not pcall(recurse,0)); assert(('ok'):upper()=='OK')");
  script(g,"string.upper=function() return 'poisoned' end; assert(string.upper('ok')=='poisoned' and ('ok'):upper()=='poisoned')");
  check(!MFServer.checkValidXML("<!DOCTYPE C [<!ENTITY external SYSTEM 'file:///lua-safety-no-file'>]><C>&external;</C>"),"DOCTYPE/external entities rejected without IO");
  check(MFServer.checkValidXML("<C><P/><Z><S/><D/><O/></Z></C>"),"Ordinary module XML remains valid");
  try{lua.newGame("999999999999999999999999",null,-1,"test");throw new AssertionError("oversized map id accepted");}catch(LuaError expected){}
  L_Room second=new L_Room(new VerifyLuaApi.ControlRoom(server));new LUA_THREAD(second,null);Globals other=JsePlatform.standardGlobals(second);
  script(other,"assert(string.upper('ok')=='OK' and ('ok'):upper()=='OK'); assert(getmetatable('')=='string')");
  AtomicReference<Throwable> race=new AtomicReference<>();
  Thread firstVM=new Thread(()->{try{script(g,"for i=1,1000 do assert(('ok'):upper()=='poisoned') end");}catch(Throwable error){race.set(error);}});
  Thread secondVM=new Thread(()->{try{script(other,"for i=1,1000 do assert(('ok'):upper()=='OK') end");}catch(Throwable error){race.set(error);}});
  firstVM.start();secondVM.start();firstVM.join(2000);secondVM.join(2000);
  check(!firstVM.isAlive()&&!secondVM.isAlive()&&race.get()==null,"Concurrent VMs retain their own primitive string methods");
  script(g,"assert(not pcall(string.find,string.rep('a',10000),string.rep('a',5000)..'b',1,true))");
  LuaTable hostObject=LuaValue.tableOf(new LuaValue[]{LuaValue.valueOf("id"),LuaValue.valueOf(77),LuaValue.valueOf("x"),LuaValue.valueOf(10)});
  room.objectList.put(77,hostObject);script(g,"tfm.get.room.objectList[77].x=99");check(hostObject.get("x").toint()==10,"Object list is a snapshot, not a mutable host table");
  try{lua.bindKeyboard("Account",Integer.MAX_VALUE,true,true);throw new AssertionError("invalid key accepted");}catch(LuaError expected){}
  tracking(room,"currentJoints").add(7);lua.removeJoint(7);check(!tracking(room,"currentJoints").contains(7),"Removed joint releases tracking");
  tracking(room,"currentPhysicObjects").add(7);lua.removePhysicObject(7,"");check(!tracking(room,"currentPhysicObjects").contains(7),"Removed global ground releases tracking");
  for(int i=0;i<4096;i++)tracking(room,"currentPhysicObjects").add(i);
  try{lua.addPhysicObject(9000,0,0,new LuaTable(),"");throw new AssertionError("unbounded grounds accepted");}catch(LuaError expected){}
  tracking(room,"currentPhysicObjects").clear();
  try{L_Room.packLog(new String(new char[40000]));throw new AssertionError("UTF null bytes undercounted");}catch(LuaError expected){}
  VerifyLuaApi.Client account=new VerifyLuaApi.Client(server,"Account",8001);server.clients.put("Account",account);
  account.kullanici.esyalar.put("1",new veritabani.Nesne(Integer.MAX_VALUE,false));
  try{lua.giveConsumables("Account",1,1);throw new AssertionError("overflow reward accepted");}catch(LuaError expected){}
  check(account.kullanici.esyalar.get("1").sayi==Integer.MAX_VALUE,"Rejected grant leaves inventory intact");
  L_Room untrusted=new L_Room(room,true);untrusted.developer="Account";new LUA_THREAD(untrusted,null);
  check(!untrusted.checkStaff()&&!untrusted.checkStaff(true),"Tribe Lua does not inherit packaged-module privileges");
  for(int i=0;i<2000;i++)lua.eventKeyboard("Spam",32,true,0,0);
  check(worker.events.size()==1024,"Client event queue bounded");worker.events.clear();
  for(int i=0;i<5000;i++){int id=lua.addImage("test.png","!0",0,0,"");lua.removeImage(id,"");}
  check(lua.img_list.isEmpty(),"Removed images release tracking");
  lua.addImage("test.png","!0",0,0,"A",44);lua.addImage("test.png","!0",0,0,"B",44);
  lua.removeImage(44,"A");check(lua.img_list.contains(44),"Shared id remains tracked for B");lua.removeImage(44,"B");check(!lua.img_list.contains(44),"Last target removal releases id");
  try{lua.deleteConsumable("Nobody",1,-1);throw new AssertionError("negative deletion accepted");}catch(LuaError expected){}
  try{lua.giveConsumables("Nobody",1,-1);throw new AssertionError("negative reward accepted");}catch(LuaError expected){}
  try{veritabani.LuaData.validatePlayerData("Test",new String(new char[65001]));throw new AssertionError("oversized player save accepted");}catch(LuaError expected){}
  try{veritabani.LuaData.validatePlayerData("Test",String.join("",java.util.Collections.nCopies(30000,"€")));throw new AssertionError("UTF8 TEXT overflow accepted");}catch(LuaError expected){}
  AtomicReference<Throwable> stopped=new AtomicReference<>();
  Thread executing=new Thread(()->{try{script(g,"while true do pcall(function() local n=0;while true do n=n+1 end end) end");}catch(Throwable error){stopped.set(error);}},"Lua safety interrupt");
  executing.setDaemon(true);executing.start();Thread.sleep(50);worker.interrupted=true;executing.join(2000);
  check(!executing.isAlive()&&stopped.get() instanceof LimiterLib.ScriptInterruptException,"pcall cannot swallow shutdown");
  worker.interrupted=false;stopped.set(null);
  Thread protectedCall=new Thread(()->{try{script(g,"while true do xpcall(function()while true do end end,function(e)return e end) end");}catch(Throwable error){stopped.set(error);}},"Lua safety xpcall");
  protectedCall.setDaemon(true);protectedCall.start();Thread.sleep(50);worker.interrupted=true;protectedCall.join(2000);
  check(!protectedCall.isAlive()&&stopped.get() instanceof LimiterLib.ScriptInterruptException,"xpcall cannot swallow shutdown");
  worker.interrupted=false;server.threads.add(worker);room.closeLua();
  check(!server.threads.contains(worker)&&worker.interrupted&&worker.events.isEmpty(),"Close releases supervisor and queue");
  second.room.closeLua();
  VerifyLuaApi.ControlRoom failedRoom=new VerifyLuaApi.ControlRoom(server);
  L_Room failing=new L_Room(failedRoom){@Override public void sendError(Exception error){}};failedRoom.l_room=failing;
  LUA_THREAD2 failingWorker=new LUA_THREAD2(failing,"error('intentional startup rejection')");server.threads.add(failingWorker);failingWorker.start();failingWorker.join(3000);
  check(!failingWorker.isAlive()&&failedRoom.l_room==null&&!server.threads.contains(failingWorker),"Interactive startup failure cleans room and supervisor");
  if(args.length>0&&args[0].equals("--storage"))verifyStorage();
  System.out.println("LUA_SAFETY_OK sandbox=true strings=true patterns=true recursion=true isolation=true queue=true images=true inventory=true persistence=true interruption=true cleanup=true");
 }
 @SuppressWarnings("unchecked")
 static java.util.Set<Integer> tracking(Room room,String field)throws Exception{
  java.lang.reflect.Field value=Room.class.getDeclaredField(field);value.setAccessible(true);return (java.util.Set<Integer>)value.get(room);
 }
 static void verifyStorage()throws Exception{
  javax.sql.DataSource original=MFServer.DS;
  try(java.sql.Connection connection=java.sql.DriverManager.getConnection("jdbc:mysql://127.0.0.1:3306/game?useSSL=false&allowPublicKeyRetrieval=true","root","")){
   // This connection-local table shadows the real table; it vanishes on close.
   try(java.sql.Statement statement=connection.createStatement()){
    statement.executeUpdate("CREATE TEMPORARY TABLE minigames (minioyun TEXT NOT NULL,isim TEXT NOT NULL,veri TEXT NOT NULL) CHARACTER SET utf8mb4");
    statement.executeUpdate("INSERT INTO minigames VALUES ('scope','Player','old1'),('scope','Player','old2'),('other','Player','untouched')");
   }
   java.sql.Connection lease=(java.sql.Connection)java.lang.reflect.Proxy.newProxyInstance(VerifyLuaSafety.class.getClassLoader(),new Class[]{java.sql.Connection.class},(p,m,a)->{
    if(m.getName().equals("close"))return null;
    try{return m.invoke(connection,a);}catch(java.lang.reflect.InvocationTargetException error){throw error.getCause();}
   });
   MFServer.DS=VerifyLuaApi.jdbcProxy(javax.sql.DataSource.class,(p,m,a)->m.getName().equals("getConnection")?lease:null);
   veritabani.LuaData.savePlayerData("Player","new","scope");veritabani.LuaData.savePlayerData("Player","new","scope");
   veritabani.LuaData.savePlayerData("NewPlayer","first","scope");veritabani.LuaData.savePlayerData("NewPlayer","second","scope");
   try(java.sql.Statement statement=connection.createStatement();java.sql.ResultSet result=statement.executeQuery("SELECT COUNT(*),SUM(minioyun='scope' AND isim='Player' AND veri='new'),SUM(isim='NewPlayer' AND veri='second'),SUM(minioyun='other' AND veri='untouched') FROM minigames")){
    result.next();check(result.getInt(1)==4&&result.getInt(2)==2&&result.getInt(3)==1&&result.getInt(4)==1,"Repeated saves stop duplicate growth, update old duplicates, preserve other scopes");
   }
   check(veritabani.LuaData.readPlayerData("NewPlayer","scope").equals("second"),"Latest player save is readable");
  }finally{MFServer.DS=original;}
  System.out.println("LUA_STORAGE_OK temporaryTable=true duplicateGrowth=false unrelatedScopesUntouched=true");
 }
}
