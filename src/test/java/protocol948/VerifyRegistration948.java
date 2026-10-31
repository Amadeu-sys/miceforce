import mfserver.net.*;
import io.netty.buffer.*;
import java.io.*;
import java.util.zip.InflaterInputStream;
public class VerifyRegistration948{
 static void check(boolean ok)throws Exception{if(!ok)throw new Exception("Registration schema mismatch");}
 public static void main(String[] args)throws Exception{
  java.awt.image.BufferedImage image=new java.awt.image.BufferedImage(2,2,java.awt.image.BufferedImage.TYPE_INT_RGB);
  int[] grays={0,64,128,255};for(int i=0;i<4;i++)image.setRGB(i%2,i/2,grays[i]);
  ByteBuf b=PlayerConnection.captchaPacket(image);ByteBufInputStream in=new ByteBufInputStream(b);check(in.readUnsignedShort()==26*256+20);int size=in.readInt();check(size==in.available());byte[] compressed=new byte[size];in.readFully(compressed);
  DataInputStream bitmap=new DataInputStream(new InflaterInputStream(new ByteArrayInputStream(compressed)));
  check(bitmap.readUnsignedByte()==0&&bitmap.readUnsignedShort()==2&&bitmap.readUnsignedShort()==2&&bitmap.readUnsignedShort()==4);
  for(int gray:new int[]{0,64,128,255})check(bitmap.readInt()==(0xff000000|(gray<<16)|(gray<<8)|gray));check(bitmap.read()==-1);b.release();
  mfserver.main.MFServer server=new mfserver.main.MFServer();
  io.netty.channel.embedded.EmbeddedChannel channel=new io.netty.channel.embedded.EmbeddedChannel();
  PlayerConnection player=new PlayerConnection(new ClientHandler(server,"127.0.0.1"),channel);player.state=PlayerConnection.ConnectionState.VERIFIED;
  b=Unpooled.buffer();ByteBufOutputStream out=new ByteBufOutputStream(b);out.writeByte(1);out.writeShort(26*256+7);
  String[] fields={"Regtest","test-password-hash","test@example.invalid","ABCD","referrer","http://127.0.0.1:8081/Transformice-948-local.swf"};for(String field:fields)out.writeUTF(field);
  java.lang.reflect.Field captcha=PlayerConnection.class.getDeclaredField("currentCaptcha");captcha.setAccessible(true);captcha.set(player,"OTHER");
  int[] keys={141,244,19,155,130,6,6,141,106,142,150,207,203,43,210,252,190,192,1,221};
  for(int i=3;i<b.writerIndex();i++)b.setByte(i,b.getUnsignedByte(i)^keys[(1+i-3)%20]);
  ByteBuf decoded=mfserver.net.Packet.decryptMsg(b);ByteBufInputStream decodedIn=new ByteBufInputStream(decoded);decodedIn.skipBytes(3);
  for(String field:fields)check(decodedIn.readUTF().equals(field));check(decodedIn.available()==0);decoded.release();
  java.lang.reflect.Method handler=PlayerConnection.class.getDeclaredMethod("handle",ByteBuf.class);handler.setAccessible(true);handler.invoke(player,b);
  check(channel.isOpen()&&player.incID==1&&captcha.get(player).equals("OTHER")&&b.refCnt()==1);b.release();
  long until=System.currentTimeMillis()+5000;ByteBuf rejection=null;
  while(rejection==null&&System.currentTimeMillis()<until){rejection=channel.readOutbound();if(rejection==null)Thread.sleep(25);}
  check(rejection!=null);ByteBufInputStream rejected=new ByteBufInputStream(rejection);
  check(rejected.readUnsignedShort()==26*256+12&&rejected.readUnsignedByte()==7&&channel.isOpen());rejection.release();
  System.out.println("REGISTRATION948_OK captcha_zlib=true bitmap_argb=true encrypted_six_fields=true prelogin_decryption=true invalid_captcha_rejected=true connected=true no_account_created");System.exit(0);
 }
}
