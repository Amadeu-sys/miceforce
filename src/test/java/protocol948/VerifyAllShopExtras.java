import mfserver.main.*;import mfserver.net.*;import veritabani.*;import io.netty.channel.embedded.EmbeddedChannel;import com.google.gson.*;
public class VerifyAllShopExtras {
 static void check(boolean v,String m){if(!v)throw new AssertionError(m);}
 public static void main(String[]args)throws Exception{
  MFServer s=new MFServer();MFServer.channel=new EmbeddedChannel();PlayerConnection p=new PlayerConnection(new ClientHandler(s,"127.0.0.1"),new EmbeddedChannel());p.kullanici=new Kullanici();p.kullanici.marketPey=10000000;p.kullanici.marketCilek=10000000;
  int emojiCount=0,bannerCount=0;
  for(java.util.Map.Entry<String,JsonElement> row:ShopCatalog.EMOJIS.entrySet()){
   int id=Integer.parseInt(row.getKey());check(id>0&&id<=65535,"Emoji exceeds SWF protocol");JsonObject price=row.getValue().getAsJsonObject();int before=p.kullanici.marketPey;
   check(ShopTransactions.applyExtra(p,25,id,0),"Emoji purchase rejected: "+id);check(p.kullanici.shopEmojis.contains(id)&&p.kullanici.marketPey==before-price.get("cheese_price").getAsInt(),"Emoji ownership/balance");
   check(!ShopTransactions.applyExtra(p,25,id,0),"Duplicate emoji purchase");emojiCount++;
  }
  for(java.util.Map.Entry<String,JsonElement> row:ShopCatalog.BANNERS.entrySet()){
   int id=Integer.parseInt(row.getKey());check(id>0&&id<=65535,"Banner exceeds SWF protocol");
   if(id==1)check(!ShopTransactions.applyExtra(p,33,id,0),"Default banner should not be purchasable");
   else check(ShopTransactions.applyExtra(p,33,id,0),"Banner purchase rejected: "+id);
   check(ShopTransactions.applyExtra(p,32,id,0)&&ShopTransactions.banner(p.kullanici)==id,"Banner equip failed: "+id);bannerCount++;
  }
  check(emojiCount>53&&bannerCount>=9&&ShopCatalog.EMOJIS.has("20025"),"Expanded catalogs missing");
  check(ShopTransactions.applyExtra(p,32,0,0)&&ShopTransactions.banner(p.kullanici)==0,"Banner unequip failed");
  System.out.println("ALL_SHOP_EXTRAS_OK emojis="+emojiCount+" banners="+bannerCount+" purchases/ownership/balances/equip/unequip; no database changes");System.exit(0);
 }
}
