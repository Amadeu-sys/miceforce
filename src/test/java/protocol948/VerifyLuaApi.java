package org.luaj.vm2.lib;

import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import mfserver.main.*;
import mfserver.net.*;
import mfserver.util.*;
import org.luaj.vm2.*;
import org.luaj.vm2.lib.jse.JsePlatform;
import veritabani.Kullanici;
import java.util.*;

/** Executes Lua against real bindings; no database or server socket required. */
public class VerifyLuaApi {
    static void check(boolean ok, String reason) {
        if (!ok) throw new AssertionError(reason);
    }
    static class Client extends PlayerConnection {
        final List<byte[]> packets = new ArrayList<>();
        Client(MFServer server, String name, int id) {
            super(new ClientHandler(server, "127.0.0.1"), new EmbeddedChannel());
            kullanici = new Kullanici(); kullanici.isim = name; kullanici.code = id;
            Lang = "ES"; LangByte = 2; state = ConnectionState.LOGINED;
        }
        public void sendPacket(ByteBuf packet) {
            byte[] bytes = new byte[packet.readableBytes()]; packet.readBytes(bytes);
            packet.release(); packets.add(bytes);
        }
        ByteBufInputStream last() {
            return new ByteBufInputStream(Unpooled.wrappedBuffer(packets.get(packets.size()-1)), true);
        }
    }
    static class LuaRoom extends L_Room {
        String printed;
        int consumableId, consumableAmount;
        LuaRoom(Room room) { super(room); }
        public void sendError(LuaError error) { throw error; }
        public void sendError(Exception error) { throw new AssertionError(error); }
        public void sendLuaMessage(String message) { printed = message; }
        public void giveConsumables(String name, int id, int amount) {
            check(name.equals("Alice"), "Consumables target");
            consumableId = id; consumableAmount = amount;
        }
    }
    static void script(Globals g, String source) { g.load(source, "@lua-api-regression").call(); }

    static void verifyLuaInterfaceLayers(MFServer server) throws Exception {
        ControlRoom game=new ControlRoom(server);Client player=new Client(server,"InterfacePlayer",67);
        game.clients.put("InterfacePlayer",player);player.room=game;
        LuaRoom lua=new LuaRoom(game);game.l_room=lua;new LUA_THREAD(lua,null);
        Globals globals=JsePlatform.standardGlobals(lua);lua.global=globals;
        String html="<a href='event:shop_button'><font size='50'>  </font></a>";
        for(String fixed:new String[]{"true","false","nil"}){
            globals.get("ui").get("addTextArea").invoke(LuaValue.varargsOf(new LuaValue[]{
                    LuaValue.valueOf(123),LuaValue.valueOf(html),LuaValue.valueOf("InterfacePlayer"),
                    LuaValue.valueOf(-70000),LuaValue.valueOf(70000),LuaValue.valueOf(32),LuaValue.valueOf(30),
                    LuaValue.valueOf(0x324650),LuaValue.valueOf(0x010203),LuaValue.valueOf(.85),
                    fixed.equals("nil")?LuaValue.NIL:LuaValue.valueOf(fixed.equals("true"))}));
            try(ByteBufInputStream in=player.last()){
                check(in.readUnsignedShort()==29*256+20&&in.readInt()==123&&in.readUTF().equals(html),"Textarea callback HTML is transmitted unchanged");
                check(Packet.readEncoded(in)==-70000&&Packet.readEncoded(in)==70000&&Packet.readEncoded(in)==32&&Packet.readEncoded(in)==30,"Textarea geometry follows native encoded fields");
                check(in.readInt()==0x324650&&in.readInt()==0x010203&&in.readUnsignedByte()==85,"Textarea colors and fractional opacity");
                check(in.readBoolean()==!fixed.equals("true")&&in.available()==0,"Lua fixedPos is inverse of native scrolling-layer flag: "+fixed);
            }
        }
        script(globals,"tfm.exec.addImage('flag.png','~10',292,88,'InterfacePlayer',1,1,0,1,0.5,0.5)");
        try(ByteBufInputStream in=player.last()){
            check(in.readUnsignedShort()==29*256+19,"Lua image opcode");in.readInt();
            check(in.readUTF().equals("flag.png")&&in.readUnsignedByte()==10&&in.readInt()==10&&in.readInt()==292&&in.readInt()==88,"~ images select the same fixed container as fixedPos=true textareas");
            for(float expected:new float[]{1,1,0,1,.5f,.5f})check(in.readFloat()==expected,"Image transform fields");
            check(!in.readBoolean()&&in.available()==0,"Image fade flag and packet boundary");
        }
        globals.get("ui").get("updateTextArea").invoke(LuaValue.varargsOf(new LuaValue[]{LuaValue.valueOf(123),LuaValue.valueOf(html),LuaValue.valueOf("InterfacePlayer")}));
        try(ByteBufInputStream in=player.last()){
            check(in.readUnsignedShort()==29*256+21&&in.readInt()==123&&in.readUTF().equals(html)&&in.available()==0,"Textarea updates preserve callback and identifier");
        }
        script(globals,"ui.removeTextArea(123,'InterfacePlayer')");
        try(ByteBufInputStream in=player.last()){
            check(in.readUnsignedShort()==29*256+22&&in.readInt()==123&&in.available()==0,"Textarea removal identifier");
        }
        System.out.println("LUA_INTERFACE_LAYERS_OK fixed=true native=false imageType=10 html=unchanged");
        script(globals,"spawned=tfm.exec.addShamanObject(1,120,230,0,0,0,false,{contactListener=true})");
        check(globals.get("spawned").toint()>0,"Modern shaman object options table returns an object ID");
        try(ByteBufInputStream in=player.last()){
            check(in.readUnsignedShort()==5*256+20&&in.readInt()==globals.get("spawned").toint(),"Powers emit an object spawn, not just their cooldown image");
            for(int expected:new int[]{1,120,230,0,0,0})check(Packet.readEncoded(in)==expected,"Power object fields");
            check(in.readBoolean()&&in.readUnsignedByte()==1&&in.readUnsignedByte()==0&&in.available()==0,"Contact listener reaches native spawn flag");
        }
        script(globals,"plain=tfm.exec.addShamanObject(1,125,235,0,0,0,false)");
        try(ByteBufInputStream in=player.last()){
            in.readUnsignedShort();in.readInt();for(int i=0;i<6;i++)Packet.readEncoded(in);
            check(!in.readBoolean(),"Omitted options retain the default contact flag");
        }
        System.out.println("LUA_SHAMAN_OPTIONS_OK table=true contactListener=true spawn=true");
    }

    static void verifyPlayerCollision(MFServer server) throws Exception {
        ControlRoom game=new ControlRoom(server);Client alpha=new Client(server,"CollisionA",7),beta=new Client(server,"CollisionB",8);
        game.clients.put("CollisionA",alpha);game.clients.put("CollisionB",beta);alpha.room=game;beta.room=game;
        LuaRoom lua=new LuaRoom(game);game.l_room=lua;new LUA_THREAD(lua,null);Globals globals=JsePlatform.standardGlobals(lua);lua.global=globals;
        script(globals,"tfm.exec.setPlayerCollision('CollisionA',1)");
        check(Arrays.equals(alpha.packets.get(0),new byte[]{(byte)144,43,7,1,0,0}),"Collision default independent binary fixture");
        check(Arrays.equals(alpha.packets.get(0),beta.packets.get(0)),"Collision changes reach every client");
        script(globals,"tfm.exec.setPlayerCollision('CollisionA',-1,513,278)");
        try(ByteBufInputStream in=alpha.last()){
            check(in.readUnsignedShort()==144*256+43&&Packet.readEncoded(in)==7&&Packet.readEncoded(in)==-1&&Packet.readEncoded(in)==513&&Packet.readEncoded(in)==278&&in.available()==0,"Custom collision masks and signed mode use encoded fields");
        }
        int count=alpha.packets.size();script(globals,"tfm.exec.setPlayerCollision('Missing',1)");
        try{script(globals,"tfm.exec.setPlayerCollision('CollisionA',6)");throw new AssertionError("Invalid collision mode accepted");}catch(LuaError expected){}
        check(alpha.packets.size()==count,"Unknown players and invalid modes send nothing");
    }

