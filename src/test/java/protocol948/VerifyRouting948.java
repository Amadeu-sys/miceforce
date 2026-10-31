import mfserver.main.*;
import mfserver.net.*;
import mfserver.data_out.EnterRoom;
import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import veritabani.Kullanici;
public class VerifyRouting948 {
 static class Client extends PlayerConnection {
  ByteBuf reply;
  Client(ClientHandler h){super(h,new EmbeddedChannel());}
  public void sendPacket(ByteBuf packet){reply=packet;}
  public void sendPacket(ByteBufOutputStream out){reply=out.buffer();}
 }
 static class Server extends MFServer {
  String target;
  public void addClient2Room(PlayerConnection p,String name){target=name;}
 }
 static void check(boolean ok,String message)throws Exception{if(!ok)throw new Exception(message);}
 public static void main(String[] args)throws Exception {
  Server server=new Server();MFServer.channel=new EmbeddedChannel();MFServer.tersLangs=new java.util.HashMap<String,Integer>();MFServer.tersLangs.put("FR",1);MFServer.tersLangs.put("XX",2);server.langs.put(2,"XX");
  ClientHandler h=new ClientHandler(server,"127.0.0.1");h.ip="127.0.0.1";
  Client p=new Client(h);p.state=PlayerConnection.ConnectionState.LOGINED;
  p.Lang="ES";p.kullanici=new Kullanici();p.kullanici.isim="RoutingTest";p.kullanici.yetki=0;
  String[][] cases={{"es","racing2","ES-racing2"},{"fr","racing2","FR-racing2"},{"int","1","ES-1"},{"es","*racing2","*racing2"},{"fr","@racing2","@racing2"},{"es","BR-1","BR-1"}};
  for(String[] row:cases){
   check(Room.resolveName(row[0],row[1],p.Lang).equals(row[2]),"Resolve "+row[1]);
   ByteBuf b=Unpooled.buffer();ByteBufOutputStream w=new ByteBufOutputStream(b);
   w.writeByte(8);w.writeByte(5);w.writeByte(38);w.writeUTF(row[0]);w.writeUTF(row[1]);
   p.last_Room=0;server.target=null;
   java.lang.reflect.Method handle=PlayerConnection.class.getDeclaredMethod("handlePacket",ByteBuf.class);handle.setAccessible(true);p.incID=7;handle.invoke(p,b);
   check(row[2].equals(server.target),"Destination "+row[2]+" got "+server.target);b.release();
  }
  Room at=new Room(server,"@racing2"),star=new Room(server,"*racing2"),local=new Room(server,"FR-racing2");
  for(byte[] options:new byte[][]{new byte[0],new byte[]{0,0,0},new byte[]{1,0,0,0,0,0,0,0,100,0,0,0,0,0,50,0}}){
   ByteBuf request=Unpooled.buffer();ByteBufOutputStream writer=new ByteBufOutputStream(request);
   writer.writeByte(9);writer.writeByte(5);writer.writeByte(38);writer.writeUTF("es");writer.writeUTF("*fastracing");writer.write(options);
   java.lang.reflect.Method handler=PlayerConnection.class.getDeclaredMethod("handlePacket",ByteBuf.class);handler.setAccessible(true);
   p.incID=8;p.last_Room=0;server.target=null;handler.invoke(p,request);
   check("*fastracing".equals(server.target)&&request.readableBytes()==0,"Extended room selection disconnected or corrupted destination");request.release();
  }
  check(at.name.equals("@racing2")&&at.outname.equals("racing2")&&at.lang.equals("XX")&&!at.isTribeHouse&&at.isRacing,"At room classification");
  check(star.name.equals("*racing2")&&star.isRacing&&!star.isTribeHouse,"Star classification");
  check(local.lang.equals("FR")&&local.isRacing,"Community classification");
  check(local.maxPlayers==200&&new mfserver.util.OdaMod().sinir==200,"Python default room capacity");
  local.maxPlayers=25;star.maxPlayers=73;
  server.rooms.put(at.name,at);server.rooms.put(star.name,star);server.rooms.put(local.name,local);server.langs.put(1,"FR");
  p.Lang="FR";p.LangByte=1;
  java.lang.reflect.Method handler=PlayerConnection.class.getDeclaredMethod("handlePacket",ByteBuf.class);handler.setAccessible(true);
  ByteBuf request=Unpooled.buffer();request.writeByte(9).writeByte(26).writeByte(35).writeByte(9);p.incID=8;handler.invoke(p,request);request.release();
  ByteBuf list=p.reply;ByteBufInputStream listIn=new ByteBufInputStream(list);
  check(listIn.readUnsignedShort()==26*256+35,"Room list header");int modes=listIn.readUnsignedByte();listIn.skipBytes(modes);check(listIn.readUnsignedByte()==9,"Room mode");
  boolean foundLocal=false,foundGlobal=false,foundDefault=false;
  while(listIn.available()>0){
   int type=listIn.readUnsignedByte();String comm=listIn.readUTF();check(listIn.readUTF().equals(Room.flagForCommunity(comm)),"Community flag fields");String name=listIn.readUTF();
   check(!name.startsWith("@"),"At room leaked into public list");
   if(name.equals("racing2")){check(comm.equals("fr"),"Local community");foundLocal=true;}
   if(name.equals("*racing2")){check(comm.equals("int"),"Global community");foundGlobal=true;}
   if(type==1){listIn.readUTF();listIn.readUTF();listIn.readUTF();}else{
    listIn.readShort();int limit=listIn.readUnsignedByte();
    if(name.equals("racing2"))check(limit==25,"Custom local capacity lost");
    else if(name.equals("*racing2"))check(limit==73,"Custom global capacity lost");
    else{check(limit==200,"Default room capacity must match Python");foundDefault=true;}
    listIn.readBoolean();check(!listIn.readBoolean(),"Room flags");
   }
  }
  check(foundLocal&&foundGlobal&&foundDefault,"Expected local, global and suggested rooms");list.release();
  Room tribe=new Room(server,Room.s_tribe+"Test");check(tribe.isTribeHouse,"Real tribe house");
  p.room=at;ByteBuf data=new EnterRoom(p,at.name).data();ByteBufInputStream in=new ByteBufInputStream(data);
  check(in.readUnsignedShort()==5*256+21&&!in.readBoolean()&&in.readUTF().equals("@racing2")&&in.readUTF().equals("int")&&in.available()==0,"At room notification");data.release();
  for(String target:new String[]{"ES-1","ES-racing2","EN-racing2","*racing2","@racing2","ES-1"}){
   ByteBuf packet=new EnterRoom(p,target).data();ByteBufInputStream reader=new ByteBufInputStream(packet);
   reader.skipBytes(3);check(reader.readUTF().equals(target),"Transition name");String flag=reader.readUTF();
   String expected=target.startsWith("ES-")?"es":target.startsWith("EN-")?"gb":"int";
   check(flag.equals(expected)&&reader.available()==0,"Transition flag "+target+" got "+flag);packet.release();
  }
  System.out.println("ROUTING948_OK communities=ES,FR,BR global_prefixes=*,@ tribe_prefix_preserved normal_account=true");System.exit(0);
 }
}
