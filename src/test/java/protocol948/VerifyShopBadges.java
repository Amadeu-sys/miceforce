import mfserver.main.*;import mfserver.net.*;import veritabani.*;import io.netty.buffer.*;import io.netty.channel.embedded.EmbeddedChannel;import java.util.*;
public class VerifyShopBadges {
 static void check(boolean b,String m){if(!b)throw new AssertionError(m);}
 static class Client extends PlayerConnection {
  List<byte[]> packets=new ArrayList<>();Client(MFServer s){super(new ClientHandler(s,"127.0.0.1"),new EmbeddedChannel());kullanici=new Kullanici();kullanici.marketPey=1000000;kullanici.marketCilek=1000000;}
  public void sendPacket(ByteBuf p){byte[] raw=new byte[p.readableBytes()];p.readBytes(raw);p.release();packets.add(raw);}
  public void sendPacket(ByteBufOutputStream p){sendPacket(p.buffer());}
 }
 public static void main(String[] args)throws Exception{
  MFServer s=new MFServer();MFServer.channel=new EmbeddedChannel();s.LoadShopData();Client p=new Client(s);
  check(ShopCatalog.BADGES.get("2202").getAsInt()==4&&ShopCatalog.BADGES.get("230378").getAsInt()==542&&ShopCatalog.BADGES.get("230379").getAsInt()==543,"Synced fur badges missing");
  check(ShopTransactions.apply(p,19,2202,false)==1&&p.kullanici.rozetler.contains(4),"Purchase does not unlock badge");
  int balance=p.kullanici.marketPey;check(ShopTransactions.apply(p,19,2202,false)==0&&balance==p.kullanici.marketPey,"Duplicate purchase charged");
  check(ShopTransactions.syncOwnedBadges(p.kullanici).isEmpty(),"Badge awarded repeatedly");
  Kullanici old=new Kullanici();old.market.put("33492",new MarketEsya(22));int full=ShopCatalog.fullId(22,100);Integer expected=ShopCatalog.BADGES.get(String.valueOf(full)).getAsInt();
  check(ShopTransactions.syncOwnedBadges(old).contains(expected),"Legacy fur ownership not reconciled");
  old.rozetler.add(60000);ShopTransactions.syncOwnedBadges(old);check(old.rozetler.contains(60000),"Unrelated badge removed");
  Kullanici colors=new Kullanici();for(int color=0;color<6;color++)colors.market.put(String.valueOf(2100+color),new MarketEsya(21));
  ShopTransactions.syncOwnedBadges(colors);check(!colors.rozetler.contains(412),"All-colors badge awarded too early");colors.market.put("2106",new MarketEsya(21));check(ShopTransactions.syncOwnedBadges(colors).contains(412),"All-colors badge missing");
  Client buyer=new Client(s);Room room=new Room(s,"es-1");buyer.room=room;room.clients.put("Buyer",buyer);
  ShopTransactions.purchaseItem(buyer,19,2202,false);boolean notification=false;
  for(byte[] raw:buyer.packets){ByteBufInputStream in=new ByteBufInputStream(Unpooled.wrappedBuffer(raw),true);int packet=in.readUnsignedShort();if(packet==2090){check(in.readInt()==buyer.kullanici.code&&in.readUnsignedShort()==4&&in.available()==0,"Unlock notification format");notification=true;}in.close();}
  check(notification,"Missing immediate badge notification");
  Client assets=new Client(s);assets.kullanici.tip="371;0,0,0,0,0,0,0,0,0,0,0,0";
  assets.kullanici.market.put("230300",new MarketEsya(22));assets.sendFurPreload();
  ByteBufInputStream preload=new ByteBufInputStream(Unpooled.wrappedBuffer(assets.packets.get(0)),true);
  check(preload.readUnsignedShort()==36898,"Fur preload packet ID");int count=Packet.readEncoded(preload);check(count>127,"Preload count should support encoded multi-byte lengths");
  check(Packet.readEncoded(preload)==371&&Packet.readEncoded(preload)==300,"Owned/equipped furs should load first");Set<Integer> furs=new HashSet<>();furs.add(371);furs.add(300);
  for(int i=2;i<count;i++){int fur=Packet.readEncoded(preload);check(fur>217&&furs.add(fur),"Duplicate/bundled fur requested");}
  check(preload.available()==0,"Fur preload alignment");preload.close();int sent=assets.packets.size();assets.sendFurPreload();check(assets.packets.size()==sent,"Furs preloaded repeatedly");
  System.out.println("SHOP_BADGES_OK purchase, notification, legacy ownership, duplicates, all colors; no database changes");System.exit(0);
 }
}
