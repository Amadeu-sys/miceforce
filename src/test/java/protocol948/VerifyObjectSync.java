import mfserver.main.*;import mfserver.net.*;import veritabani.*;import io.netty.buffer.*;import io.netty.channel.embedded.EmbeddedChannel;import java.util.*;import java.lang.reflect.*;
public class VerifyObjectSync {
 static class Client extends PlayerConnection{List<byte[]> packets=new ArrayList<>();Client(MFServer s,int id){super(new ClientHandler(s,"127.0.0.1"),new EmbeddedChannel());kullanici=new Kullanici();kullanici.code=id;kullanici.isim="Test"+id;state=ConnectionState.LOGINED;}public void sendPacket(ByteBuf p){byte[] raw=new byte[p.readableBytes()];p.readBytes(raw);p.release();packets.add(raw);}}
 static void check(boolean v,String m){if(!v)throw new AssertionError(m);}
 public static void main(String[]args)throws Exception{
  MFServer s=new MFServer();MFServer.channel=new EmbeddedChannel();Room r=new Room(s,"es-test");r.Round=1;Client sender=new Client(s,1),peer=new Client(s,2);sender.room=r;sender.isSyncer=true;r.clients.put("sender",sender);r.clients.put("peer",peer);
  Method handle=PlayerConnection.class.getDeclaredMethod("handlePacket",ByteBuf.class);handle.setAccessible(true);
  ByteBuf packet=Unpooled.buffer();packet.writeByte(1).writeByte(4).writeByte(3).writeInt(1);
  for(int i=0;i<13;i++)packet.writeInt(70000+i).writeShort(6).writeInt(100000+i).writeInt(-100000-i).writeShort(10).writeShort(-20).writeShort(90).writeShort(-5).writeBoolean(true).writeBoolean(false);
  check(packet.readableBytes()==319,"Crash-sized fixture");handle.invoke(sender,packet);check(!packet.isReadable()&&sender.channel.isActive(),"Object sync disconnect/unread bytes");packet.release();
  ByteBufInputStream out=new ByteBufInputStream(Unpooled.wrappedBuffer(peer.packets.get(0)),true);check(out.readUnsignedShort()==1027,"Sync output identity");
  for(int i=0;i<13;i++){check(out.readInt()==70000+i&&out.readShort()==6,"Object ID/type");check(out.readInt()==100000+i&&out.readInt()==-100000-i,"32-bit object coordinates");check(out.readShort()==10&&out.readShort()==-20&&out.readShort()==90&&out.readShort()==-5&&out.readBoolean()&&!out.readBoolean()&&out.readBoolean(),"Attributes/trailer");}check(out.available()==0,"Object output alignment");out.close();
  packet=Unpooled.buffer();packet.writeByte(2).writeByte(4).writeByte(3).writeInt(1).writeInt(70000).writeShort(-1);handle.invoke(sender,packet);check(!packet.isReadable(),"Deletion alignment");packet.release();
  byte[] deletion=peer.packets.get(1);check(deletion.length==8,"Deletion should have no attributes/trailer");
  packet=Unpooled.buffer();packet.writeByte(3).writeByte(4).writeByte(3).writeInt(1).writeInt(70000).writeShort(6).writeByte(0);
  try{handle.invoke(sender,packet);throw new AssertionError("Truncated object accepted");}catch(InvocationTargetException expected){check(expected.getCause() instanceof java.io.IOException,"Wrong malformed-data error");}packet.release();
  check(peer.packets.size()==2,"Partial malformed packet relayed");System.out.println("OBJECT_SYNC_OK 13 objects/319 bytes, int IDs/coordinates, removal, malformed validation");System.exit(0);
 }
}
