package mfserver.net;
import veritabani.MarketEsya;
import mfserver.main.MFServer;
import io.netty.buffer.*;
import java.util.*;

public final class ShopTransactions {
 /** Save the owned item's native favorite flag before acknowledging it in memory. */
 public static boolean setFavorite(PlayerConnection p,int full,boolean favorite){
  synchronized(p.kullanici){
   Map.Entry<String,MarketEsya> item=owned(p,full);
   if(item==null)return false;
   if(item.getValue().kullan==favorite)return true;
   if(MFServer.colKullanici==null)throw new IllegalStateException("Account storage unavailable");
   org.bson.Document fields=new org.bson.Document("market."+item.getKey()+".kullan",favorite);
   com.mongodb.client.result.UpdateResult saved=MFServer.colKullanici.updateOne(
       com.mongodb.client.model.Filters.eq("_id",p.kullanici.code),new org.bson.Document("$set",fields));
   if(!saved.wasAcknowledged()||saved.getMatchedCount()!=1)return false;
   item.getValue().kullan=favorite;
   return true;
  }
 }
 /** Reconcile shop badges with owned items, including legacy item IDs. */
 public static Set<Integer> syncOwnedBadges(veritabani.Kullanici user){
  Set<Integer> added=new LinkedHashSet<Integer>(),items=new HashSet<Integer>();
  for(String key:user.market.keySet()){
   int[] pair=ShopCatalog.pair(Integer.parseInt(key));int full=ShopCatalog.fullId(pair[1],pair[0]);items.add(full);
   com.google.gson.JsonElement badge=ShopCatalog.BADGES.get(String.valueOf(full));
   if(badge!=null&&user.rozetler.add(badge.getAsInt()))added.add(badge.getAsInt());
  }
  boolean allColors=true;for(int color=0;color<7;color++)if(!items.contains(ShopCatalog.fullId(21,color)))allColors=false;
  if(allColors&&user.rozetler.add(412))added.add(412);
  return added;
 }

 public static List<Integer> banners(veritabani.Kullanici user){
  List<Integer> owned=new ArrayList<Integer>();owned.add(1);
  if(user.shopBanners!=null)for(Integer id:user.shopBanners)if(id!=null&&!owned.contains(id))owned.add(id);
  return owned;
 }
 public static int banner(veritabani.Kullanici user){
  return user.equippedBanner>0&&user.equippedBanner<=65535&&banners(user).contains(user.equippedBanner)&&ShopCatalog.BANNERS.has(String.valueOf(user.equippedBanner))?user.equippedBanner:0;
 }
 public static boolean applyExtra(PlayerConnection p,int action,int id,int currency){
  synchronized(p.kullanici){
   if(p.kullanici.shopEmojis==null)p.kullanici.shopEmojis=new ArrayList<Integer>();
   if(p.kullanici.shopBanners==null)p.kullanici.shopBanners=new ArrayList<Integer>();
   if(action==32){
    if(id!=0&&(!banners(p.kullanici).contains(id)||!ShopCatalog.BANNERS.has(String.valueOf(id))))return false;
    if(id<0||id>65535)return false;
    p.kullanici.equippedBanner=id;return true;
   }
   if((action!=25&&action!=33)||(currency!=0&&currency!=1)||id<0)return false;
   if(action==33&&id==1)return false;
   com.google.gson.JsonObject catalog=action==25?ShopCatalog.EMOJIS:ShopCatalog.BANNERS;
   if(!catalog.has(String.valueOf(id)))return false;
   List<Integer> owned=action==25?p.kullanici.shopEmojis:p.kullanici.shopBanners;
   if(owned.contains(id))return false;
   com.google.gson.JsonObject meta=catalog.getAsJsonObject(String.valueOf(id));
   int cheese=meta.get("cheese_price").getAsInt(),fraises=meta.get("strawberry_price").getAsInt();
   int price=currency==1?fraises:cheese,other=currency==1?cheese:fraises;
   if(price<0||(price==0&&other>0))return false;
   int balance=currency==1?p.kullanici.marketCilek:p.kullanici.marketPey;
   if(balance<price)return false;
   if(currency==1)p.kullanici.marketCilek-=price;else p.kullanici.marketPey-=price;
   owned.add(id);return true;
  }
 }


