import mfserver.main.*;
import mfserver.net.*;
import mfserver.data_out.PublicChat;
import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import veritabani.Kullanici;
public class VerifyChat948{
 public static void main(String[] args)throws Exception{
  MFServer server=new MFServer();MFServer.channel=new EmbeddedChannel();
  ClientHandler h=new ClientHandler(server,"127.0.0.1");h.ip="127.0.0.1";
  PlayerConnection p=new PlayerConnection(h,new EmbeddedChannel());p.Lang="ES";p.LangByte=4;
  p.kullanici=new Kullanici();p.kullanici.isim="ChatTest";p.kullanici.tag="0000";p.kullanici.code=123;
  for(String text:new String[]{"hola","¡Hola, qué tal!","<font color='#ff0000'>hola</font>"})for(boolean original:new boolean[]{false,true}){
   ByteBuf b=new PublicChat(p,text,original).data();ByteBufInputStream in=new ByteBufInputStream(b);
   if(in.readUnsignedShort()!=6*256+6||!in.readUTF().startsWith("ChatTest")||!in.readUTF().equals(text)||!in.readBoolean()||in.available()!=0)throw new Exception("Chat schema mismatch");b.release();
  }
  System.out.println("CHAT948_OK messages=6 unicode=true formatting=true unread=0");System.exit(0);
 }
}
