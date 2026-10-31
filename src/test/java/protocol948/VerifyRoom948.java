import mfserver.main.*;
import mfserver.net.*;
import mfserver.data_out.*;
import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
public class VerifyRoom948 {
 public static void main(String[] args)throws Exception {
  MFServer server=new MFServer();MFServer.channel=new EmbeddedChannel();
  ClientHandler h=new ClientHandler(server,"127.0.0.1");h.ip="127.0.0.1";
  PlayerConnection p=new PlayerConnection(h,new EmbeddedChannel());p.Lang="ES";
  ByteBuf roomPacket=new EnterRoom(p,"es-1").data();ByteBufInputStream in=new ByteBufInputStream(roomPacket);
  if(in.readUnsignedByte()!=5||in.readUnsignedByte()!=21||in.readBoolean()||!in.readUTF().equals("es-1")||!in.readUTF().equals("es")||in.available()!=0)throw new Exception("EnterRoom schema");roomPacket.release();
  Room room=new Room(server,"es-1");
  ByteBuf mapPacket=new MapData(room).data();in=new ByteBufInputStream(mapPacket);
  if(in.readUnsignedByte()!=5||in.readUnsignedByte()!=2)throw new Exception("Map header");
  in.readInt();in.readShort();in.readByte();
  int size=in.readInt();if(size!=0)throw new Exception("Expected vanilla map without XML");
  in.readUTF();in.readByte();in.readBoolean();
  if(in.readBoolean()||in.readBoolean()||in.readBoolean()||in.readInt()!=0||in.available()!=0)throw new Exception("Map trailer schema");mapPacket.release();
  System.out.println("ROOM948_OK enter_room_unread=0 map_unread=0");System.exit(0);
 }
}

