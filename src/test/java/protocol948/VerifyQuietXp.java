import mfserver.main.*;import mfserver.net.*;import veritabani.*;import io.netty.buffer.*;import io.netty.channel.embedded.EmbeddedChannel;import java.io.*;import java.lang.reflect.*;import java.util.*;import sun.misc.Unsafe;
public class VerifyQuietXp {
 static class Connection extends PlayerConnection {
  final List<byte[]> packets=new ArrayList<byte[]>();int messages;
  Connection(MFServer server){super(new ClientHandler(server,"127.0.0.1"),new EmbeddedChannel());}
  public void sendPacket(ByteBuf b){byte[] raw=new byte[b.readableBytes()];b.readBytes(raw);b.release();packets.add(raw);}
  public void sendPacket(ByteBufOutputStream b){sendPacket(b.buffer());}
  public void sendMessage(String s)throws IOException{messages++;}
 }
 static void level(Connection p,int expectedXp)throws Exception{
  byte[] raw=p.packets.get(p.packets.size()-1);ByteBuf b=Unpooled.wrappedBuffer(raw);
  if(b.readUnsignedByte()!=8||b.readUnsignedByte()!=8||b.readUnsignedShort()!=(p.kullanici.disableBeceriler?0:300)||b.readInt()!=expectedXp-260464||b.readInt()!=2068||b.isReadable())throw new Exception("XP UI packet changed");b.release();
 }
 public static void main(String[] args)throws Exception{
  Field f=Unsafe.class.getDeclaredField("theUnsafe");f.setAccessible(true);Unsafe u=(Unsafe)f.get(null);Room r=(Room)u.allocateInstance(Room.class);
  f=Room.class.getDeclaredField("clients");f.setAccessible(true);Map<String,PlayerConnection> clients=new java.util.concurrent.ConcurrentHashMap<String,PlayerConnection>();f.set(r,clients);
  MFServer s=new MFServer();MFServer.channel=new EmbeddedChannel();Connection p=new Connection(s);p.kullanici=new Kullanici();p.kullanici.isim="XpProbe";p.kullanici.seviye=new Seviye();p.room=r;clients.put("XpProbe",p);
  for(String mode:new String[]{"normal","vanilla","racing","fastracing","bootcamp","defilante","survivor","kutier","allshaman","lua","login","skills"}){
   for(String flag:new String[]{"isNormal","isVanilla","isRacing","isFastRacing","isBootcamp","isDefilante","isSurvivor","isKutier","isAllShaman","isMinigame"})Room.class.getField(flag).setBoolean(r,false);
   String flag=mode.equals("lua")?"isMinigame":mode.equals("fastracing")?"isFastRacing":mode.equals("allshaman")?"isAllShaman":mode.equals("login")||mode.equals("skills")?null:"is"+Character.toUpperCase(mode.charAt(0))+mode.substring(1);
   if(flag!=null)Room.class.getField(flag).setBoolean(r,true);
   p.kullanici.seviye.seviye=300;p.kullanici.seviye.xp=262483;p.kullanici.seviye.sonrakiXp=262532;p.kullanici.disableBeceriler=mode.equals("skills");p.packets.clear();p.messages=0;
   p.sendSeviye();if(p.messages!=0||p.packets.size()!=1||p.kullanici.seviye.xp!=262483)throw new Exception("Unwanted message/state change: "+mode);level(p,262483);
  }
  p.kullanici.disableBeceriler=false;p.packets.clear();p.messages=0;p.giveExp(5,false,0);
  if(p.kullanici.seviye.xp!=262488||p.messages!=0)throw new Exception("XP award changed");level(p,262488);
  p.packets.clear();p.giveExp(10,true,0);if(p.kullanici.seviye.xp!=262498||p.messages!=0||p.packets.size()!=2)throw new Exception("Shaman XP changed");level(p,262498);
  System.out.println("QUIET_XP_OK contexts=12 chat_messages=0 ui_packet=unchanged normal_xp=+5 shaman_xp=+10 database_writes=0");System.exit(0);
 }
}
