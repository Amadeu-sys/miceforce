import mfserver.main.*;
import mfserver.net.*;
import mfserver.util.*;
import veritabani.*;
import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import java.lang.reflect.*;
import java.util.*;
import org.bson.Document;

public class VerifyModeration {
    static void check(boolean value,String reason){if(!value)throw new AssertionError(reason);}
    static class Client extends PlayerConnection {
        final List<byte[]> packets=new ArrayList<>();
        volatile java.util.concurrent.CountDownLatch awaited;
        Client(MFServer s,String name,int rank){super(new ClientHandler(s,"127.0.0.1"),new EmbeddedChannel());kullanici=new Kullanici();kullanici.isim=name;kullanici.yetki=rank;state=ConnectionState.LOGINED;}
        public void sendPacket(ByteBuf p){byte[] b=new byte[p.readableBytes()];p.readBytes(b);p.release();packets.add(b);if(awaited!=null)awaited.countDown();}
    }
    static Method handler;
    static void request(Client c,int cc,Object... fields)throws Exception{
        ByteBuf p=Unpooled.buffer();ByteBufOutputStream out=new ByteBufOutputStream(p);
        out.writeByte((c.incID+1)%100);out.writeByte(25);out.writeByte(cc);
        for(Object field:fields)if(field instanceof String)out.writeUTF((String)field);else out.writeBoolean((Boolean)field);
        try{handler.invoke(c,p);if(c.kullanici.yetki>=4)check(!p.isReadable(),"Unread Modopwet request fields");}finally{p.release();}
    }
    static Raporlar report(MFServer s,String name,Room room,int age,int count){
        Client target=new Client(s,name,1);target.room=room;s.clients.put(name,target);
        Raporlar r=new Raporlar();r.ad=name;r.dil=room.lang;r.oda=room.name;r.surev=MFServer.timestamp()-age;
        for(int i=0;i<count;i++){Rapor p=new Rapor();p.raporlayan="Reporter"+i;p.sebep="Razón áé "+i;p.karma=10+i;p.typ=1;p.createdAt=MFServer.timestamp()-120-i*60;r.arr.add(p);}
        s.RaporSistemi.put(name,r);return r;
    }
    static List<String> decode(Client c,Map<String,Raporlar> expected)throws Exception{
        byte[] raw=c.packets.get(c.packets.size()-1);List<String> result=new ArrayList<>();
        try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(raw),true)){
            check(in.readUnsignedShort()==6402,"Report list packet");int count=in.readByte();check(count>=0&&count<=60,"Native signed row count");
            for(int i=0;i<count;i++){
                check(in.readByte()==0,"Active report category");int id=in.readUnsignedShort();String lang=in.readUTF(),name=in.readUTF(),room=in.readUTF();result.add(name);
                check(expected.containsKey(name)&&id==expected.get(name).id,"Stable report identity");check(!lang.isEmpty()&&!room.isEmpty(),"Report community/room");
                int mods=in.readByte();for(int j=0;j<mods;j++)in.readUTF();check(in.readInt()==0,"Unavailable total played hours");
                int reporters=in.readByte();check(reporters==Math.min(127,expected.get(name).arr.size()),"Reporter count");
                for(int j=0;j<reporters;j++){
                    check(in.readUTF().equals("Reporter"+j)&&in.readShort()==10+j,"Reporter identity/karma");check(in.readUTF().equals("Razón áé "+j)&&in.readByte()==1,"Reporter reason/type");
                    check(in.readShort()==2+j,"Actual reporter age in minutes");
                }
                boolean muted=in.readBoolean();check(muted==name.equals("Carol"),"Mute status");
                if(muted)check(in.readUTF().equals("Mod")&&in.readUnsignedShort()==3&&in.readUTF().equals("Flood"),"Mute metadata alignment");
            }
            check(in.available()==0,"Trailing or misaligned report data");
        }
        return result;
    }
    public static void main(String[] args)throws Exception{
        handler=PlayerConnection.class.getDeclaredMethod("handlePacket",ByteBuf.class);handler.setAccessible(true);
        MFServer s=new MFServer();MFServer.channel=new EmbeddedChannel();MFServer.susturmalar.clear();MFServer.yasaklamalar.clear();
        Room es=new Room(s,"es-modtest"),en=new Room(s,"en-modtest");es.lang="ES";en.lang="EN";
        Client mod=new Client(s,"Mod",4);Map<String,Raporlar> expected=new HashMap<>();
        expected.put("Alice",report(s,"Alice",es,1200,2));expected.put("Bob",report(s,"Bob",en,500,1));expected.put("Carol",report(s,"Carol",es,100,3));
        Yasaklama mute=new Yasaklama();mute.yasaklayan="Mod";mute.surev=3;mute.sebep="Flood";MFServer.susturmalar.put("Carol",mute);
        request(mod,2,true);check(mod.packets.size()==2,"Open did not send communities and reports");
        try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(mod.packets.get(0)),true)){
            check(in.readUnsignedShort()==6412,"Community packet identifier");int n=in.readUnsignedShort();Set<String> codes=new HashSet<>();for(int i=0;i<n;i++)check(codes.add(in.readUTF()),"Duplicate community");
            check(codes.containsAll(Arrays.asList("ALL","ES","EN","FR"))&&in.available()==0,"Incomplete community catalog");
        }
        check(decode(mod,expected).equals(Arrays.asList("Carol","Alice")),"Initial single-reporter filter / time order");
        request(mod,26,"ALL",true,false,true);check(decode(mod,expected).equals(Arrays.asList("Carol","Alice","Bob")),"Report count descending");
        request(mod,26,"ALL",true,false,false);check(decode(mod,expected).equals(Arrays.asList("Bob","Alice","Carol")),"Report count ascending");
        request(mod,26,"ALL",true,true,false);check(decode(mod,expected).equals(Arrays.asList("Alice","Bob","Carol")),"Chronological ascending");
        request(mod,26,"es",true,true,true);check(decode(mod,expected).equals(Arrays.asList("Carol","Alice")),"Community filter");
        request(mod,26,"gb",true,true,true);check(decode(mod,expected).equals(Arrays.asList("Bob")),"English community alias");
        int sent=mod.packets.size();request(mod,2,false);request(mod,26,"ALL",true,true,true);check(mod.packets.size()==sent,"Closed panel refreshed");
        request(mod,2,true);check(decode(mod,expected).size()==3,"Reopen lost filters");
        Client normal=new Client(s,"Normal",1);request(normal,2,true);request(normal,26,"ALL",true,true,true);check(normal.packets.isEmpty(),"Non-moderator read reports");
        report(s,"Expired",es,1900,2);Raporlar handled=report(s,"Handled",es,50,2);handled.silen="Mod";s.clients.remove("Bob");
        request(mod,26,"ALL",true,true,true);check(decode(mod,expected).equals(Arrays.asList("Carol","Alice")),"Expired/handled/offline report leaked into active list");
        for(int i=0;i<80;i++){String name="Extra"+i;expected.put(name,report(s,name,es,80,2));}
        request(mod,26,"ALL",true,false,true);check(decode(mod,expected).size()==60,"Native row cap");
        s.RaporSistemi.clear();request(mod,26,"ALL",true,true,true);check(decode(mod,expected).isEmpty(),"Empty report list");
        s.clients.put("Mod",mod);s.clients.put("Normal",normal);
        Client alice=(Client)s.clients.get("Alice");alice.kullanici.code=42;
        mod.packets.clear();alice.packets.clear();
        normal.moderationSonar("Alice","");normal.moderationPhysics("Alice");check(normal.packets.isEmpty(),"Non-moderator used diagnostic tools");
        mod.moderationSonar("alice","");
        try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(alice.packets.get(0)),true)){
            check(in.readUnsignedShort()==36919&&in.readInt()==42&&in.readBoolean()&&in.readShort()==1&&in.available()==0,"Current sonar initialization packet");
        }
        sonarEvent(alice,1,37,123);check(window(mod).contains("←  123 ms"),"Keyboard events not routed to native sonar");
        sonarEvent(alice,3,39,300);check(window(mod).contains("REPETICIÓN →"),"Held-key diagnostic missing");
        Client second=new Client(s,"Second",4);s.clients.put("Second",second);second.moderationSonar("Alice","");
        int before=alice.packets.size();mod.moderationSonar("Alice","fin");check(alice.packets.size()==before,"One observer stopped another observer's capture");
        int modCount=mod.packets.size();sonarEvent(alice,1,38,90);check(mod.packets.size()==modCount&&window(second).contains("↑"),"Closed sonar still received data");
        second.moderationSonar("Alice","end");
        try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(alice.packets.get(alice.packets.size()-1)),true)){
            check(in.readUnsignedShort()==37301&&in.readInt()==42&&in.available()==0,"Last observer did not stop capture");
        }
        int responsesBefore=mod.packets.size();mod.moderationPhysics("Alice");int physicsId;
        try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(alice.packets.get(alice.packets.size()-1)),true)){
            check(in.readUnsignedShort()==36906,"Physics client request identifier");physicsId=in.readInt();check(in.available()==0,"Physics request trailer");
        }
        physicsReply(normal,physicsId,true);check(mod.packets.size()==responsesBefore,"Physics response accepted from wrong target");
        physicsReply(alice,physicsId,true);
        String values=chatMessage(mod);check(values.contains("Alice physics values:")&&values.contains("density: 2.0")&&values.contains("mass: 70.0")&&values.contains("friction: 0.2")&&values.contains("restitution: 0.2")&&values.contains("jump power: 1.0")&&values.contains("size: 35 x 59"),"Physics values/scaling incorrect");
        responsesBefore=mod.packets.size();physicsReply(alice,physicsId,true);check(mod.packets.size()==responsesBefore,"Replayed physics response accepted");
        second.moderationPhysics("Alice");
        try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(alice.packets.get(alice.packets.size()-1)),true)){in.readUnsignedShort();physicsId=in.readInt();}
        physicsReply(alice,physicsId,false);check(chatMessage(second).contains("no tiene un cuerpo físico activo"),"Missing body fabricated physics values");
        mod.tz="UTC";List<Document> chat=Arrays.asList(new Document("room","es-1").append("msg","Hola áé").append("time",0L),new Document("room","*racing").append("msg","Otro mensaje").append("time",1000L));
        try(ByteBufInputStream in=new ByteBufInputStream(mod.packModerationChatLog("Alice",chat),true)){
            check(in.readUnsignedShort()==6410&&in.readUTF().equals("Alice")&&in.readByte()==2,"Chatlog header");
            check(in.readUTF().equals("es-1")&&in.readUTF().equals("Hola áé")&&in.readUTF().equals("1970/01/01 00:00:00"),"Chatlog room/message/time order");
            check(in.readUTF().equals("*racing")&&in.readUTF().equals("Otro mensaje")&&in.readUTF().equals("1970/01/01 00:00:01"),"Chatlog second row");
            check(in.readByte()==0&&in.available()==0,"Missing channel section count / unread chatlog trailer");
        }
        try(ByteBufInputStream in=new ByteBufInputStream(mod.packModerationChatLog("Alice",Collections.emptyList()),true)){
            in.readUnsignedShort();in.readUTF();check(in.readByte()==0&&in.readByte()==0&&in.available()==0,"Empty chatlog");
        }
        if(args.length>0 && args[0].equals("--connection-log")){
            com.mongodb.client.MongoClient mongo=com.mongodb.client.MongoClients.create("mongodb://127.0.0.1:27017");
            try{
                MFServer.colGiris=mongo.getDatabase("kayit").getCollection("giris",Login.class);
                mod.awaited=new java.util.concurrent.CountDownLatch(1);mod.processConnectionLog("Idekas");
                check(mod.awaited.await(10,java.util.concurrent.TimeUnit.SECONDS),"Connection log did not respond");
                try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(mod.packets.get(mod.packets.size()-1)),true)){
                    check(in.readUnsignedShort()==7214&&in.readInt()==0&&in.readUTF().contains("Idekas")&&in.available()==0,"Connection log read failed");
                }
                System.out.println("Connection log OK: read-only check against actual Mongo collection");
            }finally{mongo.close();}
        }
        System.out.println("VerifyModeration OK: report filters and layouts; sonar initialization, real handler, repeat events, permissions, multiple observers and stop; real physics request/reply, value scales, target correlation and missing body; complete chatlog rows and empty lists; no database writes");System.exit(0);
    }
    static void physicsReply(Client c,int id,boolean body)throws Exception{
        ByteBuf p=Unpooled.buffer();p.writeByte((c.incID+1)%100).writeByte(149).writeByte(23).writeInt(id);
        p.writeByte(35).writeByte(59).writeBoolean(body);
        if(body)p.writeInt(200).writeInt(70000).writeInt(20).writeInt(20).writeInt(100);
        try{handler.invoke(c,p);check(!p.isReadable(),"Unread physics response");}finally{p.release();}
    }
    static String chatMessage(Client c)throws Exception{
        try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(c.packets.get(c.packets.size()-1)),true)){
            check(in.readUnsignedShort()==7173&&in.readShort()==0,"Physics chat message identifier");String text=in.readUTF();check(in.readByte()==0&&in.available()==0,"Physics chat trailer");return text;
        }
    }
    static void sonarEvent(Client c,int event,int key,int elapsed)throws Exception{
        ByteBuf p=Unpooled.buffer();p.writeByte((c.incID+1)%100).writeByte(149).writeByte(8).writeByte(event).writeByte(key).writeInt(elapsed);
        try{handler.invoke(c,p);check(!p.isReadable(),"Unread sonar event");}finally{p.release();}
    }
    static String window(Client c)throws Exception{
        try(ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(c.packets.get(c.packets.size()-1)),true)){
            check(in.readUnsignedShort()==36881&&in.readUnsignedShort()==200&&in.readUTF().equals("Alice"),"Native sonar window header");String text=in.readUTF();check(in.available()==0,"Sonar window trailer");return text;
        }
    }
}
