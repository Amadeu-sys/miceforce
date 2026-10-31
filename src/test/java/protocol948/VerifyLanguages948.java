import mfserver.main.*;
import mfserver.net.*;
import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import java.util.*;
public class VerifyLanguages948 {
 static class Client extends PlayerConnection {
  ByteBuf reply;
  Client(ClientHandler handler){super(handler,new EmbeddedChannel());}
  public void sendPacket(ByteBuf packet){reply=packet;}
  public void sendPacket(ByteBufOutputStream packet){reply=packet.buffer();}
 }
 static void check(boolean ok)throws Exception{if(!ok)throw new Exception("Language schema mismatch");}
 public static void main(String[] args)throws Exception{
  MFServer server=new MFServer();MFServer.tersLangs=new HashMap<String,Integer>();server.langs.put(0,"EN");MFServer.tersLangs.put("EN",0);
  ClientHandler h=new ClientHandler(server,"127.0.0.1");h.ip="127.0.0.1";
  Client p=new Client(h);p.Lang="ES";
  p.state=PlayerConnection.ConnectionState.VERIFIED;
  java.lang.reflect.Method dispatch=PlayerConnection.class.getDeclaredMethod("handlePacket",ByteBuf.class);dispatch.setAccessible(true);
  ByteBuf request=Unpooled.buffer();request.writeByte(1).writeByte(176).writeByte(2);dispatch.invoke(p,request);request.release();
  check(p.kullanici==null&&p.reply!=null);ByteBufInputStream earlyResponse=new ByteBufInputStream(p.reply);
  check(earlyResponse.readUnsignedShort()==176*256+6&&earlyResponse.readUnsignedShort()==89&&earlyResponse.readUTF().equals("es"));p.reply.release();p.reply=null;
  request=Unpooled.buffer();ByteBufOutputStream select=new ByteBufOutputStream(request);select.writeByte(2);select.writeByte(176);select.writeByte(1);select.writeUTF("fr");dispatch.invoke(p,request);request.release();
  check(p.kullanici==null&&p.reply!=null&&p.Lang.equals("FR"));earlyResponse=new ByteBufInputStream(p.reply);
  check(earlyResponse.readUnsignedShort()==176*256+5&&earlyResponse.readUTF().equals("fr")&&earlyResponse.readUTF().equals("fr"));
  check(!earlyResponse.readBoolean()&&earlyResponse.readBoolean()&&earlyResponse.readUTF().equals("Verdana")&&earlyResponse.available()==0);p.reply.release();p.reply=null;
  request=Unpooled.buffer();request.writeByte(3).writeByte(176).writeByte(2);dispatch.invoke(p,request);request.release();
  check(p.reply!=null);earlyResponse=new ByteBufInputStream(p.reply);earlyResponse.skipBytes(2);check(earlyResponse.readUnsignedShort()==89&&earlyResponse.readUTF().equals("fr"));p.reply.release();p.reply=null;
  p.Lang="ES";
  ByteBuf list=mfserver.util.Dil.languageList(p);ByteBufInputStream in=new ByteBufInputStream(list);
  check(in.readUnsignedShort()==176*256+6);int count=in.readUnsignedShort();check(count==89);
  Set<String> codes=new LinkedHashSet<String>();
  for(int i=0;i<count;i++){String code=in.readUTF();check(i!=0||code.equals("es"));check(codes.add(code));check(!in.readUTF().isEmpty());check(!in.readUTF().isEmpty());}
  check(in.available()==0);list.release();
  for(String code:codes){
   ByteBuf response=mfserver.util.Dil.selectLanguage(p,code);in=new ByteBufInputStream(response);
   check(in.readUnsignedShort()==176*256+5);check(in.readUTF().equals(code));String flag=in.readUTF();check(!flag.isEmpty());
   check(!in.readBoolean()&&in.readBoolean()&&in.readUTF().equals("Verdana")&&in.available()==0);response.release();
   check(mfserver.util.Dil.selectedLanguage(p).equals(code));check(server.langs.get(p.LangByte).equals(p.Lang));
   list=mfserver.util.Dil.languageList(p);in=new ByteBufInputStream(list);in.skipBytes(2);check(in.readUnsignedShort()==89);check(in.readUTF().equals(code));list.release();
  }
  check(mfserver.util.Dil.findLanguage("en")[0].equals("gb"));check(mfserver.util.Dil.findLanguage("cn")[0].equals("zh-cn"));
  System.out.println("LANGUAGES948_OK count=89 unique=true selection_roundtrips=89 aliases=en,cn unread=0");System.exit(0);
 }
}
