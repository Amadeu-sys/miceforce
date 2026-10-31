import mfserver.main.MFServer;
import mfserver.net.*;
import veritabani.Kullanici;
import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import java.util.*;
import java.util.concurrent.*;

public class VerifyHall {
 static class Server extends MFServer {
  List<Kullanici> accounts=new ArrayList<Kullanici>();
  public List<Kullanici> getHallPlayers(){return accounts;}
 }
 static class Client extends PlayerConnection {
  ByteBuf reply;CountDownLatch sent=new CountDownLatch(1);
  Client(Server server){super(new ClientHandler(server,"127.0.0.1"),new EmbeddedChannel());}
  public void sendPacket(ByteBuf packet){reply=packet;sent.countDown();}
 }
 static void check(boolean ok,String message){if(!ok)throw new AssertionError(message);}
 static Kullanici user(int code,String name,int value){
  Kullanici u=new Kullanici();u.code=code;u.isim=name;u.tag="0000";
  u.peynir=value;u.birinci=value;u.kurtarma=value;u.hardKurtarma=value;u.divineKurtarma=value;
  u.extraStats.racing_podium=value;u.bootcamp=value;u.extraStats.survivor_killed=value;u.extraStats.defilante=value;return u;
 }
 static int encoded(ByteBufInputStream in)throws Exception{return mfserver.net.Packet.readEncoded(in);}
 public static void main(String[] args)throws Exception{
  Server server=new Server();Client client=new Client(server);client.state=PlayerConnection.ConnectionState.LOGINED;
  client.kullanici=user(100,"HallTest",200);
  server.accounts.add(user(100,"HallTest",1));server.accounts.add(user(200,"HigherTest",400));
  ByteBuf request=Unpooled.buffer();request.writeByte(1).writeByte(149).writeByte(21);
  java.lang.reflect.Method handle=PlayerConnection.class.getDeclaredMethod("handlePacket",ByteBuf.class);handle.setAccessible(true);handle.invoke(client,request);request.release();
  check(client.sent.await(5,TimeUnit.SECONDS),"Hall request unanswered");ByteBufInputStream in=new ByteBufInputStream(client.reply);
  check(in.readUnsignedShort()==144*256+36,"SWF Hall response identifier");check(encoded(in)==1&&encoded(in)==0,"Hall season must not be the calendar month");
  for(int category=0;category<7;category++){
   check(encoded(in)==2,"Category count");
   check(encoded(in)==200&&in.readUTF().startsWith("HigherTest"),"Top row");check(encoded(in)==(category==2?1200:400)&&encoded(in)==1,"SWF expects score before rank");
   check(encoded(in)==100&&in.readUTF().startsWith("HallTest"),"Own row");check(encoded(in)==(category==2?600:200)&&encoded(in)==2,"Own score/rank order");
  }
  for(int category=0;category<7;category++)check(encoded(in)==(category==2?600:200)&&encoded(in)==2,"Personal score/rank trailer");
  check(in.available()==0,"Unread Hall bytes");client.reply.release();
  client.kullanici=user(100,"HallTest",0);ByteBuf empty=client.hallPacket(Collections.<Kullanici>emptyList());in=new ByteBufInputStream(empty);in.skipBytes(2);encoded(in);encoded(in);
  for(int i=0;i<21;i++)check(encoded(in)==0,"Empty Hall schema");check(in.available()==0,"Empty Hall trailer");empty.release();
  client.kullanici=user(100,"HallTest",200);ByteBuf ties=client.hallPacket(Arrays.asList(user(200,"TieTest",200)));in=new ByteBufInputStream(ties);in.skipBytes(2);encoded(in);encoded(in);
  for(int category=0;category<7;category++){check(encoded(in)==2,"Tie count");for(int i=0;i<2;i++){encoded(in);in.readUTF();encoded(in);check(encoded(in)==1,"Equal scores need equal rank");}}ties.release();
  System.out.println("HALL_OK request=149,21 response=144,36 categories=7 current_stats=true own_rank=true ties=true empty=true unread=0 no_accounts_changed");System.exit(0);
 }
}
