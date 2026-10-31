import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import mfserver.main.MFServer;
import org.luaj.vm2.lib.L_Room;

public class VerifyImages {
 static void check(boolean ok){if(!ok)throw new AssertionError("Image packet differs from SWF reader");}
 public static void main(String[] args)throws Exception{
  MFServer.channel=new EmbeddedChannel();
  ByteBuf b=L_Room.packImage("test.png",42,9,-998,70000,-70000,2,.5f,45,.75f,.5f,1,true);
  ByteBufInputStream in=new ByteBufInputStream(b);
  check(in.readUnsignedShort()==29*256+19&&in.readInt()==42&&in.readUTF().equals("test.png"));
  check(in.readByte()==9&&in.readInt()==-998&&in.readInt()==70000&&in.readInt()==-70000);
  for(float expected:new float[]{2,.5f,45,.75f,.5f,1})check(in.readFloat()==expected);
  check(in.readBoolean()&&in.available()==0);b.release();
  b=L_Room.packImage("test.png",1,7,-1,10,20);in=new ByteBufInputStream(b);
  in.readUnsignedShort();in.readInt();in.readUTF();in.readByte();in.readInt();in.readInt();in.readInt();
  for(float expected:new float[]{1,1,0,1,0,0})check(in.readFloat()==expected);
  check(!in.readBoolean()&&in.available()==0);b.release();
  b=L_Room.packRemoveImage(42);in=new ByteBufInputStream(b);
  check(in.readUnsignedShort()==29*256+18&&in.readInt()==42&&!in.readBoolean()&&in.available()==0);b.release();
  System.out.println("IMAGES_OK coordinates=int32 transforms=6floats fade=boolean remove=true");
 }
}
