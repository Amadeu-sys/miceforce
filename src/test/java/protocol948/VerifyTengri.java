import mfserver.main.*;
import mfserver.net.*;
import mfserver.util.*;
import veritabani.Kullanici;
import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import java.io.*;
import java.util.*;
import java.lang.reflect.*;

public class VerifyTengri {
 static class ClickRoom extends Room {
  int clickedX,clickedY;
  ClickRoom(MFServer server){super(server,"es-tengri");isTengri=true;}
  public void movePlayer(PlayerConnection player,int x,int y){clickedX=x;clickedY=y;}
 }
 static class Client extends PlayerConnection {
  final List<byte[]> packets=Collections.synchronizedList(new ArrayList<byte[]>());
  Client(MFServer s){super(new ClientHandler(s,"127.0.0.1"),new EmbeddedChannel());kullanici=new Kullanici();kullanici.code=7;kullanici.isim="ReplayTest";kullanici.yetki=10;}
  public void sendPacket(ByteBuf b){byte[] data=new byte[b.readableBytes()];b.readBytes(data);packets.add(data);b.release();}
 }
 static void check(boolean ok,String message){if(!ok)throw new AssertionError(message);}
 static byte[] recording(boolean ping)throws Exception{
  ByteArrayOutputStream bytes=new ByteArrayOutputStream();DataOutputStream out=new DataOutputStream(bytes);
  out.writeLong(1000000);out.writeLong(1000060);out.writeLong(1000140);out.writeBoolean(true);
  for(int i=0;i<3;i++){
   out.writeShort(100+i);out.writeShort(-30);out.writeShort(12);out.writeShort(-7);
   out.writeBoolean(true);out.writeBoolean(false);out.writeBoolean(i==1);out.writeLong(1000000+i*50);
   if(ping)out.writeLong(20);
  }return bytes.toByteArray();
 }
 static void player(ByteBufInputStream in,int expected)throws Exception{
  String name=in.readUTF();if(expected==Room.TENGRI_CODE)check(name.startsWith("*"),"Bot prefix missing");
  check(in.readInt()==expected,"Ghost collides with real player");in.readBoolean();in.readByte();in.readShort();in.readBoolean();
  in.readShort();in.readByte();in.readByte();in.readUTF();in.readUTF();in.readBoolean();
  for(int i=0;i<4;i++)in.readInt();check(in.readUnsignedByte()==0,"Player trailer");
 }
 public static void main(String[] args)throws Exception{
  for(boolean ping:new boolean[]{false,true}){
   DelikVerisi d=new DelikVerisi(1,1L,"Test");d.parse(recording(ping));
   check(d.arrs.size()==3&&d.ayna&&d.pey==60&&d.delik==140,"Recording schema");
   DataInputStream in=new DataInputStream(new ByteArrayInputStream(d.arrs.get(0)));
   check(in.readBoolean()&&!in.readBoolean()&&in.readShort()==0&&in.readShort()==333&&in.readShort()==0&&in.readShort()==-100,"Coordinate conversion");
   d.parse(recording(ping));check(d.arrs.size()==3,"Repeated parsing accumulates frames");
   byte[] truncated=Arrays.copyOf(recording(ping),recording(ping).length-1);
   try{d.parse(truncated);throw new AssertionError("Truncated recording accepted");}catch(IOException expected){}
  }
  MFServer server=new MFServer();MFServer.channel=new EmbeddedChannel();Room room=new Room(server,"es-tengri");
  Sistem saved=new Sistem();check(saved.snapshot(1,2)==null,"Empty recording saved");
  byte[] fixture=recording(true);System.arraycopy(fixture,0,saved.arrayList.get(0),0,25);
  saved.arrayList.add(Arrays.copyOfRange(fixture,25,52));
  byte[] snapshot=saved.snapshot(1000060,1000140);saved.arrayList.get(1)[0]=99;
  check(snapshot!=null&&snapshot[25]!=99,"Recording snapshot is mutable");
  room.isTengri=true;Client client=new Client(server);client.room=room;room.clients.put("ReplayTest",client);
  check(Room.TENGRI_CODE>0,"SWF remaps negative mouse IDs");
  ByteBuf list=room.getPlayerBuf();ByteBufInputStream players=new ByteBufInputStream(list);
  check(players.readUnsignedShort()==144*256+1&&players.readUnsignedShort()==2,"Player list size");
  player(players,7);player(players,Room.TENGRI_CODE);check(players.available()==0,"Player list alignment");list.release();
  DelikVerisi d=new DelikVerisi(1,1L,"Test");d.parse(recording(true));
  Method play=Room.class.getDeclaredMethod("playTengri",DelikVerisi.class);play.setAccessible(true);play.invoke(room,d);
  Thread.sleep(260);int frames=0,cheese=0,finish=0;
  synchronized(client.packets){for(byte[] raw:client.packets){
   DataInputStream in=new DataInputStream(new ByteArrayInputStream(raw));int packet=in.readUnsignedShort();
   if(packet==144*256+48){ByteBuf rawBuffer=Unpooled.wrappedBuffer(raw);ByteBufInputStream motion=new ByteBufInputStream(rawBuffer);motion.readUnsignedShort();check(mfserver.net.Packet.readEncoded(motion)==Room.TENGRI_CODE,"Movement identity");rawBuffer.release();frames++;}
   if(packet==144*256+6){check(in.readInt()==Room.TENGRI_CODE&&in.readBoolean(),"Cheese packet");cheese++;}
   if(packet==8*256+6){in.readByte();check(in.readInt()==Room.TENGRI_CODE,"Finish identity");finish++;}
  }}
  check(frames==3&&cheese==1&&finish==1,"Replay event counts");
  play.invoke(room,d);room.stopTengriReplay();int stopped=client.packets.size();Thread.sleep(80);
  check(client.packets.size()==stopped,"Stopped replay still emits packets");
  long request=room.requestTengriReplay();room.stopTengriReplay();check(!room.isTengriRequest(request),"Cancelled load still accepted");
  play.invoke(room,d);room.Round++;Thread.sleep(60);int roundEnd=client.packets.size();Thread.sleep(60);
  check(client.packets.size()==roundEnd,"Old round still emits replay packets");
  room.isRacing=true;room.countStats=true;Client peer=new Client(server);peer.kullanici.code=8;peer.room=room;room.clients.put("Peer",peer);
  client.state=PlayerConnection.ConnectionState.LOGINED;client.sistem=new Sistem();client.playerStartTime=System.currentTimeMillis();
  ByteBuf requestPacket=Unpooled.buffer();ByteBufOutputStream writer=new ByteBufOutputStream(requestPacket);
  writer.writeByte(7);writer.writeByte(149);writer.writeByte(26);mfserver.net.Packet.writeEncoded(writer,room.Round);
  int tailStart=requestPacket.writerIndex();writer.writeBoolean(true);writer.writeBoolean(false);
  for(int value:new int[]{1000,-500,20,-30,0,40})mfserver.net.Packet.writeEncoded(writer,value);
  writer.writeBoolean(true);mfserver.net.Packet.writeEncoded(writer,2);mfserver.net.Packet.writeEncoded(writer,0);
  byte[] tail=new byte[requestPacket.writerIndex()-tailStart];requestPacket.getBytes(tailStart,tail);
  Method handle=PlayerConnection.class.getDeclaredMethod("handlePacket",ByteBuf.class);handle.setAccessible(true);handle.invoke(client,requestPacket);requestPacket.release();
  check(client.sistem.arrayList.size()==2&&client.x==300&&client.y==-150,"Modern movement not recorded");
  byte[] modern=peer.packets.get(peer.packets.size()-1);ByteBufInputStream relayed=new ByteBufInputStream(Unpooled.wrappedBuffer(modern),true);
  check(relayed.readUnsignedShort()==144*256+48&&mfserver.net.Packet.readEncoded(relayed)==7,"Modern movement routing");
  byte[] preserved=new byte[relayed.available()];relayed.readFully(preserved);relayed.close();check(Arrays.equals(tail,preserved),"Movement tail altered");
  byte[] captured=client.sistem.snapshot(System.currentTimeMillis(),System.currentTimeMillis());check(captured!=null&&captured.length>25,"Modern recording is empty");
  Room teleportRoom=new Room(server,"es-tengri");teleportRoom.isTengri=true;client.room=teleportRoom;
  for(int[] point:new int[][]{{20,30},{200,340},{-15,70000}}){
   ByteBuf click=Unpooled.buffer();ByteBufOutputStream clickWriter=new ByteBufOutputStream(click);
   clickWriter.writeByte(0);clickWriter.writeByte(29);clickWriter.writeByte(3);
   Packet.writeEncoded(clickWriter,point[0]);Packet.writeEncoded(clickWriter,point[1]);
   handle.invoke(client,click);click.release();
   byte[] raw=client.packets.get(client.packets.size()-1);
   ByteBufInputStream teleport=new ByteBufInputStream(Unpooled.wrappedBuffer(raw),true);
   check(teleport.readUnsignedShort()==2051,"Teleport packet identity");
   check(Packet.readEncoded(teleport)==point[0]&&Packet.readEncoded(teleport)==point[1]&&!teleport.readBoolean(),"Teleport does not match clicked point");
   check(Packet.readEncoded(teleport)==0&&Packet.readEncoded(teleport)==0&&!teleport.readBoolean()&&teleport.available()==0,"Teleport velocity/alignment");teleport.close();
  }
  ClickRoom clickRoom=new ClickRoom(server);client.room=clickRoom;int counter=8;
  for(int[] point:new int[][]{{20,30},{200,340},{-15,70000}}){
   ByteBuf click=Unpooled.buffer();ByteBufOutputStream clickWriter=new ByteBufOutputStream(click);
   clickWriter.writeByte(counter++);clickWriter.writeByte(29);clickWriter.writeByte(3);
   mfserver.net.Packet.writeEncoded(clickWriter,point[0]);mfserver.net.Packet.writeEncoded(clickWriter,point[1]);
   handle.invoke(client,click);check(!click.isReadable()&&client.channel.isActive(),"Mouse click truncated/disconnected");click.release();
   check(clickRoom.clickedX==point[0]&&clickRoom.clickedY==point[1],"Incorrect Tengri click coordinates");
  }
  client.room=room;
  java.util.concurrent.CompletableFuture<Integer> saving=new java.util.concurrent.CompletableFuture<>();client.holeRecording=saving;client.lastHoleId=-1;
  final java.util.concurrent.atomic.AtomicInteger queries=new java.util.concurrent.atomic.AtomicInteger();
  com.mongodb.client.FindIterable<?> find=(com.mongodb.client.FindIterable<?>)Proxy.newProxyInstance(VerifyTengri.class.getClassLoader(),new Class[]{com.mongodb.client.FindIterable.class},(proxy,method,values)->method.getName().equals("first")?null:proxy);
  MFServer.colRekorlar=(com.mongodb.client.MongoCollection<veritabani.Rekorlar>)Proxy.newProxyInstance(VerifyTengri.class.getClassLoader(),new Class[]{com.mongodb.client.MongoCollection.class},(proxy,method,values)->{
   if(method.getName().equals("find")){queries.incrementAndGet();return find;}
   if(method.getName().equals("updateOne"))return com.mongodb.client.result.UpdateResult.acknowledged(1,1L,null);
   return null;
  });
  java.util.concurrent.CompletableFuture<veritabani.Rekor> result=new java.util.concurrent.CompletableFuture<>();
  MFServer.rekorKontrol(client,4608,13.722,result::complete);Thread.sleep(40);check(queries.get()==0,"Record saved before replay");
  client.lastHoleId=999;saving.complete(77);check(result.get(3,java.util.concurrent.TimeUnit.SECONDS).hid==77,"Record uses another attempt's replay");
  System.out.println("MODERN_MOVEMENT_OK input=149,26 output=144,48 recording=true record_waits_for_own_id=true");
  System.out.println("TENGRI_OK legacy_and_ping=true ghost_schema=true movement=true cheese=true finish=true stop=true no_database_changes");System.exit(0);
 }
}