 public static int apply(PlayerConnection p,int action,int full,boolean fraises){
  synchronized(p.kullanici){
   ShopCatalog.Item meta=ShopCatalog.ITEMS.get(full);Map.Entry<String,MarketEsya> owned=owned(p,full);
   if(action==19){
    if(meta==null||owned!=null||meta.special)return 0;int price=fraises?meta.fraises:meta.cheese,other=fraises?meta.cheese:meta.fraises;
    if(price<0||(price==0&&other>0))return 0;int balance=fraises?p.kullanici.marketCilek:p.kullanici.marketPey;if(balance<price)return 0;
    if(fraises)p.kullanici.marketCilek-=price;else p.kullanici.marketPey-=price;
    p.kullanici.market.put(String.valueOf(full),new MarketEsya(meta.category));syncOwnedBadges(p.kullanici);return 1;
   }
   if(action!=18||owned==null)return 0;
   int[] pair=ShopCatalog.pair(Integer.parseInt(owned.getKey()));int id=pair[0],cat=pair[1];String[] look=ShopCatalog.normalizeLook(p.kullanici.tip).split(";",-1);String[] slots=look[1].split(",",-1);
   StringBuilder custom=new StringBuilder();MarketEsya value=owned.getValue();if(value.kisisellestirme)for(int color:ShopCatalog.defaults(full,value.renkler)){if(custom.length()>0)custom.append('+');custom.append(String.format(Locale.ROOT,"%06x",color));}
   if(cat>=0&&cat<12)slots[cat]=slots[cat].split("_",2)[0].equals(String.valueOf(id))?"0":id+(custom.length()>0?"_"+custom:"");
   else if(cat==22){look[0]=look[0].equals(String.valueOf(id))?"1":String.valueOf(id);p.kullanici.kurkRenk="78583a";}
   else if(cat==21){String[] colors={"bd9067","593618","8c887f","dfd8ce","4e443a","e3c07e","272220"};if(id<0||id>=colors.length)return 0;look[0]="1";p.kullanici.kurkRenk=p.kullanici.kurkRenk.equals(colors[id])?"78583a":colors[id];}
   else return 0;
   look[1]=String.join(",",slots);p.kullanici.tip=String.join(";",look);return 2;
  }
 }

 static Map.Entry<String,MarketEsya> owned(PlayerConnection p,int full){
  for(Map.Entry<String,MarketEsya> entry:p.kullanici.market.entrySet()){
   int[] pair=ShopCatalog.pair(Integer.parseInt(entry.getKey()));
   if(ShopCatalog.fullId(pair[1],pair[0])==full)return entry;
  }return null;
 }
 public static int customize(PlayerConnection p,int action,int full,boolean fraises,int[] colors){
  synchronized(p.kullanici){
   Map.Entry<String,MarketEsya> entry=owned(p,full);if(entry==null)return 0;
   int key=Integer.parseInt(entry.getKey());int[] pair=ShopCatalog.pair(key);int id=pair[0],cat=pair[1];
   int[] meta=p.server.ShopList.get(MFServer.get_id_by_cat(id,cat));if(meta==null)meta=p.server.ShopList.get(key);
   if(meta==null||meta[0]<=0)return 0;
   MarketEsya item=entry.getValue();
   if(action==20){
    if(item.kisisellestirme)return 0;
    int price=fraises?20:2000;int balance=fraises?p.kullanici.marketCilek:p.kullanici.marketPey;if(balance<price)return 0;
    if(fraises)p.kullanici.marketCilek-=price;else p.kullanici.marketPey-=price;
    item.kisisellestirme=true;item.renkler=new ArrayList<Integer>();for(int color:ShopCatalog.defaults(full,item.renkler))item.renkler.add(color);return 1;
   }
   if(action!=21||!item.kisisellestirme||colors==null||colors.length>meta[0])return 0;
   for(int color:colors)if(color<0||color>0xffffff)return 0;
   java.util.List<Integer> selected=new ArrayList<Integer>();for(int color:colors)selected.add(color);colors=ShopCatalog.defaults(full,selected);item.renkler=new ArrayList<Integer>();StringBuilder custom=new StringBuilder();
   for(int color:colors){item.renkler.add(color);if(custom.length()>0)custom.append('+');custom.append(String.format(Locale.ROOT,"%06x",color));}
   String[] look=ShopCatalog.normalizeLook(p.kullanici.tip).split(";",-1);
   if(cat>=0&&cat<12){String[] slots=look[1].split(",",-1);
    if(slots[cat].split("_",2)[0].equals(String.valueOf(id))){slots[cat]=id+(custom.length()>0?"_"+custom:"");look[1]=String.join(",",slots);p.kullanici.tip=String.join(";",look);return 2;}
   }
   return 1;
  }
 }



 public static void purchaseExtra(PlayerConnection p,int action,int id,int currency)throws Exception {
  synchronized(p.kullanici){
   if(applyExtra(p,action,id,currency)&&MFServer.colKullanici!=null)p.kullanici.updateOne("code","shopEmojis","shopBanners","equippedBanner","marketPey","marketCilek");
   p.sendShopList();
   if(action==25)p.sendPurchasedEmojis();
  }
 }
 public static void purchaseItem(PlayerConnection p,int action,int item,boolean fraises)throws Exception {
  synchronized(p.kullanici){
   Set<Integer> before=new HashSet<Integer>(p.kullanici.rozetler);
   int changed=apply(p,action,item,fraises);
   if(changed>0&&MFServer.colKullanici!=null)p.kullanici.updateOne("code","market","marketPey","marketCilek","tip","kurkRenk","rozetler");
   if(changed>0)for(int badge:p.kullanici.rozetler)if(!before.contains(badge))p.sendUnlockedShopBadge(badge);
   if(changed==2)p.sendLookChange();else p.sendShopList();
  }
 }
 public static void customizeItem(PlayerConnection p,int action,int item,boolean fraises,int[] colors)throws Exception {
  synchronized(p.kullanici){
   int changed=customize(p,action,item,fraises,colors);
   if(changed>0&&MFServer.colKullanici!=null)p.kullanici.updateOne("code","market","marketPey","marketCilek","tip");
   if(changed==2)p.sendLookChange();else p.sendShopList();
  }
 }

}
