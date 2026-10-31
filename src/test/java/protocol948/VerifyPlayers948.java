import mfserver.main.*;
import mfserver.net.*;
import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import veritabani.Kullanici;
public class VerifyPlayers948 {
 public static void main(String[] args)throws Exception {
  MFServer server=new MFServer();MFServer.channel=new EmbeddedChannel();
  ClientHandler h=new ClientHandler(server,"127.0.0.1");h.ip="127.0.0.1";
  PlayerConnection p=new PlayerConnection(h,new EmbeddedChannel());
  p.room=new Room(server,"es-1");p.kullanici=new Kullanici();
  p.kullanici.isim="ProtocolTest";p.kullanici.code=123;
  p.kullanici.tip="1;0,0,0,0,0,0,0,0,0,0,0,0";
  p.kullanici.kurkRenk="78583a";p.kullanici.samanRenk="95d9d6";
  ByteBuf b=Unpooled.buffer();ByteBufOutputStream out=new ByteBufOutputStream(b);
  // Two consecutive entries detect misalignment of the list as well as truncation.
  p.writePlayerData(out);p.writePlayerData(out);
  ByteBufInputStream in=new ByteBufInputStream(b);
  for(int i=0;i<2;i++){
   if(!in.readUTF().startsWith("ProtocolTest")||in.readInt()!=123)throw new Exception("Identity");
   in.readBoolean();in.readByte();in.readShort();in.readByte();
   in.readShort();in.readByte();in.readByte();in.readUTF();in.readUTF();in.readBoolean();
   in.readInt();in.readInt();in.readInt();in.readInt();
   if(in.readUnsignedByte()!=0)throw new Exception("Player trailer");
  }
  if(in.available()!=0)throw new Exception("Unread bytes");b.release();
  System.out.println("PLAYERS948_OK two_entries unread=0");System.exit(0);
 }
}
