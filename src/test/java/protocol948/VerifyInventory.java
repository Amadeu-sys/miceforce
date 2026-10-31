import mfserver.main.*;
import mfserver.net.*;
import veritabani.Nesne;
import veritabani.Kullanici;
import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import java.lang.reflect.*;
import java.util.*;
public class VerifyInventory {
 static class Client extends PlayerConnection {
  List<byte[]> packets=new ArrayList<>();
  Client(MFServer server){super(new ClientHandler(server,"127.0.0.1"),new EmbeddedChannel());kullanici=new Kullanici();kullanici.code=1;kullanici.isim="InventoryTest";state=ConnectionState.LOGINED;kullanici.disableInventoryPopup=true;}
  public void sendPacket(ByteBuf p){byte[] raw=new byte[p.readableBytes()];p.readBytes(raw);p.release();packets.add(raw);}
  ByteBufInputStream last(){return new ByteBufInputStream(Unpooled.wrappedBuffer(packets.get(packets.size()-1)),true);}
 }
 static void check(boolean condition,String why){if(!condition)throw new AssertionError(why);}
 static void equip(Client c,Method handle,int id,boolean value)throws Exception{
  ByteBuf p=Unpooled.buffer();p.writeByte((c.incID+1)%100).writeByte(31).writeByte(4).writeShort(id).writeBoolean(value);handle.invoke(c,p);check(!p.isReadable()&&c.channel.isActive(),"Equip request alignment");p.release();
 }
 public static void main(String[] args)throws Exception{
  MFServer server=new MFServer();MFServer.channel=new EmbeddedChannel();Client c=new Client(server);
  c.kullanici.esyalar.put("4",new Nesne(4096,true));c.kullanici.esyalar.put("9",new Nesne(256,true));c.kullanici.esyalar.put("10",new Nesne(1,true));c.kullanici.esyalar.put("11",new Nesne(12,false));c.kullanici.esyalar.put("12",new Nesne(0,false));
  int[][] categoryFixtures={{800,10},{2253,10},{2111,20},{2100,20},{1,30},{2578,30},{29,40},{2252,40},{31,50},{2437,50},{7,100},{2346,100},{32760,100}};
  for(int[] fixture:categoryFixtures)check(MFServer.inventoryCategory(fixture[0])==fixture[1],"Wrong category for item "+fixture[0]);
  c.yollaNesneleri();ByteBufInputStream in=c.last();check(in.readUnsignedShort()==7937&&in.readUnsignedShort()==4,"List count/identity");
  int[] ids={4,9,10,11},amounts={4096,256,1,12};
  for(int i=0;i<ids.length;i++){
   int id=in.readShort();check(id==ids[i]&&in.readUnsignedShort()==amounts[i],"Stack count truncated/split");
   check(in.readUnsignedShort()==mfserver.util.sutun.Inventory.rule(id).sort&&in.readUnsignedByte()==mfserver.util.sutun.Inventory.rule(id).priority,"Sort/priority");
   check(in.readBoolean()==mfserver.util.sutun.Inventory.rule(id).fromEvent,"Event flag");
   check(in.readBoolean()==mfserver.util.sutun.Inventory.canUse(id)&&in.readBoolean()==mfserver.util.sutun.Inventory.canEquip(id)&&in.readBoolean()==mfserver.util.sutun.Inventory.canTrade(id),"Inventory permission flags");check(in.readByte()==new int[]{40,50,100,30}[i],"Incorrect native category in packet");in.readByte();in.readBoolean();boolean image=in.readBoolean();
   check(image==(id==4),"Custom image marker");if(image)check(in.readUTF().equals("4"),"Custom image");
   check(in.readByte()==(i<3?i+1:0),"Quick slot");
  }
  check(in.available()==0,"List alignment");in.close();
  c.addInventoryItem(9,10);in=c.last();check(in.readUnsignedShort()==7938&&in.readShort()==9&&in.readUnsignedShort()==266&&in.available()==0,"Quantity update");in.close();
  Method remove=PlayerConnection.class.getDeclaredMethod("checkRemoveItem",int.class,int.class);remove.setAccessible(true);
  check((Boolean)remove.invoke(c,9,1),"Removal rejected");in=c.last();in.readUnsignedShort();in.readShort();check(in.readUnsignedShort()==265&&in.available()==0,"Removal quantity truncated");in.close();
  Method handle=PlayerConnection.class.getDeclaredMethod("handlePacket",ByteBuf.class);handle.setAccessible(true);
  equip(c,handle,11,true);check(!c.kullanici.esyalar.get("11").kullan,"Fourth quick slot allowed");
  equip(c,handle,4,false);equip(c,handle,4,false);equip(c,handle,11,true);equip(c,handle,11,true);
  check(c.kullanici.esyalar.get("11").kullan,"Quick slot not freed");equip(c,handle,4,true);check(!c.kullanici.esyalar.get("4").kullan,"Repeated requests corrupt equipped count");
  for(int blocked:new int[]{7,2253,2254,2501,2111,32000}){
   check(!mfserver.util.sutun.Inventory.canUse(blocked)&&!mfserver.util.sutun.Inventory.canEquip(blocked),"Blocked item enabled: "+blocked);
   c.kullanici.esyalar.put(String.valueOf(blocked),new Nesne(10,false));
   int packetCount=c.packets.size();ByteBuf request=Unpooled.buffer();request.writeByte((c.incID+1)%100).writeByte(31).writeByte(3).writeShort(blocked);
   handle.invoke(c,request);request.release();check(c.kullanici.esyalar.get(String.valueOf(blocked)).sayi==10&&c.packets.size()==packetCount&&c.channel.isActive(),"Blocked item consumed/disconnected");
   equip(c,handle,blocked,true);check(!c.kullanici.esyalar.get(String.valueOf(blocked)).kullan,"Blocked item equipped");
  }
  Method trade=PlayerConnection.class.getDeclaredMethod("putItem",int.class,boolean.class);trade.setAccessible(true);
  for(int blocked:new int[]{801,2253,2499,776,2210,2481,32000}){
   check(!mfserver.util.sutun.Inventory.canTrade(blocked),"Non-tradable item enabled");
   trade.invoke(c,blocked,true); // Rejected before room/trade lookup.
  }
  check(mfserver.util.sutun.Inventory.canUse(800)&&mfserver.util.sutun.Inventory.canTrade(800)&&mfserver.util.sutun.Inventory.canUse(801),"Currency rules");
  Client painter=new Client(server),observer=new Client(server);observer.kullanici.code=2;
  Room paintRoom=new Room(server,"es-1");paintRoom.isofficial=true;paintRoom.Saves=new int[]{0,0,0};paintRoom.Map=new mfserver.util.map();
  paintRoom.clients.put("Painter",painter);paintRoom.clients.put("Observer",observer);painter.room=paintRoom;
  for(int brush:new int[]{2252,2256,2349,2379,2513,2514}){
   painter.kullanici.esyalar.put(String.valueOf(brush),new Nesne(2,false));
   ByteBuf use=Unpooled.buffer();use.writeByte((painter.incID+1)%100).writeByte(31).writeByte(3).writeShort(brush);handle.invoke(painter,use);use.release();
   ByteBufInputStream paint=painter.last();
   check(paint.readUnsignedShort()==25640&&paint.readUnsignedByte()==1&&paint.readUnsignedShort()==3000,"Brush activation missing in official room");
   check(paint.readInt()==Integer.parseInt(mfserver.util.sutun.Inventory.rule(brush).pencil,16)&&paint.available()==0,"Incorrect JSON brush color");paint.close();
   check(painter.kullanici.esyalar.get(String.valueOf(brush)).sayi==1,"Brush should consume one item");
  }
  ByteBuf stroke=Unpooled.buffer();stroke.writeByte((painter.incID+1)%100).writeByte(100).writeByte(40).writeByte(2);
  for(int coordinate:new int[]{1000,2000,3000,4000})stroke.writeInt(coordinate);handle.invoke(painter,stroke);stroke.release();
  ByteBufInputStream line=observer.last();check(line.readUnsignedShort()==25640&&line.readUnsignedByte()==2&&line.readInt()==1&&line.readInt()==0xf2c82e,"Brush stroke identity/color");
  for(int expected:new int[]{1000,2000,3000,4000})check(line.readInt()==expected,"Brush stroke coordinates");check(line.available()==0,"Brush stroke alignment");line.close();
  for(int mode=0;mode<4;mode++){
   Room restricted=new Room(server,"es-restricted");restricted.isBootcamp=mode==0;restricted.isRacing=mode==1;restricted.isMinigame=mode==2;restricted.physicalConsumables=mode==3;
   painter.room=restricted;painter.kullanici.esyalar.put("2252",new Nesne(3,false));int packetCount=painter.packets.size();
   ByteBuf use=Unpooled.buffer();use.writeByte((painter.incID+1)%100).writeByte(31).writeByte(3).writeShort(2252);handle.invoke(painter,use);use.release();
   check(painter.kullanici.esyalar.get("2252").sayi==3&&painter.packets.size()==packetCount,"Brush enabled/consumed in restricted mode "+mode);
  }
  String stored=MFServer.get_Gson().toJson(c.kullanici.esyalar);
  java.lang.reflect.Type inventoryType=new com.google.gson.reflect.TypeToken<LinkedHashMap<String,Nesne>>(){}.getType();
  LinkedHashMap<String,Nesne> restored=MFServer.get_Gson().fromJson(stored,inventoryType);
  check(restored.get("9").sayi==265&&restored.get("11").kullan,"Stored inventory loses quantities/equipment");
  System.out.println("VerifyInventory OK: list, quantities, removal, quick slots, stored JSON; no database changes");System.exit(0);
 }
}
