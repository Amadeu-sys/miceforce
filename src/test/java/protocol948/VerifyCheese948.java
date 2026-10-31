import mfserver.main.*;
import mfserver.net.*;
import mfserver.data_out.GetCheese;
import veritabani.Kullanici;
import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import java.lang.reflect.Method;

public class VerifyCheese948 {
 static class TestRoom extends Room {
  ByteBuf last;
  TestRoom(MFServer server)throws Exception{super(server,"ES-1");}
  public void sendAll(ByteBuf packet){if(last!=null)last.release();last=packet;}
 }
 static void check(boolean ok,String message){if(!ok)throw new AssertionError(message);}
 static void checkPacket(ByteBuf packet,int code)throws Exception{
  ByteBufInputStream in=new ByteBufInputStream(packet);
  check(in.readUnsignedShort()==144*256+6&&in.readInt()==code&&in.readBoolean()&&in.available()==0,"Cheese ownership packet");
 }
 public static void main(String[] args)throws Exception{
  MFServer server=new MFServer();MFServer.channel=new EmbeddedChannel();
  EmbeddedChannel channel=new EmbeddedChannel();PlayerConnection p=new PlayerConnection(new ClientHandler(server,"127.0.0.1"),channel);
  p.kullanici=new Kullanici();p.kullanici.code=123;p.kullanici.isim="ProtocolTest";
  p.state=PlayerConnection.ConnectionState.LOGINED;
  TestRoom room=new TestRoom(server);p.room=room;room.Round=42;
  ByteBuf packet=new GetCheese(456).data();checkPacket(packet,456);packet.release();
  Method handle=PlayerConnection.class.getDeclaredMethod("handlePacket",ByteBuf.class);handle.setAccessible(true);
  ByteBuf request=Unpooled.buffer();request.writeByte(1).writeByte(5).writeByte(19).writeInt(42).writeShort(100).writeShort(100).writeShort(100).writeShort(0);
  handle.invoke(p,request);
  check(request.readableBytes()==0&&p.hasCheese&&channel.isOpen(),"Pickup must consume the complete request without disconnecting");
  checkPacket(room.last,123);room.last.release();room.last=null;request.release();
  p.hasCheese=false;
  request=Unpooled.buffer();request.writeByte(2).writeByte(5).writeByte(19).writeInt(41).writeShort(100).writeShort(100).writeShort(100).writeShort(0);
  handle.invoke(p,request);check(!p.hasCheese&&room.last==null&&channel.isOpen(),"Stale round accepted");request.release();
  System.out.println("CHEESE948_OK pickup=true connected=true round_checked=true request_unread=0 response_unread=0");System.exit(0);
 }
}
