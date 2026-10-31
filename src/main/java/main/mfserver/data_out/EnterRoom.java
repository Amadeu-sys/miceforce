package mfserver.data_out;
import mfserver.net.*;
import mfserver.main.Room;
import java.io.IOException;
public class EnterRoom extends base {
 public EnterRoom(PlayerConnection client,Room room)throws IOException{this(client,room.name);}
 public EnterRoom(PlayerConnection client,String name)throws IOException{
  super((byte)5,(byte)21,client);
  this.buf.writeBoolean(client.room!=null&&!client.room.password.isEmpty());
  this.buf.writeUTF(mfserver.main.Room.displayName(name));
  this.buf.writeUTF(mfserver.main.Room.flagForCommunity(mfserver.main.Room.communityForName(name,client.Lang)));
 }
}
