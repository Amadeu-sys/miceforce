import mfserver.main.*;
import mfserver.net.*;
import mfserver.data_out.Shaman;
import veritabani.Kullanici;
import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import java.lang.reflect.Method;
import java.util.*;
public class VerifyShaman {
 static class Client extends PlayerConnection {
  final List<byte[]> packets=new ArrayList<>();
  Client(MFServer server){super(new ClientHandler(server,"127.0.0.1"),new EmbeddedChannel());kullanici=new Kullanici();kullanici.code=5;kullanici.isim="Observer";}
  public void sendPacket(ByteBuf packet){byte[] raw=new byte[packet.readableBytes()];packet.readBytes(raw);packet.release();packets.add(raw);}
 }
 static void check(boolean value,String message){if(!value)throw new AssertionError(message);}
 static PlayerConnection player(MFServer server,int id,boolean hidden,int score){
  PlayerConnection p=new PlayerConnection(new ClientHandler(server,"127.0.0.1"),new EmbeddedChannel());
  p.kullanici=new Kullanici();p.kullanici.code=id;p.kullanici.isim="Test"+id;p.hidden=hidden;p.score=score;return p;
 }
 public static void main(String[] args)throws Exception{
  MFServer server=new MFServer();MFServer.channel=new EmbeddedChannel();Room room=new Room(server,"es-test");
  PlayerConnection first=player(server,1,false,10),hidden=player(server,2,true,100);
  room.clients.put("first",first);room.clients.put("hidden",hidden);room.isDoubleMap=true;
  room.codes=room.getHighestScore();check(room.codes[0]==first&&room.codes[1]==null&&first.isShaman,"Single visible player must become shaman");
  PlayerConnection second=player(server,3,false,10);room.clients.put("second",second);first.score=10;
  room.codes=room.getHighestScore();check(room.codes[0]!=room.codes[1]&&room.codes[0]!=hidden&&room.codes[1]!=hidden,"Double shaman selection must be distinct and visible");
  for(boolean skills:new boolean[]{true,false}){
   room.ShamanSkills=skills;ByteBuf packet=new Shaman(room).data();
   check(packet.readUnsignedShort()==2059&&packet.readableBytes()==20,"Shaman info length");
   check(packet.readInt()==room.codes[0].kullanici.code&&packet.readInt()==room.codes[1].kullanici.code,"Shaman identities");
   packet.skipBytes(10);check(packet.readBoolean()==!skills&&packet.readBoolean()==!skills&&!packet.isReadable(),"Shaman skill flags");packet.release();
  }
  room.clients.clear();room.clients.put("hidden",hidden);room.codes=room.getHighestScore();check(room.codes[0]==null&&room.codes[1]==null,"Hidden player selected");
  Room previews=new Room(server,"es-preview");Client observer=new Client(server);previews.clients.put("Observer",observer);
  first.room=previews;first.isShaman=true;first.isDead=false;first.state=PlayerConnection.ConnectionState.LOGINED;
  Method handle=PlayerConnection.class.getDeclaredMethod("handlePacket",ByteBuf.class);handle.setAccessible(true);
  for(String offsets:new String[]{"","2;3,4;5,6"})for(boolean spawning:new boolean[]{true,false}){
   ByteBuf request=Unpooled.buffer();ByteBufOutputStream writer=new ByteBufOutputStream(request);
   writer.writeByte(0);writer.writeByte(100);writer.writeByte(2);
   for(int value:new int[]{10,450,-120,270})Packet.writeEncoded(writer,value);
   writer.writeUTF(offsets);writer.writeBoolean(spawning);handle.invoke(first,request);
   check(!request.isReadable()&&first.channel.isActive(),"Preview disconnect or unread data");request.release();
   byte[] raw=observer.packets.get(observer.packets.size()-1);ByteBufInputStream response=new ByteBufInputStream(Unpooled.wrappedBuffer(raw),true);
   check(response.readUnsignedShort()==25602&&response.readInt()==1,"Preview identity");
   for(int expected:new int[]{10,450,-120,270})check(response.readShort()==expected,"Preview coordinates");
   check(response.readUTF().equals(offsets)&&response.readBoolean()==spawning&&response.available()==0,"Preview children/state");response.close();
  }
  System.out.println("VerifyShaman OK");System.exit(0);
 }
}