    static void verifyForumDeathmatch(MFServer server, java.nio.file.Path source) throws Exception {
        ControlRoom game=new ControlRoom(server);game.name="EN-#deathmatch";game.outname="#deathmatch";game.LUAFile="minigames/deathmatch.lua";
        game.Map=new VanillaMap(1);List<String> maps=new ArrayList<>();
        Client owner=new Client(server,"Idekas",1),other=new Client(server,"Opponent",2);
        for(Client client:new Client[]{owner,other}){client.room=game;game.clients.put(client.kullanici.isim,client);game.clients_p.put(client.kullanici.code,client);}
        LuaRoom lua=new LuaRoom(game){
            void newGame(String code,Boolean flipped,int perm,String title){maps.add(code);}
            public void loadPlayerData(String name){t.events.add(new Event("eventPlayerDataLoaded",new LuaValue[]{LuaValue.valueOf(name),LuaValue.valueOf("")}));}
            public void savePlayerData(String name,String value){}
            void chatMessage(String message,String name){}
            public synchronized boolean requestLuaFile(int id,String value){
                if(value==null)t.events.add(new Event("eventFileLoaded",new LuaValue[]{LuaValue.valueOf(Integer.toString(id)),LuaValue.valueOf("")}));return true;
            }
        };
        game.l_room=lua;LUA_THREAD worker=new LUA_THREAD(lua,null);Globals globals=JsePlatform.standardGlobals(lua);lua.global=globals;lua.playerList=lua.getPlayerList();
        script(globals,"os.time=function() return 1792857600000 end");
        try(java.io.InputStream input=globals.finder.findResource(source.toAbsolutePath().toString())){globals.load(input,"@deathmatch-forum","t",globals).call();}
        Event event;while((event=worker.events.poll())!=null){LuaValue callback=globals.get(event.fonksiyon);if(callback.isfunction())callback.invoke(event.degerler);}
        check(!maps.isEmpty(),"Forum deathmatch requests a map");globals.get("eventNewGame").call();
        for(int tick=0;tick<14;tick++)globals.get("eventLoop").call(LuaValue.valueOf(tick*500),LuaValue.valueOf(120000-tick*500));
        owner.packets.clear();other.packets.clear();
        globals.get("eventKeyboard").invoke(LuaValue.varargsOf(new LuaValue[]{LuaValue.valueOf("Idekas"),LuaValue.valueOf(32),LuaValue.TRUE,LuaValue.valueOf(100),LuaValue.valueOf(300)}));
        boolean cannon=false;
        for(byte[] bytes:owner.packets)if(bytes.length>6&&(bytes[0]&255)==5&&(bytes[1]&255)==20){
            try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(bytes),true)){in.readUnsignedShort();in.readInt();if(Packet.readEncoded(in)==17)cannon=true;}
        }
        check(cannon&&!other.packets.isEmpty(),"Space shoots a cannon visible to both players after countdown");
        System.out.println("FORUM_DEATHMATCH_OK players=2 countdown=true cannon=true maps="+maps);
    }

    static void verifyOfficialPowers(MFServer server, java.nio.file.Path source) throws Exception {
        ControlRoom game=new ControlRoom(server);game.name="EN-#powers";game.outname="#powers";game.LUAFile="minigames/powers.lua";
        game.Map=new VanillaMap(1);Client player=new Client(server,"Idekas",1);player.room=game;player.Lang="EN";
        game.clients.put("Idekas",player);game.clients_p.put(1,player);
        java.nio.file.Path dataPath=source.toAbsolutePath().getParent().getParent().resolve("data/powers/initial-files.json");
        com.google.gson.JsonObject data=new com.google.gson.JsonParser().parse(new String(java.nio.file.Files.readAllBytes(dataPath),java.nio.charset.StandardCharsets.UTF_8)).getAsJsonObject();
        com.google.gson.JsonObject files=data.getAsJsonObject("files");
        List<String> maps=new ArrayList<>(),messages=new ArrayList<>();List<Integer> fileLoads=new ArrayList<>();
        LuaRoom lua=new LuaRoom(game){
            void newGame(String code,Boolean flipped,int perm,String title){maps.add(code);}
            void playerVictory(String name){ /* No account statistics in an isolated module fixture. */ }
            public void loadPlayerData(String name){t.events.add(new Event("eventPlayerDataLoaded",new LuaValue[]{LuaValue.valueOf(name),LuaValue.valueOf("")}));}
            public void savePlayerData(String name,String value){}
            void chatMessage(String message,String name){messages.add(message);}
            public synchronized boolean requestLuaFile(int id,String value){
                if(value!=null)return true;
                check(files.has(Integer.toString(id)),"Powers requested unprepared file: "+id);fileLoads.add(id);
                t.events.add(new Event("eventFileLoaded",new LuaValue[]{LuaValue.valueOf(Integer.toString(id)),LuaValue.valueOf(files.get(Integer.toString(id)).getAsString())}));return true;
            }
        };
        game.l_room=lua;LUA_THREAD worker=new LUA_THREAD(lua,null);Globals globals=JsePlatform.standardGlobals(lua);lua.global=globals;lua.playerList=lua.getPlayerList();
        script(globals,"__testNow=1792857600000; os.time=function() return __testNow end");
        try(java.io.InputStream input=globals.finder.findResource(source.toAbsolutePath().toString())){globals.load(input,"@powers-official","t",globals).call();}
        int handledMaps=0;
        for(int tick=0;tick<90;tick++){
            globals.set("__testNow",LuaValue.valueOf(1792857600000L+tick*500L));
            globals.get("eventLoop").call(LuaValue.valueOf(tick*500),LuaValue.valueOf(tick==12?0:120000-tick*500));
            Event event;int guard=0;
            while((event=worker.events.poll())!=null&&guard++<100){LuaValue callback=globals.get(event.fonksiyon);if(callback.isfunction())callback.invoke(event.degerler);}
            if(maps.size()>handledMaps){
                handledMaps=maps.size();String requested=maps.get(handledMaps-1);
                if(requested!=null&&requested.matches("@?\\d+")){game.Map=new map();game.Map.id=Integer.parseInt(requested.replace("@",""));game.Map.xml="<C><P/><Z><S/><D><DS X='100' Y='300'/></D><O/></Z></C>";game.Map.name="Local";}
                globals.get("eventNewGame").call();
            }
        }
        check(fileLoads.contains(7)&&fileLoads.contains(8),"Powers loads settings/maps and leaderboard");
        check(maps.stream().anyMatch(code->code!=null&&data.getAsJsonArray("maps").toString().contains(code.replace("@",""))),"Powers requests a prepared local map: "+maps);
        globals.get("eventChatCommand").call(LuaValue.valueOf("Idekas"),LuaValue.valueOf("powers"));
        globals.get("eventChatCommand").call(LuaValue.valueOf("Idekas"),LuaValue.valueOf("help"));
        globals.get("eventChatCommand").call(LuaValue.valueOf("Idekas"),LuaValue.valueOf("leaderboard"));
        check(!player.packets.isEmpty()&&!messages.isEmpty(),"Powers produces UI and greeting");
        globals.set("__testNow",LuaValue.valueOf(1792857650000L));
        globals.get("eventTextAreaCallback").invoke(LuaValue.varargsOf(new LuaValue[]{LuaValue.valueOf(0),LuaValue.valueOf("Idekas"),LuaValue.valueOf("closeInterface")}));
        player.isDead=false;lua.playerList=lua.getPlayerList();
        player.packets.clear();
        globals.get("eventKeyboard").invoke(LuaValue.varargsOf(new LuaValue[]{LuaValue.valueOf("Idekas"),LuaValue.valueOf(32),LuaValue.TRUE,LuaValue.valueOf(100),LuaValue.valueOf(300)}));
        boolean attack=false,invisible=false;int particles=0;
        for(byte[] bytes:player.packets)if(bytes.length>2&&(bytes[0]&255)==29&&(bytes[1]&255)==19){
            try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(bytes),true)){
                in.readUnsignedShort();in.readInt();in.readUTF();int type=in.readUnsignedByte();in.readInt();in.readInt();in.readInt();
                in.readFloat();in.readFloat();in.readFloat();float opacity=in.readFloat();
                if(type==1&&opacity==0)invisible=true;
            }
        }
        for(byte[] bytes:player.packets)if(bytes.length>2&&(bytes[0]&255)==29&&(bytes[1]&255)==27){
            try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(bytes),true)){
                in.readUnsignedShort();check(in.readUnsignedByte()==9,"Laser uses teal particles");
                Packet.readEncoded(in);Packet.readEncoded(in);
                int speed=Packet.readEncoded(in);check(speed>=25&&speed<=250,"Laser speeds preserve hundredths");
                check(Packet.readEncoded(in)==0&&Packet.readEncoded(in)==30&&Packet.readEncoded(in)==0&&in.available()==0,"Laser acceleration and packet boundary follow SWF reader");particles++;
            }
        }
        for(byte[] bytes:player.packets)if(bytes.length>6&&(bytes[0]&255)==5&&(bytes[1]&255)==20){
            try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(bytes),true)){in.readUnsignedShort();in.readInt();if(Packet.readEncoded(in)==6000)attack=true;}
        }
        check(attack,"Powers spacebar attack creates its laser collision object");
        check(particles>0,"Laser emits its visual effect alongside the collision object");
        check(invisible,"The invisible tiny plank has its graphic replaced by a zero-opacity native attachment");
        System.out.println("POWERS_RUNTIME_OK files="+fileLoads+" maps="+maps+" ui=true laser=true particles="+particles);
    }

    static void verifyOfficialParkour(MFServer server, java.nio.file.Path source) throws Exception {
        java.nio.file.Path breakerPath=source.toAbsolutePath().getParent().resolve("upstream/parkour/global/event-handler.lua");
        if(java.nio.file.Files.exists(breakerPath)){
            ControlRoom breakerGame=new ControlRoom(server);LuaRoom breakerRoom=new LuaRoom(breakerGame);
            breakerGame.l_room=breakerRoom;new LUA_THREAD(breakerRoom,null);
            Globals breakerGlobals=JsePlatform.standardGlobals(breakerRoom);breakerRoom.global=breakerGlobals;
            String handler=new String(java.nio.file.Files.readAllBytes(breakerPath),java.nio.charset.StandardCharsets.UTF_8);
            String setup="now=100000; os.time=function() return now end; "
                    +"room={starting='@#',shortName='test',uniquePlayers=1}; packets={rooms={paused_events=17}}; eventPacketReceived=function() end; ";
            String messages="\nmessages={}; translatedChatMessage=function(msg) messages[#messages+1]=msg end; ";
            script(breakerGlobals,setup+handler+messages
                    +"onEvent('Probe',function() now=now+36 end); onEvent('Probe',function() reached=true end); "
                    +"initializingModule=false; eventProbe(); assert(reached and #messages==0,'Normal 36ms menu callback must fit the budget')");
            script(breakerGlobals,setup+handler+messages
                    +"first=0; second=0; last=0; "
                    +"onEvent('Probe',function() first=first+1; now=now+110 end); "
                    +"onEvent('Probe',function() second=second+1; now=now+110 end); "
                    +"onEvent('Probe',function() last=last+1 end); onEvent('Loop',function() end); "
                    +"initializingModule=false; eventProbe(); "
                    +"assert(first==1 and second==0 and last==0 and messages[1]=='paused_events','Heavy event must still pause'); "
                    +"now=now+16400; eventLoop(); assert(second==1 and last==0,'Resuming heavy work must pause again'); "
                    +"now=now+16400; eventLoop(); "
                    +"assert(first==1 and second==1 and last==1,'Final listener must resume exactly once after a second pause'); "
                    +"assert(messages[#messages]=='resumed_events','The runtime guard must recover from repeated pauses')");
            System.out.println("PARKOUR_BREAKER_OK normal36ms=true heavy110ms=paused lastListener=once repeatedResume=true");
        }
        ControlRoom game=new ControlRoom(server);game.name="ES-#parkour";game.outname="#parkour";
        game.LUAFile="minigames/parkour.lua";game.Map=new map();game.Map.xml="<C/>";game.Map.name="Test";
        Client player=new Client(server,"Idekas",98767);player.room=game;
        game.clients.put("Idekas",player);game.clients_p.put(98767,player);
        String filesJson=new String(java.nio.file.Files.readAllBytes(source.toAbsolutePath().getParent().getParent().resolve("data/parkour/initial-files.json")),java.nio.charset.StandardCharsets.UTF_8);
        com.google.gson.JsonObject files=new com.google.gson.JsonParser().parse(filesJson).getAsJsonObject().getAsJsonObject("files");
        List<String> chosenMaps=new ArrayList<>();
        List<String> parkourMessages=new ArrayList<>();
        List<String> clickTeleports=new ArrayList<>();
        LuaRoom lua=new LuaRoom(game) {
            void movePlayer(String name,int x,int y,boolean relative,int vx,int vy,boolean speedOffset){
                clickTeleports.add(name+":"+x+":"+y);
                check(!relative&&vx==0&&vy==0&&!speedOffset,"Click teleport uses absolute map coordinates and resets velocity");
            }
            void newGame(String code,Boolean flipped,int perm,String title) { chosenMaps.add(code); }
            public void loadPlayerData(String name) {
                t.events.add(new Event("eventPlayerDataLoaded",new LuaValue[]{LuaValue.valueOf(name),LuaValue.valueOf("")}));
            }
            public void savePlayerData(String name,String data) { /* Isolated player fixture, never write an account. */ }
            void chatMessage(String message,String name) { parkourMessages.add(message); }
            public synchronized boolean requestLuaFile(int id,String data) {
                if(data!=null) return true;
                if(!files.has(String.valueOf(id)))return false;
                t.events.add(new Event("eventFileLoaded",new LuaValue[]{LuaValue.valueOf(String.valueOf(id)),LuaValue.valueOf(files.get(String.valueOf(id)).getAsString())}));
                return true;
            }
        };
        game.l_room=lua;LUA_THREAD worker=new LUA_THREAD(lua,null);
        Globals globals=JsePlatform.standardGlobals(lua);lua.global=globals;lua.playerList=lua.getPlayerList();
        check(globals.get("tfm").get("get").get("room").get("name").tojstring().equals("es-#parkour"),"Full Lua room name retains community prefix");
        for(String[] names:new String[][]{{"EN-#parkour","en-#parkour"},{"ES-#parkour","es-#parkour"},{"*#parkour","*#parkour"},{"@#parkour","@#parkour"}}){
            game.name=names[0];check(globals.get("tfm").get("get").get("room").get("name").tojstring().equals(names[1]),"Lua room prefix normalization: "+names[0]);
        }
        game.name="ES-#parkour";
        // Keep wall-clock runtime throttling independent of JVM warm-up in this fixture.
        script(globals,"os.time=function() return 1792857600000 end");
        boolean profile=Boolean.getBoolean("parkour.profile");
        if(profile){
            globals.set("__profileNow",new ZeroArgFunction(){public LuaValue call(){return LuaValue.valueOf(System.nanoTime()/1000000.0);}});
            globals.set("__profileRecord",new VarArgFunction(){public Varargs invoke(Varargs args){
                if(args.checkdouble(3)>=5)System.out.printf(java.util.Locale.ROOT,"PARKOUR_LISTENER event=%s line=%s elapsed=%.2fms%n",args.arg(1),args.arg(2),args.checkdouble(3));
                return LuaValue.NONE;
            }});
            String code=new String(java.nio.file.Files.readAllBytes(source),java.nio.charset.StandardCharsets.UTF_8);
            code=code.replace("evt[index](a, b, c, d, e, f, g)","local profileStart=__profileNow(); evt[index](a, b, c, d, e, f, g); __profileRecord(evt._name, evt._lines[index], __profileNow()-profileStart)");
            globals.load(code,"@"+source.getFileName()).call();
        }else{
            try(java.io.InputStream input=globals.finder.findResource(source.toAbsolutePath().toString())){
                globals.load(input,"@"+source.getFileName(),"t",globals).call();
            }
        }
        int delivered=0;Event event;
        while((event=worker.events.poll())!=null&&delivered++<20)globals.get(event.fonksiyon).invoke(event.degerler);
        check(parkourMessages.stream().filter(message->message.contains("discord.gg/eMmFyptwbs")).count()==1,"Official parkour initializes existing players once during module load");
        check(globals.get("eventLoop").isfunction(),"Official parkour initialized its event loop");
        check(!chosenMaps.isEmpty()&&chosenMaps.stream().allMatch(code->code.matches("48(?:7[3-9]|8[0-79]|9[0-7])")),"Official startup requests local P50 maps instead of emergency/offline maps: "+chosenMaps);
        java.nio.file.Path fixturePath=source.toAbsolutePath().getParent().getParent().resolve("data/parkour/maps-p50-fixtures.json");
        com.google.gson.JsonArray fixtures=new com.google.gson.JsonParser().parse(new String(java.nio.file.Files.readAllBytes(fixturePath),java.nio.charset.StandardCharsets.UTF_8)).getAsJsonArray();
        for(com.google.gson.JsonElement fixture:fixtures){
            com.google.gson.JsonObject data=fixture.getAsJsonObject();game.Map=new map();
            game.Map.id=data.get("id").getAsInt();game.Map.perm=data.get("perm").getAsInt();
            game.Map.xml=data.get("xml").getAsString();game.Map.name=data.get("author").getAsString();
            lua.eventNewGame();int guard=0;
            while((event=worker.events.poll())!=null&&guard++<50)globals.get(event.fonksiyon).invoke(event.degerler);
        }
        for(String message:parkourMessages)check(!message.contains("[ERROR]")&&!message.contains("Mapa corrupto")&&!message.contains("apagado de emergencia")&&!message.contains(" - @"),"Parkour rejected a real P50: "+message);
        map beforeBuiltin=game.Map;game.Map=new VanillaMap(1);
        LuaValue builtin=globals.get("tfm").get("get").get("room").get("currentMap");
        check(builtin.type()==LuaValue.TNUMBER&&builtin.toint()==1,"Builtin maps retain native numeric currentMap");game.Map=beforeBuiltin;
        globals.get("eventTextAreaCallback").invoke(LuaValue.varargsOf(new LuaValue[]{LuaValue.valueOf(0),LuaValue.valueOf("Idekas"),LuaValue.valueOf("shop_button")}));
        for(String message:parkourMessages)check(!message.contains("apagado de emergencia")&&!message.contains(" - @"),"Parkour shop failed: "+message);
        boolean shopImage=false;
        for(byte[] packet:player.packets)if(packet.length>2&&(packet[0]&255)==29&&(packet[1]&255)==19){
            try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(packet),true)){
                in.readUnsignedShort();in.readInt();in.readUTF();
                if(in.readUnsignedByte()==10)shopImage=true;
            }
        }
        check(shopImage,"Parkour shop emits interface-layer images (~)");
        Client intruder=new Client(server,"Intruder",98768);intruder.room=game;
        game.clients.put("Intruder",intruder);game.clients_p.put(98768,intruder);lua.playerList=lua.getPlayerList();
        globals.get("eventNewPlayer").call(LuaValue.valueOf("Intruder"));
        while((event=worker.events.poll())!=null)globals.get(event.fonksiyon).invoke(event.degerler);
        clickTeleports.clear();
        globals.get("eventChatCommand").call(LuaValue.valueOf("Idekas"),LuaValue.valueOf("teleport"));
        globals.get("eventMouse").call(LuaValue.valueOf("Idekas"),LuaValue.valueOf(1234),LuaValue.valueOf(567));
        check(clickTeleports.equals(java.util.Arrays.asList("Idekas:1234:567")),"Idekas can teleport to the clicked map position");
        globals.get("eventChatCommand").call(LuaValue.valueOf("Intruder"),LuaValue.valueOf("teleport"));
        globals.get("eventMouse").call(LuaValue.valueOf("Intruder"),LuaValue.valueOf(99),LuaValue.valueOf(99));
        check(clickTeleports.size()==1,"Other players cannot enable click teleport");
        globals.get("eventChatCommand").call(LuaValue.valueOf("Idekas"),LuaValue.valueOf("teleport"));
        globals.get("eventMouse").call(LuaValue.valueOf("Idekas"),LuaValue.valueOf(777),LuaValue.valueOf(888));
        check(clickTeleports.size()==1,"Teleport toggles off without stealing the normal mouse handler");
        System.out.println("PARKOUR_CLICK_TELEPORT_OK ownerOnly=true toggle=true absolute=true");
        System.out.println("PARKOUR_SHOP_OK interfaceImages=true");
        System.out.println("PARKOUR_P50_NEWGAME_OK maps="+fixtures.size());
        System.out.println("PARKOUR_RUNTIME_OK fileEvents="+delivered+" mapRequests="+chosenMaps);
    }

    @SuppressWarnings("unchecked")
    static void verifyLuaEventRewards(MFServer server) throws Exception {
        com.mongodb.client.MongoCollection<veritabani.Kullanici> original=MFServer.colKullanici;
        Map<String,String> oldShops=MFServer.luaEventShops, oldCodes=MFServer.luaEventGiftCodes;
        Map<String,Set<String>> oldPermissions=MFServer.luaEventGiftPermissions;
        String shop="LuaApiEventShop";ArrayList oldNpc=server.bots.get(shop);
        ArrayList<ArrayList> rows=new ArrayList<>();
        rows.add(new ArrayList(Arrays.asList(0,-999,1,145,2253,10,1)));
        rows.add(new ArrayList(Arrays.asList(1,-999,4,65535,2253,2,3)));
        rows.add(new ArrayList(Arrays.asList(2,-999,2,16,2253,5,1)));
        rows.add(new ArrayList(Arrays.asList(3,-999,3,390,2253,8,1)));
        server.bots.put(shop,new ArrayList(Arrays.asList(-999,shop,0,"1;0",0,0,rows)));
        int[] writes={0};boolean[] fail={false}, reject={false};org.bson.Document[] last={null};
        MFServer.colKullanici=jdbcProxy(com.mongodb.client.MongoCollection.class,(obj,method,args)->{
            if(method.getName().equals("updateOne")){
                if(fail[0])throw new IllegalStateException("Simulated event reward persistence failure");
                if(reject[0])return com.mongodb.client.result.UpdateResult.acknowledged(0,0L,null);
                writes[0]++;last[0]=(org.bson.Document)args[1];
                return com.mongodb.client.result.UpdateResult.acknowledged(1,1L,null);
            }
            return null;
        });
        try {
            MFServer.configureLuaEventCatalog(new org.bson.Document("lua_event_shops",new org.bson.Document("api-event",shop))
                .append("lua_event_gift_codes",new org.bson.Document("api-gift",shop+":4:65535"))
                .append("lua_event_gift_permissions",new org.bson.Document("event:test_event",Arrays.asList("api-gift",shop+":1:145",shop+":2:16",shop+":3:390"))));
            ControlRoom game=new ControlRoom(server);Client player=new Client(server,"EventTest",98766);
            player.room=game;game.clients.put("EventTest",player);game.clients_p.put(98766,player);
            LuaRoom lua=new LuaRoom(game);game.l_room=lua;new LUA_THREAD(lua,null);
            Globals globals=JsePlatform.standardGlobals(lua);lua.global=globals;
            player.kullanici.esyalar.put("2253",new veritabani.Nesne(20,false));
            script(globals,"system.openEventShop('api-event','EventTest'); system.giveEventGift('EventTest','api-gift')");
            check(player.packets.isEmpty()&&writes[0]==0,"Ordinary module cannot open event shop or award an unactivated gift");
            lua.developer="an";lua.eventAd="test_event";
            script(globals,"system.openEventShop('api-event','EventTest')");
            try(ByteBufInputStream in=player.last()){
                check(in.readUnsignedShort()==26*256+38&&readNativeUtf(in).equals(shop)&&in.readUnsignedByte()==4,"Native event shop header and alias");
                for(int[] expected:new int[][]{{1,145,10,1},{4,65535,2,3},{2,16,5,1},{3,390,8,1}}){
                    check(in.readUnsignedByte()==0&&in.readUnsignedByte()==expected[0]&&in.readInt()==expected[1],"Shop state/type/int32 reward ID");
                    check(in.readShort()==expected[3]&&in.readUnsignedByte()==4&&in.readInt()==2253&&in.readShort()==expected[2],"Shop amount and int32 currency ID");
                    check(readNativeUtf(in).isEmpty()&&readNativeUtf(in).isEmpty(),"Two native row strings");
                }
                check(in.available()==0,"Complete native event shop packet");
            }
            java.lang.reflect.Method receive=PlayerConnection.class.getDeclaredMethod("handle",ByteBuf.class);receive.setAccessible(true);
            ByteBuf request=Unpooled.wrappedBuffer(new byte[]{1,100,75,10,1});
            try{receive.invoke(player,request);}finally{request.release();}
            check(writes[0]==1&&player.kullanici.esyalar.get("2253").sayi==18&&player.kullanici.esyalar.get("65535").sayi==3,"Native buy receiver applies reward and exact price");
            check(last[0].get("$set",org.bson.Document.class).containsKey("esyalar"),"Currency and inventory reward share one database update");
            script(globals,"system.giveEventGift('EventTest','api-gift')");
            check(player.kullanici.esyalar.get("65535").sayi==6&&player.kullanici.esyalar.get("2253").sayi==18,"Gift does not charge shop price");
            check(last[0].get("$addToSet",org.bson.Document.class).getString("evInfo.eventGifts").equals(shop+":4:65535"),"Gift claim saved with reward");
            int count=writes[0];script(globals,"system.giveEventGift('EventTest','api-gift')");
            check(writes[0]==count,"Repeated gift cannot duplicate consumables");
            check(!player.giveConfiguredEventGift(shop+":4:65535"),"Alias and canonical code share claim identity");
            org.bson.codecs.configuration.CodecRegistry giftRegistry=org.bson.codecs.configuration.CodecRegistries.fromRegistries(
                com.mongodb.MongoClientSettings.getDefaultCodecRegistry(),org.bson.codecs.configuration.CodecRegistries.fromProviders(
                org.bson.codecs.pojo.PojoCodecProvider.builder().register(veritabani.EvInfo.class).automatic(true).build()));
            org.bson.codecs.Codec<veritabani.EvInfo> giftCodec=giftRegistry.get(veritabani.EvInfo.class);org.bson.BsonDocument giftDocument=new org.bson.BsonDocument();
            giftCodec.encode(new org.bson.BsonDocumentWriter(giftDocument),player.kullanici.evInfo,org.bson.codecs.EncoderContext.builder().build());
            Client resumed=new Client(server,"ResumedEvent",98766);resumed.room=game;
            resumed.kullanici.evInfo=giftCodec.decode(new org.bson.BsonDocumentReader(giftDocument),org.bson.codecs.DecoderContext.builder().build());
            check(!resumed.giveConfiguredEventGift("api-gift")&&writes[0]==count,"Persisted gift claim survives BSON round trip/reconnect");
            script(globals,"system.giveEventGift('EventTest','"+shop+":1:145'); system.giveEventGift('EventTest','"+shop+":2:16'); system.giveEventGift('EventTest','"+shop+":3:390')");
            check(player.kullanici.rozetler.contains(145)&&player.kullanici.ikonlar.contains(16)&&player.kullanici.unvanlar.contains(390)&&player.kullanici.evInfo.titles.containsKey("390"),"Configured badge, icon and title rewards");
            count=writes[0];check(!player.buyEventShopItem(0)&&writes[0]==count,"Owned badge is not charged again");
            player.kullanici.esyalar.put("2253",new veritabani.Nesne(0,false));
            check(!player.buyEventShopItem(1)&&writes[0]==count,"Insufficient currency leaves reward and storage unchanged");
            player.kullanici.esyalar.put("2253",new veritabani.Nesne(20,false));
            fail[0]=true;try{player.buyEventShopItem(1);throw new AssertionError("Storage failure ignored");}catch(IllegalStateException expected){}finally{fail[0]=false;}
            check(player.kullanici.esyalar.get("2253").sayi==20&&player.kullanici.esyalar.get("65535").sayi==6,"Failed persistence does not deduct or deliver");
            reject[0]=true;check(!player.buyEventShopItem(1),"Unmatched account rejected");reject[0]=false;
            check(player.kullanici.esyalar.get("2253").sayi==20,"Unmatched persistence leaves currency intact");
            check(!player.buyEventShopItem(-1)&&!player.buyEventShopItem(255),"Invalid shop indices are harmless");
            Room savedRoom=player.room;player.room=new ControlRoom(server);
            check(!player.buyEventShopItem(1),"Cannot buy from previous room");player.room=savedRoom;
            new LUA_THREAD(lua,null);check(!player.buyEventShopItem(1),"Cannot buy from previous Lua execution");
            lua.eventAd="not_activated";script(globals,"system.giveEventGift('EventTest','api-gift')");check(writes[0]==count,"Unactivated event cannot award gifts");lua.eventAd="test_event";
            rows.clear();for(int i=0;i<129;i++)rows.add(new ArrayList(Arrays.asList(i,-999,4,10000+i,2253,1,1)));
            script(globals,"system.openEventShop('api-event','EventTest')");
            request=Unpooled.wrappedBuffer(new byte[]{1,100,75,10,(byte)128});
            try{receive.invoke(player,request);}finally{request.release();}
            check(player.kullanici.esyalar.get("10128").sayi==1&&player.kullanici.esyalar.get("2253").sayi==19,"Native purchase index is unsigned byte");
        } finally {
            MFServer.colKullanici=original;MFServer.luaEventShops=oldShops;MFServer.luaEventGiftCodes=oldCodes;MFServer.luaEventGiftPermissions=oldPermissions;
            if(oldNpc==null)server.bots.remove(shop);else server.bots.put(shop,oldNpc);
        }
    }

    @SuppressWarnings("unchecked")
    static void verifyLuaAdventurePoints(MFServer server) throws Exception {
        com.mongodb.client.MongoCollection<veritabani.Kullanici> original=MFServer.colKullanici;
        mfserver.util.Etkinlik first=new mfserver.util.Etkinlik(), second=new mfserver.util.Etkinlik();
        first.id=26;first.tarih=1000;first.achievementCode="regression.adventure";first.rozetler.put(32000,20);
        second.id=26;second.tarih=2000;
        MFServer.etkinlikler.add(first);MFServer.etkinlikler.add(second);
        int[] writes={0};boolean[] fail={false};Map<String,Integer> stored=new HashMap<>();
        MFServer.colKullanici=jdbcProxy(com.mongodb.client.MongoCollection.class,(obj,method,args)->{
            if(method.getName().equals("updateOne")){
                if(fail[0])throw new IllegalStateException("Simulated database failure");
                org.bson.Document set=(org.bson.Document)((org.bson.Document)args[1]).get("$set");
                check(set.size()==1&&set.containsKey("evInfo.adventurePoints.26_1000"),"Update only the chosen season counter");
                stored.put("26_1000",set.getInteger("evInfo.adventurePoints.26_1000"));writes[0]++;
                return com.mongodb.client.result.UpdateResult.acknowledged(1,1L,null);
            }
            return null;
        });
        try {
            ControlRoom game=new ControlRoom(server);Client player=new Client(server,"AdventureTest",98765);
            game.clients.put(player.kullanici.isim,player);game.clients_p.put(player.kullanici.code,player);player.room=game;
            LuaRoom lua=new LuaRoom(game);game.l_room=lua;new LUA_THREAD(lua,null);
            Globals globals=JsePlatform.standardGlobals(lua);lua.global=globals;
            player.kullanici.rozetler.add(32000);player.refreshAdventurePoints();
            check(player.etkinlikPuan.get(first)==20&&player.etkinlikPuan.get(second)==0,"Existing badge points retained");
            script(globals,"system.giveAdventurePoint('AdventureTest','regression.adventure')");
            script(globals,"system.giveAdventurePoint('AdventureTest','26_1000','4')");
            check(writes[0]==2&&stored.get("26_1000")==5&&player.etkinlikPuan.get(first)==25&&player.etkinlikPuan.get(second)==0,"Default, numeric string and exact seasonal scope");
            int total=player.toplamPuan;player.refreshAdventurePoints();player.refreshAdventurePoints();
            check(player.toplamPuan==total,"Refreshing totals does not award points again");
            lua.debug=true;lua.developer="AdventureTest";
            script(globals,"system.giveAdventurePoint('AdventureTest','26_1000','100')");
            check(writes[0]==2,"Interactive nonadmin cannot grant adventure points");lua.debug=false;
            script(globals,"system.giveAdventurePoint('Absent','26_1000','1')");check(writes[0]==2,"Absent player gets no database update");
            for(String expression:new String[]{"system.giveAdventurePoint('AdventureTest','unknown','1')","system.giveAdventurePoint('AdventureTest','26_1000','-1')","system.giveAdventurePoint('AdventureTest','26_1000','0')","system.giveAdventurePoint('AdventureTest','26_1000','1.5')"}){
                try{script(globals,expression);throw new AssertionError("Invalid adventure grant accepted");}catch(LuaError expected){}
            }
            check(writes[0]==2,"Invalid grants do not persist");
            fail[0]=true;
            try{player.grantAdventurePoints(first,3);throw new AssertionError("Storage failure ignored");}catch(IllegalStateException expected){}
            check(player.kullanici.evInfo.adventurePoints.get("26_1000")==5&&player.etkinlikPuan.get(first)==25,"Storage failure leaves memory and totals unchanged");fail[0]=false;
            org.bson.codecs.configuration.CodecRegistry registry=org.bson.codecs.configuration.CodecRegistries.fromRegistries(
                com.mongodb.MongoClientSettings.getDefaultCodecRegistry(),org.bson.codecs.configuration.CodecRegistries.fromProviders(
                org.bson.codecs.pojo.PojoCodecProvider.builder().register(veritabani.EvInfo.class).automatic(true).build()));
            org.bson.codecs.Codec<veritabani.EvInfo> codec=registry.get(veritabani.EvInfo.class);org.bson.BsonDocument encoded=new org.bson.BsonDocument();
            codec.encode(new org.bson.BsonDocumentWriter(encoded),player.kullanici.evInfo,org.bson.codecs.EncoderContext.builder().build());
            Client reconnect=new Client(server,"AdventureReconnected",98765);
            reconnect.kullanici.evInfo=codec.decode(new org.bson.BsonDocumentReader(encoded),org.bson.codecs.DecoderContext.builder().build());
            reconnect.kullanici.rozetler.add(32000);reconnect.refreshAdventurePoints();
            check(reconnect.etkinlikPuan.get(first)==25&&reconnect.etkinlikPuan.get(second)==0,"BSON round trip and reconnect rebuild points");
            String lookup=MFServer.noTag(MFServer.firstLetterCaps(player.kullanici.isim));
            server.clients.put(lookup,player);
            try {
                java.lang.reflect.Method receive=PlayerConnection.class.getDeclaredMethod("handle",ByteBuf.class);receive.setAccessible(true);
                ByteBuf request=Unpooled.buffer();request.writeByte(1).writeByte(8).writeByte(70);
                new ByteBufOutputStream(request).writeUTF(player.kullanici.isim);
                try{receive.invoke(player,request);}finally{request.release();}
                try(ByteBufInputStream in=player.last()) {
                    check(in.readUnsignedShort()==8*256+70,"Native adventure response opcode");
                    in.readUTF();in.readUTF();check(in.readInt()==total,"Response carries updated total");
                    in.readUnsignedShort();in.readUnsignedShort();int count=in.readUnsignedShort();boolean seen=false;
                    for(int i=0;i<count;i++){
                        in.readUnsignedShort();in.readUnsignedByte();int id=in.readUnsignedShort(),date=in.readInt(),points=in.readInt();in.readBoolean();
                        if(id==26&&date==1000){check(points==25,"Season points reach native adventure packet");seen=true;}
                        if(id==26&&date==2000)check(points==0,"Native packet keeps the other season untouched");
                        int badges=in.readUnsignedByte();for(int j=0;j<badges;j++){
                            in.readByte();check(!in.readBoolean(),"Numeric badge ID");in.readShort();in.readInt();in.readBoolean();check(in.readByte()==0,"Empty reward trailer");
                        }
                        int items=in.readUnsignedByte();for(int j=0;j<items;j++){
                            in.readByte();check(!in.readBoolean(),"Numeric inventory ID");in.readShort();in.readInt();
                        }
                    }
                    check(seen&&in.available()==0,"Complete adventure packet has no unexpected trailer");
                }
            } finally {server.clients.remove(lookup,player);}
            player.kullanici.evInfo.adventurePoints.put("26_1000",Integer.MAX_VALUE);
            try{script(globals,"system.giveAdventurePoint('AdventureTest','26_1000',1)");throw new AssertionError("Counter overflow accepted");}catch(LuaError expected){}
            check(writes[0]==2,"Overflow rejected before storage");
        } finally {MFServer.colKullanici=original;MFServer.etkinlikler.remove(first);MFServer.etkinlikler.remove(second);}
    }

    static void verifyLuaEventBanner(MFServer server) throws Exception {
        int previous=MFServer.event_id;
        try {
            ControlRoom game=new ControlRoom(server);LuaRoom lua=new LuaRoom(game);game.l_room=lua;
            new LUA_THREAD(lua,null);Globals globals=JsePlatform.standardGlobals(lua);lua.global=globals;
            MFServer.event_id=7;
            script(globals,"system.setLuaEventBanner(52)");
            check(MFServer.event_id==7,"Normal modules cannot change global login banner");
            lua.developer="an";script(globals,"system.setLuaEventBanner(52)");
            check(MFServer.event_id==52,"Event selects native banner");
            ByteBuf packet=PlayerConnection.loginEventBannerPacket(MFServer.event_id);
            try {
                byte[] bytes=new byte[packet.readableBytes()];packet.readBytes(bytes);
                check(Arrays.equals(bytes,new byte[]{16,9,1,52,1,0}),"Native login banner count, ID and flags fixture");
            } finally {packet.release();}
            lua.debug=true;script(globals,"system.setLuaEventBanner(7)");
            check(MFServer.event_id==52,"Interactive mode cannot change login banner");
            lua.debug=false;
            try {script(globals,"system.setLuaEventBanner(28)");throw new AssertionError("Unknown native banner accepted");}catch(LuaError expected){}
            check(MFServer.event_id==52,"Invalid banner retains active selection");
            script(globals,"system.setLuaEventBanner(0)");check(MFServer.event_id==0,"Zero disables banner");
            packet=PlayerConnection.loginEventBannerPacket(0);
            try {
                byte[] bytes=new byte[packet.readableBytes()];packet.readBytes(bytes);
                check(Arrays.equals(bytes,new byte[]{16,9,0,1,0}),"Empty banner list retains required flags");
            } finally {packet.release();}
            for(int id=1;id<=27;id++)check(PlayerConnection.isSupportedLoginBanner(id),"Known native registry ID");
            check(!PlayerConnection.isSupportedLoginBanner(-1)&&!PlayerConnection.isSupportedLoginBanner(256),"Banner IDs cannot wrap on byte encoding");
        } finally {MFServer.event_id=previous;}
    }

    static void verifyLuaEventInterval(MFServer server) throws Exception {
        ControlRoom game=new ControlRoom(server);LuaRoom lua=new LuaRoom(game);game.l_room=lua;
        new LUA_THREAD(lua,null);
        Globals globals=JsePlatform.standardGlobals(lua);lua.global=globals;
        script(globals,"local s=system.luaEventLaunchInterval(); assert(type(s)=='table' and s.interval==40 and s.random==20 and s[1]==40 and s[2]==20)");
        script(globals,"local s=system.luaEventLaunchInterval(5,0); assert(s.interval==40 and s.random==20)");
        check(Arrays.equals(game.getLuaEventLaunchInterval(),new int[]{40,20}),"Ordinary modules cannot change event timing");
        lua.developer="an";
        script(globals,"local s=system.luaEventLaunchInterval(5,0); assert(s.interval==5 and s.random==0)");
        game.markLuaEventLaunched(1000);
        check(!game.isLuaEventDue(300999)&&game.isLuaEventDue(301000),"Event waits full minute interval with exact boundary");
        script(globals,"local s=system.luaEventLaunchInterval(6); assert(s.interval==6 and s.random==0)");
        check(!game.isLuaEventDue(301000)&&game.isLuaEventDue(361000),"Configuration anchors to previous launch, not query time");
        script(globals,"local s=system.luaEventLaunchInterval(nil,3); assert(s.interval==6 and s.random==3)");
        for(int i=0;i<20;i++){
            game.markLuaEventLaunched(1000);
            check(!game.isLuaEventDue(360999)&&game.isLuaEventDue(541000),"Random delay stays inside configured range");
        }
        LuaTable snapshot=lua.luaEventLaunchInterval(null,null);snapshot.set("interval",999);
        check(game.getLuaEventLaunchInterval()[0]==6,"Returned table does not expose mutable room state");
        lua.debug=true;script(globals,"system.luaEventLaunchInterval(1,0)");
        check(game.getLuaEventLaunchInterval()[0]==6,"Interactive scripts cannot impersonate an event");
        lua.debug=false;
        try{script(globals,"system.luaEventLaunchInterval(-1,0)");throw new AssertionError("Negative interval accepted");}catch(LuaError expected){}
        check(game.getLuaEventLaunchInterval()[0]==6,"Invalid configuration leaves state unchanged");
        lua.luaEventLaunchInterval(Integer.MAX_VALUE,Integer.MAX_VALUE);
        game.markLuaEventLaunched(1000);
        check(!game.isLuaEventDue(1000000),"Large minute values do not overflow into immediate events");
        lua.luaEventLaunchInterval(5,0);game.markLuaEventLaunched(1000);game.closeLua();
        check(Arrays.equals(game.getLuaEventLaunchInterval(),new int[]{5,0})&&!game.isLuaEventDue(300999),"Event timing survives normal module close");
    }

    @SuppressWarnings("unchecked")
    static <T> T jdbcProxy(Class<T> type, java.lang.reflect.InvocationHandler handler) {
        return (T)java.lang.reflect.Proxy.newProxyInstance(type.getClassLoader(),new Class[]{type},handler);
    }

    static void verifyLuaFiles(MFServer server) throws Exception {
        javax.sql.DataSource original=MFServer.DS;
        Map<String,String> rows=new java.util.concurrent.ConcurrentHashMap<>();
        MFServer.DS=jdbcProxy(javax.sql.DataSource.class,(obj,method,args)-> {
            if(!method.getName().equals("getConnection"))return null;
            return jdbcProxy(java.sql.Connection.class,(connection,cm,ca)-> {
                if(cm.getName().equals("createStatement"))return jdbcProxy(java.sql.Statement.class,(s,sm,sa)->sm.getName().equals("executeUpdate")?0:null);
                if(!cm.getName().equals("prepareStatement"))return null;
                String sql=(String)ca[0];Map<Integer,Object> params=new HashMap<>();
                return jdbcProxy(java.sql.PreparedStatement.class,(ps,pm,pa)-> {
                    if(pm.getName().equals("setString")||pm.getName().equals("setInt")){params.put((Integer)pa[0],pa[1]);return null;}
                    String key=params.get(1)+":"+params.get(2);
                    if(pm.getName().equals("execute")){
                        check(sql.startsWith("INSERT INTO minigames"),"Player data uses existing table");
                        rows.put(key,(String)params.get(3));return false;
                    }
                    if(pm.getName().equals("executeUpdate")){
                        if(sql.startsWith("INSERT INTO minigames")){rows.put(key,(String)params.get(3));return 1;}
                        if(sql.startsWith("UPDATE minigames")){rows.put(params.get(2)+":"+params.get(3),(String)params.get(1));return 1;}
                        check(sql.startsWith("INSERT INTO lua_files"),"Dedicated Lua file table");rows.put(key,(String)params.get(3));return 1;
                    }
                    if(pm.getName().equals("executeQuery")){
                        check(sql.startsWith("SELECT data FROM lua_files")||sql.startsWith("select veri from minigames")||sql.startsWith("SELECT 1 FROM minigames"),"Parameterized data read");
                        String value=rows.get(key);boolean[] read={false};
                        return jdbcProxy(java.sql.ResultSet.class,(rs,rm,ra)->{
                            if(rm.getName().equals("next")){boolean found=!read[0]&&value!=null;read[0]=true;return found;}
                            if(rm.getName().equals("getString"))return value;return null;
                        });
                    }
                    return null;
                });
            });
        });
        try {
            ControlRoom game=new ControlRoom(server);game.LUAFile="minigames/file-test.lua";
            LuaRoom lua=new LuaRoom(game);game.l_room=lua;LUA_THREAD worker=new LUA_THREAD(lua,null);
            Globals globals=JsePlatform.standardGlobals(lua);lua.global=globals;
            check(globals.load("return system.saveFile('á<&> queso',99)").call().toboolean(),"Save accepts request");
            Event saved=worker.events.poll(5,java.util.concurrent.TimeUnit.SECONDS);
            check(saved!=null&&saved.fonksiyon.equals("eventFileSaved")&&saved.degerler[0].type()==LuaValue.TSTRING&&saved.degerler[0].tojstring().equals("99"),"Save completion event with native string ID");
            check(!globals.load("return system.saveFile('overwrite',99)").call().toboolean(),"Save one-minute cooldown");
            check(globals.load("return system.loadFile(99)").call().toboolean(),"Load has independent cooldown");
            Event loaded=worker.events.poll(5,java.util.concurrent.TimeUnit.SECONDS);
            check(loaded!=null&&loaded.fonksiyon.equals("eventFileLoaded")&&loaded.degerler[0].type()==LuaValue.TSTRING&&loaded.degerler[0].tojstring().equals("99")&&loaded.degerler[1].tojstring().equals("á<&> queso"),"UTF file round trip and native string ID");
            check(!lua.requestLuaFile(0,null),"Load cooldown");
            java.lang.reflect.Field lastLoad=L_Room.class.getDeclaredField("lastLuaFileLoad");lastLoad.setAccessible(true);
            lastLoad.setLong(lua,System.nanoTime()-java.util.concurrent.TimeUnit.SECONDS.toNanos(11));
            check(lua.requestLuaFile(99,null),"Parkour's 10-15 second file polling is accepted");
            check(worker.events.poll(5,java.util.concurrent.TimeUnit.SECONDS)!=null,"Polled file completes");
            check(!lua.requestLuaFile(99,null),"Consecutive file requests remain limited");
            check(!lua.requestLuaFile(99,"x"),"File write cooldown remains one minute");
            check(!lua.requestLuaFile(-1,null)&&!lua.requestLuaFile(100,"x"),"File range");
            check(!lua.requestLuaFile(0,new String(new char[65001])),"File size limit");
            ControlRoom other=new ControlRoom(server);other.LUAFile="minigames/another-file-test.lua";
            LuaRoom second=new LuaRoom(other);other.l_room=second;LUA_THREAD otherWorker=new LUA_THREAD(second,null);
            check(second.requestLuaFile(99,null),"Other module requests independently");
            Event empty=otherWorker.events.poll(5,java.util.concurrent.TimeUnit.SECONDS);
            check(empty!=null&&empty.degerler[1].tojstring().isEmpty(),"Module namespaces do not leak files");
            second.debug=true;second.developer="NotStaff";
            check(!second.requestLuaFile(0,"x"),"Interactive nonstaff cannot persist files");
            veritabani.MiniOyun module=new veritabani.MiniOyun();module.path=game.LUAFile;module.owner="FileAuthor";
            MFServer.MINIGAMES.put("__file_test",module);
            try {check(veritabani.LuaData.getFileOwner(lua).equals("author:fileauthor"),"Registered modules use author scope");}
            finally {MFServer.MINIGAMES.remove("__file_test");}
            worker.interrupted=true;
            check(!lua.requestLuaFile(0,"x"),"Stopped module rejects requests");
            ControlRoom closingGame=new ControlRoom(server);closingGame.LUAFile="minigames/closing-file-test.lua";
            LuaRoom closing=new LuaRoom(closingGame);closingGame.l_room=closing;
            LUA_THREAD closingWorker=new LUA_THREAD(closing,null);
            java.util.concurrent.CountDownLatch gate=new java.util.concurrent.CountDownLatch(1);
            java.util.concurrent.CountDownLatch finished=new java.util.concurrent.CountDownLatch(1);
            check(veritabani.LuaData.submitFileTask(()->{try{gate.await(5,java.util.concurrent.TimeUnit.SECONDS);}catch(InterruptedException e){Thread.currentThread().interrupt();}}),"Queue test gate");
            try {
                check(closing.requestLuaFile(0,null),"Accept before module closes");
                closingWorker.interrupted=true;
            } finally {gate.countDown();}
            check(veritabani.LuaData.submitFileTask(finished::countDown),"Queue completion barrier");
            check(finished.await(5,java.util.concurrent.TimeUnit.SECONDS)&&closingWorker.events.isEmpty(),"Completed storage does not call a closed module");
            closingWorker.interrupted=false;
            java.util.concurrent.CountDownLatch playerGate=new java.util.concurrent.CountDownLatch(1);
            java.util.concurrent.CountDownLatch playerDone=new java.util.concurrent.CountDownLatch(1);
            check(veritabani.LuaData.submitFileTask(()->{try{playerGate.await(5,java.util.concurrent.TimeUnit.SECONDS);}catch(InterruptedException e){Thread.currentThread().interrupt();}}),"Block storage to simulate slow SQL");
            try{
                closing.savePlayerData("SlowPlayer","saved-colors");
                closing.loadPlayerData("SlowPlayer");
                check(closingWorker.events.isEmpty()&&!rows.containsKey("minigames/closing-file-test.lua:SlowPlayer"),"Slow SQL does not block Lua or emit a premature completion");
                closingGame.LUAFile="minigames/replaced.lua";
            }finally{playerGate.countDown();}
            check(veritabani.LuaData.submitFileTask(playerDone::countDown),"Player storage completion barrier");
            check(playerDone.await(5,java.util.concurrent.TimeUnit.SECONDS),"Player SQL completed");
            Event playerData=closingWorker.events.poll();
            check(playerData!=null&&playerData.fonksiyon.equals("eventPlayerDataLoaded")&&playerData.degerler[1].tojstring().equals("saved-colors"),"Queued read follows queued save with captured module scope");
            java.util.concurrent.CountDownLatch staleGate=new java.util.concurrent.CountDownLatch(1),staleDone=new java.util.concurrent.CountDownLatch(1);
            veritabani.LuaData.submitFileTask(()->{try{staleGate.await(5,java.util.concurrent.TimeUnit.SECONDS);}catch(InterruptedException e){Thread.currentThread().interrupt();}});
            try{closing.loadPlayerData("SlowPlayer");closingWorker.interrupted=true;}finally{staleGate.countDown();}
            veritabani.LuaData.submitFileTask(staleDone::countDown);
            check(staleDone.await(5,java.util.concurrent.TimeUnit.SECONDS)&&closingWorker.events.isEmpty(),"Player loads cannot call a closed Lua worker");
        } finally {MFServer.DS=original;}
    }

    static class ControlRoom extends Room {
        int loads, deaths, roundChecks;
        ControlRoom(MFServer server) { super(server,"es-luacontrols"); }
        public void NewRound() { loads++; selectMapFlip(); if(NextMap!=null)Map=NextMap; }
        public void sendDeath(PlayerConnection pc) { deaths++; pc.isDead=true; }
        public void checkShouldChangeCarte() { roundChecks++; }
    }

    static void verifyLuaControls(MFServer server) throws Exception {
        ControlRoom game=new ControlRoom(server); game.isMinigame=true;
        Client carol=new Client(server,"Carol",9);carol.room=game;carol.kullanici.yetki=1;
        game.clients.put("Carol",carol);game.clients_p.put(9,carol);
        LuaRoom lua=new LuaRoom(game);game.l_room=lua;
        LUA_THREAD worker=new LUA_THREAD(lua,null);
        Globals g=JsePlatform.standardGlobals(lua);lua.global=g;
        Command commands=new Command(carol);
        carol.isDead=false;
        script(g,"tfm.exec.disableMortCommand()");
        commands.command("mort");commands.command("die");commands.command("kill");
        check(game.disableMortCommand && !carol.isDead && game.deaths==0,"Mort aliases blocked when disabled");
        script(g,"tfm.exec.disableMortCommand(false)");commands.command("mort");
        check(carol.isDead && game.deaths==1 && game.roundChecks==1,"Mort enabled inside a Lua module");
        carol.isDead=false;commands.command("die");
        check(carol.isDead && game.deaths==2,"Mort alias shares the policy");
        script(g,"tfm.exec.disablePrespawnPreview()");
        check(game.luaPrespawnPreviewDisabled && Arrays.equals(carol.packets.get(carol.packets.size()-1),new byte[]{(byte)144,8,1}),"Preview default true packet fixture");
        Client late=new Client(server,"Late",10);late.room=game;
        game.sendLuaMapOptions(late);
        check(Arrays.equals(late.packets.get(0),new byte[]{(byte)144,8,1}),"Preview state is sent to late joiners/map loads");
        script(g,"tfm.exec.disablePrespawnPreview(false)");
        check(!game.luaPrespawnPreviewDisabled && Arrays.equals(carol.packets.get(carol.packets.size()-1),new byte[]{(byte)144,8,0}),"Preview restoration fixture");
        int noOptions=late.packets.size();game.sendLuaMapOptions(late);
        check(late.packets.size()==noOptions,"Default preview needs no map override");
        script(g,"tfm.exec.setAutoMapFlipMode(true)");
        for(int i=0;i<3;i++){game.selectMapFlip();check(game.ayna,"Persistent mirrored policy");}
        script(g,"tfm.exec.setAutoMapFlipMode(false)");
        for(int i=0;i<3;i++){game.selectMapFlip();check(!game.ayna,"Persistent unmirrored policy");}
        game.ayna=true;script(g,"tfm.exec.setAutoMapFlipMode(nil)");game.selectMapFlip();
        check(game.luaMapFlipMode==null && !game.ayna,"Nil restores normal module rotation, no stale flip");
        script(g,"tfm.exec.setAutoMapFlipMode()");check(game.luaMapFlipMode==null,"Omitted flip mode is nil");
        script(g,"tfm.exec.setAutoMapFlipMode(true); tfm.exec.newGame('<C><P/><Z/></C>',false)");
        check(game.loads==1 && !game.ayna && game.Map.xml.equals("<C><P/><Z/></C>"),"newGame false loads immediately and overrides automatic mirror");
        check(game.nextLuaMapFlip==null && Boolean.TRUE.equals(game.luaMapFlipMode),"One-map override does not replace automatic policy");
        game.selectMapFlip();check(game.ayna,"Automatic policy resumes next map");
        java.lang.reflect.Field reload=L_Room.class.getDeclaredField("last_time");reload.setAccessible(true);reload.setLong(lua,0);
        script(g,"tfm.exec.setAutoMapFlipMode(false); tfm.exec.newGame('<C><P/><Z/></C>',true)");
        check(game.loads==2 && game.ayna,"Explicit true loads mirrored despite automatic false");
        // Verify the actual map packet carries the selected mirror bit.
        try(ByteBufInputStream in=new ByteBufInputStream(new mfserver.data_out.MapData(game,game.Map).data(),true)) {
            check(in.readUnsignedShort()==5*256+2,"Map packet");in.readInt();in.readShort();in.readByte();
            int compressed=in.readInt();in.skipBytes(compressed);in.readUTF();in.readByte();
            check(in.readBoolean(),"Native map packet exposes mirroring");
        }
        game.selectMapFlip();check(!game.ayna,"Explicit mirror is consumed once");
        reload.setLong(lua,0);script(g,"tfm.exec.newGame(nil)");
        check(game.loads==3 && !game.ayna,"Omitted flipped follows automatic false");
        script(g,"tfm.exec.newGame(nil,true)");
        check(game.loads==3 && game.nextLuaMapFlip==null,"Throttled newGame does not leave a mirror override");
        script(g,"tfm.exec.disableMortCommand();tfm.exec.disablePrespawnPreview();tfm.exec.setAutoMapFlipMode(true)");
        game.nextLuaMapFlip=true;game.closeLua();
        check(!game.disableMortCommand && !game.luaPrespawnPreviewDisabled && game.luaMapFlipMode==null && game.nextLuaMapFlip==null && worker.interrupted,"Module close clears control flags");
        check(Arrays.equals(carol.packets.get(carol.packets.size()-1),new byte[]{(byte)144,8,0}),"Module close restores preview on clients");
    }

    static void checkSyncPacket(Client client, int expected) throws Exception {
        try(ByteBufInputStream in=client.last()) {
            check(in.readUnsignedShort()==257,"Existing sync transport envelope");
            int length=in.readUnsignedShort();
            check(in.readUnsignedByte()==8 && in.readUnsignedByte()==21,"Existing sync opcode");
            byte[] data=new byte[length-2];in.readFully(data);
            String body=new String(data,java.nio.charset.StandardCharsets.US_ASCII);
            check(body.equals("\u0001"+expected+"\u0001") && in.available()==0,"Sync code and empty legacy trailer");
        }
    }

    static String readNativeUtf(ByteBufInputStream in) throws Exception {
        byte[] bytes=new byte[in.readUnsignedShort()];in.readFully(bytes);
        return new String(bytes,java.nio.charset.StandardCharsets.UTF_8);
    }

    static void verifyLuaAudio(MFServer server) throws Exception {
        ControlRoom game=new ControlRoom(server);
        Client alpha=new Client(server,"AudioAlpha",21), beta=new Client(server,"AudioBeta",22);
        alpha.room=game;beta.room=game;game.clients.put("AudioAlpha",alpha);game.clients.put("AudioBeta",beta);
        LuaRoom lua=new LuaRoom(game);game.l_room=lua;
        new LUA_THREAD(lua,null);
        Globals g=JsePlatform.standardGlobals(lua);lua.global=g;
        script(g,"tfm.exec.playSound('s.mp3')");
        check(Arrays.equals(alpha.packets.get(0),new byte[]{(byte)144,38,0,5,115,46,109,112,51,0,70,0}),"Sound default independent packet fixture");
        check(Arrays.equals(alpha.packets.get(0),beta.packets.get(0)),"Sound broadcasts without target");
        int betaCount=beta.packets.size();
        script(g,"tfm.exec.playSound('s.mp3',150,70000,-70000,'AudioAlpha')");
        try(ByteBufInputStream in=alpha.last()) {
            check(in.readUnsignedShort()==144*256+38 && readNativeUtf(in).equals("s.mp3") && in.readShort()==100 && in.readBoolean() && in.readInt()==70000 && in.readInt()==-70000 && in.available()==0,"Positional sound uses int32 coordinates and limited volume");
        }
        check(beta.packets.size()==betaCount,"Targeted sound");
        script(g,"tfm.exec.playSound('s.mp3',-5,100,nil,'AudioAlpha')");
        try(ByteBufInputStream in=alpha.last()) {
            in.readUnsignedShort();readNativeUtf(in);
            check(in.readShort()==0 && !in.readBoolean() && in.available()==0,"Incomplete coordinate pair does not emit a positional trailer");
        }
        script(g,"tfm.exec.playMusic('m.mp3','ambient')");
        try(ByteBufInputStream in=beta.last()) {
            check(in.readUnsignedShort()==144*256+40 && readNativeUtf(in).equals("m.mp3") && readNativeUtf(in).equals("ambient") && in.readShort()==70 && !in.readBoolean() && in.readBoolean() && in.available()==0,"Music defaults and complete schema");
        }
        betaCount=beta.packets.size();
        script(g,"tfm.exec.playMusic('other.mp3','ambient',25,true,false,'AudioAlpha')");
        try(ByteBufInputStream in=alpha.last()) {
            check(in.readUnsignedShort()==144*256+40 && readNativeUtf(in).equals("other.mp3") && readNativeUtf(in).equals("ambient") && in.readShort()==25 && in.readBoolean() && !in.readBoolean() && in.available()==0,"Same channel, new source and explicit loop/fade");
        }
        check(beta.packets.size()==betaCount,"Targeted music");
        script(g,"tfm.exec.stopMusic('ambient','AudioAlpha')");
        try(ByteBufInputStream in=alpha.last()) {
            check(in.readUnsignedShort()==144*256+41 && readNativeUtf(in).equals("ambient") && !in.readBoolean() && in.available()==0,"Stop channel without fade-out");
        }
        check(beta.packets.size()==betaCount,"Targeted stop");
        script(g,"tfm.exec.stopMusic('ambient')");
        check(Arrays.equals(alpha.packets.get(alpha.packets.size()-1),beta.packets.get(beta.packets.size()-1)),"Stop broadcasts without target");
        script(g,"tfm.exec.playMusic('m.mp3','a'..string.char(0)..'b',0)");
        try(ByteBufInputStream in=alpha.last()) {
            in.readUnsignedShort();readNativeUtf(in);
            check(in.readUnsignedShort()==3 && in.readByte()==97 && in.readByte()==0 && in.readByte()==98,"Native UTF8 channel, not Java modified UTF8");
        }
        int noAudio=alpha.packets.size();
        script(g,"tfm.exec.playSound('s.mp3',70,nil,nil,'Missing');tfm.exec.playMusic('m.mp3','c',70,false,true,'Missing');tfm.exec.stopMusic('c','Missing')");
        check(alpha.packets.size()==noAudio,"Missing destinations do not broadcast audio");
        try {script(g,"tfm.exec.playMusic(string.rep('x',65536),'c')");throw new AssertionError("Oversized audio string accepted");}catch(LuaError expected){}
        check(alpha.packets.size()==noAudio,"Invalid audio sends no partial packet");
        script(g,"system.playMusic('none','AudioAlpha')");
        try(ByteBufInputStream in=alpha.last()) {
            check(in.readUnsignedShort()==257,"Existing system.playMusic extension keeps its transport");
        }
    }

    static void verifyLuaNpcs(MFServer server) throws Exception {
        ControlRoom game=new ControlRoom(server);game.Map=new map();game.Map.xml="<C/>";game.Map.name="NPC test";
        Client alpha=new Client(server,"NpcAlpha",31), beta=new Client(server,"NpcBeta",32);
        alpha.room=game;beta.room=game;game.clients.put("NpcAlpha",alpha);game.clients.put("NpcBeta",beta);
        game.clients_p.put(31,alpha);game.clients_p.put(32,beta);
        LuaRoom lua=new LuaRoom(game);game.l_room=lua;
        LUA_THREAD worker=new LUA_THREAD(lua,null);
        Globals g=JsePlatform.standardGlobals(lua);lua.global=g;
        script(g,"tfm.exec.setAieMode()");
        check(Arrays.equals(alpha.packets.get(0),new byte[]{(byte)144,30,1,(byte)0xe8,7}),"AIE default fixture with encoded sensitivity x1000");
        check(Arrays.equals(alpha.packets.get(0),beta.packets.get(0)),"AIE broadcasts by default");
        int betaCount=beta.packets.size();
        script(g,"tfm.exec.setAieMode(false,0.25,'NpcAlpha')");
        try(ByteBufInputStream in=alpha.last()) {
            check(in.readUnsignedShort()==144*256+30 && !in.readBoolean() && Packet.readEncoded(in)==250 && in.available()==0,"AIE disable and fractional sensitivity");
        }
        check(beta.packets.size()==betaCount,"AIE single-player target");
        int beforeInvalid=alpha.packets.size();
        try {script(g,"tfm.exec.setAieMode(true,0/0)");throw new AssertionError("Invalid AIE sensitivity accepted");}catch(LuaError expected){}
        script(g,"tfm.exec.setAieMode(true,1,'Missing')");
        check(alpha.packets.size()==beforeInvalid,"Invalid AIE sends nothing");
        script(g,"tfm.exec.addNPC('Guide',{})");
        int guideCode;
        try(ByteBufInputStream in=alpha.last()) {
            check(in.readUnsignedShort()==8*256+30,"NPC opcode");guideCode=in.readInt();
            check(guideCode<0 && readNativeUtf(in).equals("Guide") && in.readShort()==0 && !in.readBoolean(),"NPC identity/title/female defaults");
            check(readNativeUtf(in).equals("1;0,0,0,0,0,0,0,0,0"),"Default mouse look");
            check(Packet.readEncoded(in)==0 && Packet.readEncoded(in)==0 && Packet.readEncoded(in)==-1,"Default NPC coordinates and disabled emote");
            check(!in.readBoolean() && !in.readBoolean() && in.readByte()==0 && readNativeUtf(in).isEmpty() && in.available()==0,"NPC default direction, tracking, interaction and trailer");
        }
        check(Arrays.equals(alpha.packets.get(alpha.packets.size()-1),beta.packets.get(beta.packets.size()-1)),"NPC broadcast");
        betaCount=beta.packets.size();
        script(g,"tfm.exec.addNPC('Guide',{title=123,look='1;0,0,0,0,0,0,0,0,0',x=-70000,y=70000,female=true,lookLeft=true,lookAtPlayer=true,interactive=true},'NpcAlpha')");
        try(ByteBufInputStream in=alpha.last()) {
            check(in.readUnsignedShort()==8*256+30 && in.readInt()==guideCode && readNativeUtf(in).equals("Guide") && in.readShort()==123 && in.readBoolean(),"NPC update retains identity");
            readNativeUtf(in);
            check(Packet.readEncoded(in)==-70000 && Packet.readEncoded(in)==70000 && Packet.readEncoded(in)==-1,"NPC signed encoded positions");
            check(in.readBoolean() && in.readBoolean() && in.readByte()==12 && readNativeUtf(in).isEmpty() && in.available()==0,"Interactive NPC uses native Lua action 12");
        }
        check(beta.packets.size()==betaCount,"NPC individual destination");
        java.lang.reflect.Method receive=PlayerConnection.class.getDeclaredMethod("handle",ByteBuf.class);receive.setAccessible(true);
        byte[] clickBytes=new byte[]{1,(byte)149,20,0,5,71,117,105,100,101};
        ByteBuf click=Unpooled.wrappedBuffer(clickBytes);
        try {receive.invoke(alpha,click);}finally{click.release();}
        Event talk=worker.events.poll();
        check(talk!=null && talk.fonksiyon.equals("eventTalkToNPC") && talk.degerler[0].tojstring().equals("NpcAlpha") && talk.degerler[1].tojstring().equals("Guide"),"Real NPC receiver generates native event arguments");
        click=Unpooled.wrappedBuffer(clickBytes);
        try {receive.invoke(beta,click);}finally{click.release();}
        check(worker.events.isEmpty(),"NPC is not interactive for another player's view");
        script(g,"tfm.exec.addNPC('Guide',{interactive=false},'NpcAlpha')");
        click=Unpooled.wrappedBuffer(clickBytes);
        try {receive.invoke(alpha,click);}finally{click.release();}
        check(worker.events.isEmpty(),"Updating an NPC can revoke interaction");
        script(g,"tfm.exec.addNPC('Guide',{interactive=true})");
        lua.eventNewGame();worker.events.clear();
        click=Unpooled.wrappedBuffer(clickBytes);
        try {receive.invoke(alpha,click);}finally{click.release();}
        check(worker.events.isEmpty(),"Old map NPC clicks cannot reach the new round");
        int noNpc=alpha.packets.size();
        script(g,"tfm.exec.addNPC('Hidden',{interactive=true},'Missing')");
        try {script(g,"tfm.exec.addNPC('Bad',{title=70000})");throw new AssertionError("Invalid NPC title accepted");}catch(LuaError expected){}
        check(alpha.packets.size()==noNpc,"Absent targets and invalid NPCs send nothing");
    }

    static void verifyLuaSync(MFServer server) throws Exception {
        ControlRoom game=new ControlRoom(server);
        Client alpha=new Client(server,"Alpha",11), beta=new Client(server,"Beta",12);
        alpha.room=game;beta.room=game;alpha.ping=30;beta.ping=10;
        game.clients.put("Alpha",alpha);game.clients.put("Beta",beta);
        game.clients_p.put(11,alpha);game.clients_p.put(12,beta);
        LuaRoom lua=new LuaRoom(game);game.l_room=lua;
        LUA_THREAD worker=new LUA_THREAD(lua,null);
        Globals g=JsePlatform.standardGlobals(lua);lua.global=g;
        game.setSyncer();game.sendSync();
        script(g,"assert(tfm.exec.getPlayerSync()=='Beta')");
        check(!alpha.isSyncer && beta.isSyncer,"Automatic selection uses lowest ping");
        checkSyncPacket(alpha,12);checkSyncPacket(beta,12);
        script(g,"tfm.exec.setPlayerSync('Alpha');assert(tfm.exec.getPlayerSync()=='Alpha')");
        check(alpha.isSyncer && !beta.isSyncer,"Previous syncer loses authorization");
        checkSyncPacket(alpha,11);checkSyncPacket(beta,11);
        int unchanged=alpha.packets.size();
        script(g,"tfm.exec.setPlayerSync('Missing')");
        check(game.Syncer==11 && alpha.packets.size()==unchanged,"Missing sync target leaves state unchanged");
        script(g,"tfm.exec.setPlayerSync(nil);assert(tfm.exec.getPlayerSync()=='Beta')");
        check(!alpha.isSyncer && beta.isSyncer,"Nil requests automatic selection");
        int betaDelay=beta.packets.size();
        script(g,"tfm.exec.lowerSyncDelay('Alpha')");
        check(Arrays.equals(alpha.packets.get(alpha.packets.size()-1),new byte[]{5,52,1,(byte)144}) && beta.packets.size()==betaDelay,"Delay fixture 400 ms is targeted");
        lua.debug=true;lua.developer="NotAuthorized";
        int beforeRestricted=alpha.packets.size();
        script(g,"assert(tfm.exec.getPlayerSync()==nil);tfm.exec.lowerSyncDelay('Alpha')");
        check(alpha.packets.size()==beforeRestricted,"Restricted sync APIs preserve staff checks in interactive Lua");
        lua.debug=false;
        Client late=new Client(server,"LateSync",13);late.room=game;
        game.sendSyncTo(late);checkSyncPacket(late,12);check(!late.isSyncer,"Late join receives current coordinator");
        // Remove the selected connection and exercise the same re-election used by sendSync.
        game.clients.remove("Beta");game.clients_p.remove(12);game.sendSync();
        check(game.Syncer==11 && alpha.isSyncer,"Stale coordinator is replaced");
        game.clients.put("Beta",beta);game.clients_p.put(12,beta);alpha.ping=beta.ping=10;
        game.setSyncer();check(game.Syncer==11,"Equal pings have a stable tie-break");
        game.localSync=true;game.sendSync();
        check(alpha.isSyncer && beta.isSyncer,"Local mode preserves independent coordinators");
        checkSyncPacket(alpha,11);checkSyncPacket(beta,12);
        script(g,"assert(tfm.exec.getPlayerSync()==nil);tfm.exec.setPlayerSync('Alpha')");
        check(!game.localSync && alpha.isSyncer && !beta.isSyncer,"Explicit coordinator selects shared sync");
        script(g,"tfm.exec.setPlayerSync()");
        check(game.localSync && alpha.isSyncer && beta.isSyncer,"Automatic reset restores previous local mode");
        script(g,"tfm.exec.setPlayerSync('Beta')");game.closeLua();
        check(game.localSync && alpha.isSyncer && beta.isSyncer && worker.interrupted,"Module close restores original sync mode");
        game.clients.clear();game.clients_p.clear();game.setSyncer();
        check(game.Syncer==-1,"Empty room does not retain stale coordinator");
    }

    public static void main(String[] args) throws Exception {
        MFServer server = new MFServer(); MFServer.channel = new EmbeddedChannel();
        Room game = new Room(server, "es-luaverify"); game.Map = new map();
        game.Map.id = 123; game.Map.xml = "<C/>"; game.Map.name = "Author";
        Client alice = new Client(server, "Alice", 7), bob = new Client(server, "Bob", 8);
        alice.room = game; bob.room = game;
        game.clients.put("Alice",alice); game.clients.put("Bob",bob);
        game.clients_p.put(7,alice); game.clients_p.put(8,bob);
        LuaRoom room = new LuaRoom(game); game.l_room = room;
        LUA_THREAD worker = new LUA_THREAD(room, null);
        Globals g = JsePlatform.standardGlobals(room); room.global = g;
        room.playerList = room.getPlayerList();
        script(g, "assert(tfm.enum.particle.star==29 and tfm.enum.shamanObject.cannon==17) " +
                  "assert(tfm.enum.ground.ice==1 and tfm.enum.emote.dance==0 and tfm.enum.bonus.spring==3) " +
                  "print('hola',nil,7,setmetatable({},{__tostring=function() return 'meta' end})) " +
                  "r=tfm.get.room; assert(r.name=='es-luaverify' and r.currentMap=='@123' and r.xmlMapInfo.xml=='<C/>'); " +
                  "assert(type(debug.traceback)=='function' and debug.sethook==nil and debug.getregistry==nil); " +
                  "assert(type(debug.traceback(nil,1))=='string')");
        script(g,"system.disableChatCommandDisplay(nil)");
        check(room.isLuaCommandHidden("help")&&room.isLuaCommandHidden("any"),"Nil command hides every command");
        script(g,"system.disableChatCommandDisplay('help',false)");
        check(!room.isLuaCommandHidden("help")&&room.isLuaCommandHidden("any"),"Explicit visible command overrides hide-all");
        script(g,"system.disableChatCommandDisplay(nil,false);system.disableChatCommandDisplay('secret')");
        check(!room.isLuaCommandHidden("help")&&room.isLuaCommandHidden("secret"),"Unhide-all resets policy and single commands still work");
        check("hola\tnil\t7\tmeta".equals(room.printed), "print varargs and __tostring");
        Globals other = JsePlatform.standardGlobals(room);
        script(g,"tfm.enum.particle.star=999");
        check(other.get("tfm").get("enum").get("particle").get("star").toint()==29,"Enums isolated per VM");
        game.Map.id = 456; game.Map.xml = "<C><P/></C>"; game.Map.name = "Changed";
        game.maxPlayers = 37; game.password="secret"; game.ayna=true; game.isTribeHouse=true;
        script(g,"assert(r.currentMap=='@456' and r.xmlMapInfo.xml=='<C><P/></C>' and r.xmlMapInfo.author=='Changed') " +
                 "assert(r.maxPlayers==37 and r.passwordProtected and r.mirroredMap and r.isTribeHouse and r.community=='es')");

        // Decode a real movement request and verify the exposed Lua player.
        java.lang.reflect.Method movement = PlayerConnection.class.getDeclaredMethod("receiveMovement", ByteBufInputStream.class);
        movement.setAccessible(true);
        ByteBuf raw = Unpooled.buffer(); ByteBufOutputStream out = new ByteBufOutputStream(raw);
        Packet.writeEncoded(out,game.Round); out.writeBoolean(false); out.writeBoolean(true);
        for(int value:new int[]{1000,500,-12,8,0,0}) Packet.writeEncoded(out,value);
        out.writeBoolean(true); Packet.writeEncoded(out,0);
        try(ByteBufInputStream in=new ByteBufInputStream(raw,true)) { movement.invoke(alice,in); }
        room.playerList=room.getPlayerList();
        script(g,"local p=r.playerList.Alice; assert(p.movingLeft and not p.movingRight and not p.isFacingRight) " +
                 "assert(p.isJumping and p.id==7 and p.language==2 and p.community=='es')");

        raw=Unpooled.buffer();out=new ByteBufOutputStream(raw);
        Packet.writeEncoded(out,513);out.writeBoolean(true);
        for(int value:new int[]{70000,-70000,-12345,67890}) Packet.writeEncoded(out,value);
        try(ByteBufInputStream in=new ByteBufInputStream(raw,true)) {
            PlayerConnection.LuaKeyboardInput input=PlayerConnection.readLuaKeyboard(in);
            check(input.key==513 && input.down && input.x==70000 && input.y==-70000 && input.vx==-12345 && input.vy==67890 && in.available()==0,"Keyboard encoded fields including velocity trailer");
        }
        // Exercise the complete authenticated receive path. This independent
        // cipher fixture has counter 1 and plaintext: key=32/down/x=300/y=200,
        // vx=vy=0. Testing only readLuaKeyboard skipped the cipher selection.
        check(Packet.usesMsgCipher(29,2),"Keyboard must select the msg cipher");
        check(!Packet.usesMsgCipher(29,3),"Mouse input must not inherit the keyboard cipher flag");
        worker.events.clear();
        ByteBuf encrypted=Unpooled.wrappedBuffer(new byte[]{1,29,2,(byte)0xD4,0x12,0x37,(byte)0x80,(byte)0xCE,7,(byte)0x8D,0x6A});
        java.lang.reflect.Method receive=PlayerConnection.class.getDeclaredMethod("handle",ByteBuf.class);
        receive.setAccessible(true);
        int beforeIndex=encrypted.readerIndex();
        try {
            receive.invoke(alice,encrypted);
            check(encrypted.readerIndex()==beforeIndex && encrypted.getUnsignedByte(3)==0xD4,"Cipher leaves original frame unchanged");
        } finally { encrypted.release(); }
        Event keyEvent=worker.events.poll();
        check(keyEvent!=null && keyEvent.fonksiyon.equals("eventKeyboard") && keyEvent.degerler[0].tojstring().equals("Alice")
              && keyEvent.degerler[1].toint()==32 && keyEvent.degerler[2].toboolean()
              && keyEvent.degerler[3].toint()==300 && keyEvent.degerler[4].toint()==200,"Encrypted keyboard reaches event with correct arguments");

        script(g,"tick=0; timer=system.newTimer(function(id,a,b,c) " +
                 "assert(id==timer and a=='a' and b==nil and c==7); tick=tick+1; " +
                 "if tick==2 then system.removeTimer(id) end end,1,nil,'a',nil,7)");
        check(worker.events2.get(0).time==500 && worker.events2.get(0).loop,"Timer minimum/default repeat");
        long due=System.currentTimeMillis()+1000;
        worker.processTimers(due); worker.processTimers(due+500);
        check(g.get("tick").toint()==2 && worker.events2.isEmpty(),"Timer id/varargs and self cancellation");
        script(g,"hits=0; system.newTimer(function() system.removeTimer(cancelMe); " +
                 "system.newTimer(function() hits=hits+1 end,500,false) end,500,false); " +
                 "cancelMe=system.newTimer(function() error('cancelled timer ran') end,500,false)");
        worker.processTimers(System.currentTimeMillis()+1000);
        check(g.get("hits").toint()==0 && worker.events2.size()==1,"Timer mutation uses snapshot");
        worker.processTimers(System.currentTimeMillis()+1000);
        check(g.get("hits").toint()==1 && worker.events2.isEmpty(),"New one-shot fires once");
        script(g,"for i=1,40 do assert(system.newTimer(function() end,500,false)) end " +
                 "assert(system.newTimer(function() end,500,false)==nil)");
        worker.events2.clear();
        room.eventColorPicked("Alice",42,0x123456);
        Event event=worker.events.poll();
        check(event.fonksiyon.equals("eventColorPicked") && event.degerler[0].toint()==42 && event.degerler[1].tojstring().equals("Alice") && event.degerler[2].toint()==0x123456,"Color event argument order");

        script(g,"ui.addPopup(101,2,'prueba',nil,-70000,70000,400,true)");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==29*256+23 && in.readInt()==101 && in.readByte()==2 && in.readUTF().equals("prueba"),"Popup prefix");
            check(Packet.readEncoded(in)==-70000 && Packet.readEncoded(in)==70000 && Packet.readEncoded(in)==400 && !in.readBoolean() && in.available()==0,"Popup signed coordinates/fixed flag");
        }
        script(g,"ui.addTextArea(102,'alpha',nil,-70000,70000,200,30,nil,nil,0.337,true)");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==29*256+20 && in.readInt()==102 && in.readUTF().equals("alpha"),"Text prefix");
            for(int expected:new int[]{-70000,70000,200,30})check(Packet.readEncoded(in)==expected,"Text coordinate");
            check(in.readInt()==0x324650 && in.readInt()==0 && in.readUnsignedByte()==34 && !in.readBoolean() && in.available()==0,"Text defaults/alpha rounding and native fixed layer");
        }
        script(g,"ui.addTextArea(103,'defaults')");
        try(ByteBufInputStream in=alice.last()) {
            in.readUnsignedShort();in.readInt();in.readUTF();
            for(int i=0;i<4;i++)Packet.readEncoded(in);
            in.readInt();in.readInt();check(in.readUnsignedByte()==100,"Default opaque alpha");
        }
        script(g,"tfm.exec.removeImage(88,true)");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==29*256+18 && in.readInt()==88 && in.readBoolean() && in.available()==0,"Remove image fadeOut Boolean");
        }
        int beforeBob=bob.packets.size();
        script(g,"tfm.exec.removeImage(89,'Alice')");
        check(bob.packets.size()==beforeBob,"Legacy image target remains supported");
        script(g,"tfm.exec.removeJoint(-12)");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==29*256+31 && in.readShort()==-12 && in.available()==0,"Remove joint schema");
        }
        script(g,"tfm.exec.giveConsumables('Alice','800')");
        check(room.consumableId==800 && room.consumableAmount==1,"Consumables signature/default amount");
        script(g,"tfm.exec.addPhysicObject(70000,-70000,70000,{})");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==29*256+28 && Packet.readEncoded(in)==70000 && !in.readBoolean() && in.readByte()==0,"Ground encoded ID and default type");
            for(int expected:new int[]{-70000,70000,10,10})check(Packet.readEncoded(in)==expected,"Ground geometry/default dimensions");
            check(!in.readBoolean(),"Ground default foreground");
            for(int expected:new int[]{30,20,0})check(Packet.readEncoded(in)==expected,"Ground friction/restitution/angle defaults");
            check(!in.readBoolean() && in.readInt()==0 && in.readBoolean() && in.readBoolean() && !in.readBoolean(),"Default collisions are enabled");
            for(int i=0;i<3;i++)check(Packet.readEncoded(in)==0,"Default mass/damping");
            check(!in.readBoolean() && in.readUTF().isEmpty() && !in.readBoolean() && in.available()==0,"Complete native ground trailer");
        }
        int beforeGroundBob=bob.packets.size();
        script(g,"tfm.exec.addPhysicObject(9,100,200,{type=12,width=400,height=30,dynamic=true,foreground=true,friction=0.45,restitution=1.25,angle=-90,color=0,miceCollision=false,groundCollision=false,fixedRotation=true,mass=5,linearDamping=0.25,angularDamping=0.75,contactListener=true},'Alice')");
        check(bob.packets.size()==beforeGroundBob,"Legacy per-player ground target");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==29*256+28 && Packet.readEncoded(in)==9 && in.readBoolean() && in.readByte()==12,"Dynamic ground prefix");
            for(int expected:new int[]{100,200,400,30})check(Packet.readEncoded(in)==expected,"Explicit ground geometry");
            check(in.readBoolean(),"Explicit foreground");
            for(int expected:new int[]{45,125,-90})check(Packet.readEncoded(in)==expected,"Decimals scaled, angle stays degrees");
            check(in.readBoolean() && in.readInt()==0 && !in.readBoolean() && !in.readBoolean() && in.readBoolean(),"Explicit black color and collision flags");
            for(int expected:new int[]{5,25,75})check(Packet.readEncoded(in)==expected,"Independent angular damping");
            check(!in.readBoolean() && in.readUTF().isEmpty() && in.readBoolean() && in.available()==0,"Contact listener flag");
        }
        script(g,"tfm.exec.removePhysicObject(70000)");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==29*256+29 && Packet.readEncoded(in)==70000 && in.available()==0,"Remove ground uses the same encoded ID");
        }
        script(g,"tfm.exec.addJoint(4,1,2,{type=2,point1='-10, +20',point2='30,-40',point3='-50,60',point4='70,-80',frequency=2.5,damping=0.75,line=3,color=0x123456,alpha=0.4,foreground=true,axis='-1,0',angle=0,limit1=-2.5,limit2=0,forceMotor=4.25,speedMotor=-3.5,ratio=0.75})");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==29*256+30 && in.readShort()==4 && in.readShort()==1 && in.readShort()==2 && in.readByte()==2,"Joint header");
            for(int[] point:new int[][]{{-10,20},{30,-40},{-50,60},{70,-80}})
                check(in.readBoolean() && in.readShort()==point[0] && in.readShort()==point[1],"Signed anchors including point4");
            check(in.readShort()==250 && in.readShort()==75 && in.readBoolean() && in.readShort()==3 && in.readInt()==0x123456 && in.readShort()==40 && in.readBoolean(),"Joint graphics have one flag and correct field alignment");
            check(in.readShort()==-1 && in.readShort()==0 && in.readBoolean() && in.readShort()==0,"Joint axis and explicit zero angle");
            for(int expected:new int[]{-250,0,425,-350})check(in.readBoolean() && in.readShort()==expected,"Joint limits/motor optional presence");
            check(in.readShort()==75 && in.available()==0,"Joint ratio and complete packet");
        }
        script(g,"tfm.exec.addJoint(5,1,2,{})");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==29*256+30,"Default joint packet");in.readShort();in.readShort();in.readShort();in.readByte();
            for(int i=0;i<4;i++)check(!in.readBoolean() && in.readInt()==0,"Missing anchors stay absent");
            check(in.readShort()==0 && in.readShort()==0 && !in.readBoolean(),"Default joint remains invisible");
            check(in.readShort()==1 && in.readInt()==0 && in.readShort()==100 && !in.readBoolean(),"Default joint graphics values");
            check(in.readInt()==0,"Default joint axis");
            for(int i=0;i<5;i++)check(!in.readBoolean() && in.readShort()==0,"Absent angle and motor fields");
            check(in.readShort()==100 && in.available()==0,"Default ratio");
        }
        int beforeBadJoint=alice.packets.size();
        for(String invalid:new String[]{"{point1='10'}","{point1='2,x'}","{point4='40000,0'}","{damping=0/0}"}) {
            try {script(g,"tfm.exec.addJoint(6,1,2,"+invalid+")");throw new AssertionError("Invalid joint accepted");}catch(LuaError expected){}
        }
        check(alice.packets.size()==beforeBadJoint,"Invalid joints send no partial packets");
        // Pass a complete plaintext 149,19 frame through the real receiver.
        worker.events.clear();
        ByteBuf contact=Unpooled.buffer();out=new ByteBufOutputStream(contact);
        out.writeByte(2);out.writeByte(149);out.writeByte(19);
        for(int n:new int[]{9,100,200,105,215,-125,250})Packet.writeEncoded(out,n);
        try {receive.invoke(alice,contact);}finally{contact.release();}
        Event touch=worker.events.poll();
        check(touch!=null && touch.fonksiyon.equals("eventContactListener") && touch.degerler[0].tojstring().equals("Alice") && touch.degerler[1].toint()==9,"Contact event signature");
        LuaValue info=touch.degerler[2];
        check(info.get("playerX").toint()==100 && info.get("playerY").toint()==200 && info.get("contactX").toint()==105 && info.get("contactY").toint()==215 && info.get("speedX").todouble()==-1.25 && info.get("speedY").todouble()==2.5,"Contact info pixel coordinates and signed velocities");
        script(g,"tfm.exec.freezePlayer('Alice')");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==5*256+34 && in.readInt()==7 && in.readBoolean() && in.readBoolean() && in.available()==0,"Freeze default flags");
        }
        check(Arrays.equals(alice.packets.get(alice.packets.size()-1),bob.packets.get(bob.packets.size()-1)),"Freeze is visible to all players");
        script(g,"tfm.exec.freezePlayer('Alice',false,false)");
        try(ByteBufInputStream in=alice.last()) {
            in.readUnsignedShort();in.readInt();check(!in.readBoolean() && !in.readBoolean() && in.available()==0,"Unfreeze without ice");
        }
        for(double[] sizes:new double[][]{{0.5,50},{0,10},{10,500}}) {
            script(g,"tfm.exec.changePlayerSize('Alice',"+sizes[0]+")");
            try(ByteBufInputStream in=alice.last()) {
                check(in.readUnsignedShort()==5*256+31 && in.readInt()==7 && in.readUnsignedShort()==(int)sizes[1] && !in.readBoolean() && in.available()==0,"Fractional size and API limits");
            }
        }
        script(g,"tfm.exec.changePlayerSize('Alice')");
        try(ByteBufInputStream in=alice.last()) {in.readUnsignedShort();in.readInt();check(in.readUnsignedShort()==100,"Default size resets to 1");}
        script(g,"tfm.exec.setWorldGravity(-1.25,3.5)");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==5*256+28 && in.readInt()==0 && in.readInt()==-1250 && in.readInt()==3500 && in.available()==0,"Gravity sign, fractional scaling and duration");
        }
        script(g,"tfm.exec.setWorldGravity()");
        try(ByteBufInputStream in=alice.last()) {in.readUnsignedShort();in.readInt();check(in.readInt()==0 && in.readInt()==10000 && in.available()==0,"Default gravity");}
        LuaTable object=new LuaTable();
        for(String key:new String[]{"x","y","vx","vy","angle"})object.set(key,10);
        game.objectList.put(70000,object);
        script(g,"tfm.exec.moveObject(70000,-70000,70000,true,-1.25,2.5,true,-90,true)");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==4*256+7 && !in.readBoolean(),"Move shaman object discriminator");
            check(Packet.readEncoded(in)==70000 && Packet.readEncoded(in)==-70000 && Packet.readEncoded(in)==70000 && in.readBoolean(),"Move encoded ID/position");
            check(Packet.readEncoded(in)==-125 && Packet.readEncoded(in)==250 && in.readBoolean() && Packet.readEncoded(in)==-90 && in.readBoolean() && in.available()==0,"Move encoded velocity/angle flags");
        }
        check(object.get("x").toint()==-69990 && object.get("y").toint()==70010 && object.get("vx").todouble()==8.75 && object.get("vy").todouble()==12.5 && object.get("angle").toint()==-80,"Object offsets reflected in Lua state");
        script(g,"tfm.exec.movePhysicObject(70000,100,200)");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==4*256+7 && in.readBoolean(),"Move ground has separate discriminator");
            check(Packet.readEncoded(in)==70000 && Packet.readEncoded(in)==100 && Packet.readEncoded(in)==200 && !in.readBoolean(),"Ground position");
            check(Packet.readEncoded(in)==0 && Packet.readEncoded(in)==0 && !in.readBoolean() && Packet.readEncoded(in)==0 && !in.readBoolean() && in.available()==0,"Ground optional defaults");
        }
        check(object.get("x").toint()==-69990,"Ground ID must not mutate a shaman object with the same ID");
        script(g,"tfm.exec.moveObject(70000,0,0)");
        check(object.get("x").toint()==-69990 && object.get("vx").todouble()==8.75 && object.get("angle").toint()==0,"Native zero preserves position/speed, resets angle");
        int beforeInvalid=alice.packets.size();
        try {script(g,"tfm.exec.setWorldGravity(0/0,10)");throw new AssertionError("NaN accepted");}catch(LuaError expected){}
        check(alice.packets.size()==beforeInvalid,"Invalid physics must not send partial packets");
        script(g,"tfm.exec.linkMice('Alice','Bob')");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==5*256+48 && in.readBoolean() && in.readInt()==7 && in.readInt()==8 && in.available()==0,"Link native two-player schema/default");
        }
        script(g,"tfm.exec.linkMice('Alice','Bob',false)");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==5*256+48 && !in.readBoolean() && in.readInt()==7 && in.available()==0,"Unlink has only one player ID");
        }
        int noLink=alice.packets.size();
        script(g,"tfm.exec.linkMice('Alice','Alice'); tfm.exec.linkMice('Alice','Missing')");
        check(alice.packets.size()==noLink,"No self-link or link to absent player");
        int beforeTransformBob=bob.packets.size();
        script(g,"tfm.exec.giveTransformations('Alice')");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==27*256+10 && in.readBoolean() && in.available()==0,"Transformation permission default true");
        }
        check(bob.packets.size()==beforeTransformBob,"Transformation permission is targeted");
        alice.isDead=false;
        ByteBuf transform=Unpooled.wrappedBuffer(new byte[]{3,27,11,0,6});
        try {receive.invoke(alice,transform);}finally{transform.release();}
        try(ByteBufInputStream in=bob.last()) {
            check(in.readUnsignedShort()==27*256+11 && in.readInt()==7 && in.readShort()==6 && in.available()==0,"Enabled transformation accepted and relayed");
        }
        script(g,"tfm.exec.giveTransformations('Alice',false)");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==27*256+10 && !in.readBoolean() && in.available()==0,"Transformation permission can be revoked");
        }
        int deniedTransform=bob.packets.size();
        transform=Unpooled.wrappedBuffer(new byte[]{4,27,11,0,6});
        try {receive.invoke(alice,transform);}finally{transform.release();}
        check(bob.packets.size()==deniedTransform,"Revocation also updates server authorization");
        alice.x=130;alice.y=230;
        int balloonId=game.ObjectID.get()+1;
        script(g,"tfm.exec.attachBalloon('Alice')");
        try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(alice.packets.get(alice.packets.size()-2)),true)) {
            check(in.readUnsignedShort()==5*256+20 && in.readInt()==balloonId,"Balloon uses shared object ID allocator");
            for(int n:new int[]{28,130,205,0,0,0})check(Packet.readEncoded(in)==n,"Balloon type/position/motion");
            check(!in.readBoolean() && in.readUnsignedByte()==0 && in.readUnsignedByte()==0 && in.available()==0,"Balloon default ghost/native color variant");
        }
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==144*256+20 && in.readInt()==7 && in.readInt()==balloonId && in.readInt()==1000 && in.available()==0,"Balloon attach references spawned ID and default lift");
        }
        check(game.objectList.get(balloonId).get("type").toint()==28,"Balloon is tracked as Lua shaman object");
        script(g,"tfm.exec.attachBalloon('Alice',true,99,true,0.75)");
        try(ByteBufInputStream in=alice.last()) {
            in.readUnsignedShort();in.readInt();check(in.readInt()==balloonId+1 && in.readInt()==750 && in.available()==0,"New balloon ID and fractional lift");
        }
        try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(alice.packets.get(alice.packets.size()-2)),true)) {
            in.readUnsignedShort();in.readInt();check(Packet.readEncoded(in)==31,"Native color variant, not RGB=4");
            for(int i=0;i<5;i++)Packet.readEncoded(in);
            in.readBoolean();check(in.readUnsignedByte()==1 && in.readUnsignedByte()==0 && in.available()==0,"Ghost balloon without a fake RGB customization");
        }
        int beforeDetach=alice.packets.size(), beforeDetachId=game.ObjectID.get();
        script(g,"tfm.exec.attachBalloon('Alice',false)");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==144*256+21 && in.readInt()==7 && in.available()==0,"Balloon detach schema");
        }
        check(alice.packets.size()==beforeDetach+1 && game.ObjectID.get()==beforeDetachId,"Detach never spawns a balloon");
        int beforeBadBalloon=alice.packets.size();
        try {script(g,"tfm.exec.attachBalloon('Alice',true,1,false,math.huge)");throw new AssertionError("Invalid balloon speed accepted");}catch(LuaError expected){}
        script(g,"tfm.exec.attachBalloon('Missing'); tfm.exec.giveTransformations('Missing')");
        check(alice.packets.size()==beforeBadBalloon && game.ObjectID.get()==beforeDetachId,"Invalid or missing-target balloon sends nothing");
        script(g,"tfm.exec.addBonus()");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==5*256+14,"Bonus packet");
            for(int n:new int[]{0,0,1,0,0})check(Packet.readEncoded(in)==n,"Bonus default fields");
            check(in.readBoolean() && in.available()==0,"Bonus default visibility");
        }
        int bonusBob=bob.packets.size();
        script(g,"tfm.exec.addBonus(tfm.enum.bonus.point,-70000,70000,123456,-90,false,'Alice')");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==5*256+14,"Targeted point packet");
            for(int n:new int[]{-70000,70000,0,-90,123456})check(Packet.readEncoded(in)==n,"Bonus encoded field order");
            check(!in.readBoolean() && in.available()==0,"Invisible point packet");
        }
        check(bob.packets.size()==bonusBob,"Bonus target does not leak to other players");
        script(g,"tfm.exec.removeBonus(123456,'Alice')");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==5*256+15 && in.readInt()==123456 && in.available()==0,"Remove bonus ID is int32");
        }
        check(bob.packets.size()==bonusBob,"Targeted remove bonus");
        script(g,"tfm.exec.removeBonus()");
        try(ByteBufInputStream in=bob.last()) {
            check(in.readUnsignedShort()==5*256+15 && in.readInt()==0 && in.available()==0,"Default removal broadcasts ID zero");
        }
        int badBonus=alice.packets.size();
        script(g,"tfm.exec.addBonus(0,10,20,4,0,true,'Missing'); tfm.exec.removeBonus(4,'Missing')");
        try {script(g,"tfm.exec.addBonus(999)");throw new AssertionError("Invalid bonus accepted");}catch(LuaError expected){}
        check(alice.packets.size()==badBonus,"Missing target and unsupported type send no bonus");
        java.lang.reflect.Field defilante=PlayerConnection.class.getDeclaredField("defilante");defilante.setAccessible(true);
        int oldPoints=defilante.getInt(alice);
        worker.events.clear();
        ByteBuf pickup=Unpooled.wrappedBuffer(new byte[]{5,5,25,0,1,(byte)0xE2,0x40}); // int32 123456
        try {receive.invoke(alice,pickup);}finally{pickup.release();}
        Event grabbed=worker.events.poll();
        check(grabbed!=null && grabbed.fonksiyon.equals("eventPlayerBonusGrabbed") && grabbed.degerler[0].tojstring().equals("Alice") && grabbed.degerler[1].toint()==123456,"Bonus event carries actual ID");
        check(defilante.getInt(alice)==oldPoints+1,"Existing defilante counter is preserved");
        pickup=Unpooled.wrappedBuffer(new byte[]{6,5,25,0,0,0,0});
        try {receive.invoke(alice,pickup);}finally{pickup.release();}
        grabbed=worker.events.poll();check(grabbed!=null && grabbed.degerler[1].toint()==0,"Map point keeps ID zero");
        alice.isDead=true;
        pickup=Unpooled.wrappedBuffer(new byte[]{7,5,25,0,0,0,9});
        try {receive.invoke(alice,pickup);}finally{pickup.release();}
        check(worker.events.isEmpty() && defilante.getInt(alice)==oldPoints+2,"Dead players do not generate pickup callbacks or points");
        alice.isDead=false;
        script(g,"tfm.exec.setPlayerGravityScale('Alice')");
        check(Arrays.equals(alice.packets.get(alice.packets.size()-1),new byte[]{(byte)144,32,7,(byte)0xe8,7,(byte)0xe8,7}),"Gravity default fixture: encoded player ID and two scales x1000");
        check(Arrays.equals(alice.packets.get(alice.packets.size()-1),bob.packets.get(bob.packets.size()-1)),"Gravity affects the named body on every client");
        script(g,"tfm.exec.setPlayerGravityScale('Alice',-1.25,0.5)");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==144*256+32 && Packet.readEncoded(in)==7 && Packet.readEncoded(in)==-1250 && Packet.readEncoded(in)==500 && in.available()==0,"Signed gravity and optional wind scaling");
        }
        script(g,"tfm.exec.setPlayerGravityScale('Alice',0)");
        try(ByteBufInputStream in=alice.last()) {
            in.readUnsignedShort();Packet.readEncoded(in);
            check(Packet.readEncoded(in)==0 && Packet.readEncoded(in)==1000 && in.available()==0,"Zero gravity keeps default wind");
        }
        int badEnvironment=alice.packets.size();
        for(String invalid:new String[]{"0/0","math.huge","1e20"}) {
            try {script(g,"tfm.exec.setPlayerGravityScale('Alice',"+invalid+")");throw new AssertionError("Invalid gravity accepted");}catch(LuaError expected){}
        }
        script(g,"tfm.exec.setPlayerGravityScale('Missing',0.5); tfm.exec.setPlayerNightMode(true,'Missing')");
        check(alice.packets.size()==badEnvironment,"Invalid scales and absent targets send no packets");
        script(g,"tfm.exec.setPlayerNightMode()");
        check(Arrays.equals(alice.packets.get(alice.packets.size()-1),new byte[]{(byte)144,33,1}),"Night mode default fixture");
        check(Arrays.equals(alice.packets.get(alice.packets.size()-1),bob.packets.get(bob.packets.size()-1)),"Default night mode broadcasts");
        int nightBob=bob.packets.size();
        script(g,"tfm.exec.setPlayerNightMode(false,'Alice')");
        check(Arrays.equals(alice.packets.get(alice.packets.size()-1),new byte[]{(byte)144,33,0}) && bob.packets.size()==nightBob,"Night mode can be disabled for one player");
        script(g,"ui.setBackgroundColor('#12aBcD')");
        check(Arrays.equals(alice.packets.get(alice.packets.size()-1),new byte[]{(byte)144,25,0,0x12,(byte)0xab,(byte)0xcd}),"Background sends RGB int32, not UTF");
        check(Arrays.equals(alice.packets.get(alice.packets.size()-1),bob.packets.get(bob.packets.size()-1)),"Background applies to all present clients");
        script(g,"ui.setBackgroundColor()");
        try(ByteBufInputStream in=alice.last()) {
            check(in.readUnsignedShort()==144*256+25 && in.readInt()==0x6a7495 && in.available()==0,"Default background color");
        }
        int badColor=alice.packets.size();
        for(String invalid:new String[]{"#123","red","#GG0000","0x123456"}) {
            try {script(g,"ui.setBackgroundColor('"+invalid+"')");throw new AssertionError("Invalid color accepted");}catch(LuaError expected){}
        }
        check(alice.packets.size()==badColor,"Invalid colors send no partial packets");
        script(g,"system.newTimer(function() error('timer survived exit') end,500,false)");
        try {script(g,"system.exit(); afterExit=true");}
        catch(LimiterLib.ScriptInterruptException expected) { /* Host shutdown is deliberately not catchable by Lua. */ }
        catch(LuaError expected) {
            check(expected.getCause() instanceof LimiterLib.ScriptInterruptException,"Exit interruption cause");
        }
        check(worker.interrupted && worker.events2.isEmpty() && game.l_room==null && g.get("afterExit").isnil(),"Exit stops VM and clears timers");
        worker.processTimers(System.currentTimeMillis()+1000);
        // Exercise normal exit through the actual interactive executor too,
        // not just a direct LuaClosure call. No JVM socket is opened.
        MFServer.instance=server;
        LuaRoom interactive=new LuaRoom(game);game.l_room=interactive;
        LUA_THREAD2 interactiveWorker=new LUA_THREAD2(interactive,"system.exit()");
        java.util.concurrent.atomic.AtomicReference<Throwable> failure=new java.util.concurrent.atomic.AtomicReference<>();
        interactiveWorker.setUncaughtExceptionHandler((thread,error)->failure.set(error));
        interactiveWorker.start();interactiveWorker.join(2000);
        check(!interactiveWorker.isAlive() && failure.get()==null && game.l_room==null,"Interactive exit is quiet and terminates");
        verifyLuaControls(server);
        verifyLuaSync(server);
        verifyLuaAudio(server);
        verifyLuaNpcs(server);
        verifyLuaFiles(server);
        verifyLuaEventInterval(server);
        verifyLuaEventBanner(server);
        verifyLuaAdventurePoints(server);
        verifyLuaEventRewards(server);
        verifyPlayerCollision(server);
        verifyLuaInterfaceLayers(server);
        if(args.length>0)verifyOfficialParkour(server,java.nio.file.Paths.get(args[0]));
        if(args.length>1)verifyOfficialPowers(server,java.nio.file.Paths.get(args[1]));
        if(args.length>2)verifyForumDeathmatch(server,java.nio.file.Paths.get(args[2]));
        System.out.println("LUA_API_CORE_OK enums=5 timers=40 physics=true contact=true link=true balloon=true transformations=true bonus=true environment=true controls=true sync=true audio=true npc=true aie=true files=true eventRewards=true eventShop=true exit=true");
        System.exit(0);
    }
}
