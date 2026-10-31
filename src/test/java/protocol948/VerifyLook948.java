import mfserver.main.*;
import mfserver.net.*;
import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import veritabani.Kullanici;
public class VerifyLook948 {
 static class Client extends PlayerConnection {
  ByteBuf look;
  Client(ClientHandler h){super(h,new EmbeddedChannel());}
  public void sendPacket(ByteBuf packet){look=packet;}
  public void sendPacket(ByteBufOutputStream out){out.buffer().release();}
 }
 public static void main(String[] args)throws Exception{
  MFServer server=new MFServer();ClientHandler h=new ClientHandler(server,"127.0.0.1");
  server.LoadShopData();Client p=new Client(h);p.kullanici=new Kullanici();p.kullanici.kurkRenk="ffffff";
  for(int fur:new int[]{1,80,256,1000}){
   p.kullanici.tip=fur+";100_ff0000+ffffff,1,0,0,0,0,0";
   java.lang.reflect.Method send=PlayerConnection.class.getDeclaredMethod("sendLookChange");send.setAccessible(true);send.invoke(p);ByteBuf packet=p.look;ByteBufInputStream in=new ByteBufInputStream(packet);
   if(in.readUnsignedShort()!=20*256+17||in.readUnsignedShort()!=fur)throw new Exception("Fur truncated");
   for(int i=0;i<12;i++){if(in.readInt()!=(i==0?100:i==1?1:0))throw new Exception("Look slot");int count=in.readUnsignedByte();if(count!=(i==0?2:0))throw new Exception("Colors count");for(int j=0;j<count;j++)if(in.readInt()!=(j==0?0xff0000:0xffffff))throw new Exception("Color");}
   if(in.readInt()!=(fur==1?0xffffff:0x78583a)||in.available()!=0||p.kullanici.tip.split(";")[1].split(",").length!=12)throw new Exception("Look trailer");packet.release();
  }
  System.out.println("LOOK948_OK skins=1,80,256,1000 slots=12 custom_colors=true unread=0");System.exit(0);
 }
}
