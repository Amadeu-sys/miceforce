package mfserver.net;
import com.google.gson.*;
import mfserver.main.MFServer;
import io.netty.buffer.*;
import java.io.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.*;
public final class ShopCatalog {
 public static final String ROOT="shop/catalog/";
 public static final class Item {
  public int category,id,colors,cheese,fraises;public boolean fresh,special;public int[] defaults;
  Item(JsonObject o){category=o.get("type").getAsInt();id=o.get("id").getAsInt();colors=o.get("colors").getAsInt();cheese=o.get("priceChesse").getAsInt();fraises=o.get("priceFraises").getAsInt();fresh=o.get("isNew").getAsBoolean();special=o.get("isSpecial").getAsBoolean();defaults=new int[colors];JsonArray a=o.getAsJsonArray("defaults");if(a.size()!=colors)throw new IllegalStateException("Color defaults mismatch");for(int i=0;i<colors;i++)defaults[i]=Integer.parseInt(a.get(i).getAsString(),16);}
  public int full(){return ShopCatalog.fullId(category,id);}
 }
 public static final LinkedHashMap<Integer,Item> ITEMS=new LinkedHashMap<Integer,Item>();
 public static final JsonObject SHAMAN=read("json/ShamanItems.json"),EMOJIS=read("json/shop_emojis.json"),BANNERS=read("json/shop_banners.json"),BADGES=read("json/shop_badges.json"),LOOKS=read("ShopFullLooks.json");
 public static final JsonObject SALES=read("json/shop_sales.json");

 /** Native staff windows: opening them reads the same catalog used by the shop. */
 public static void openFashionPanel(PlayerConnection player,boolean sales)throws IOException{
  if(player.kullanici.yetki!=10&&!player.kullanici.isFashion)return;
  ByteBufOutputStream out=MFServer.getStream();out.writeByte(144);out.writeByte(sales?29:22);
  if(sales){
   JsonArray rows=SALES.getAsJsonArray("sales");out.writeInt(rows.size());
   for(JsonElement value:rows){JsonObject row=value.getAsJsonObject();
    out.writeInt(row.get("id").getAsInt());out.writeUTF(row.get("item").getAsString());
    out.writeUTF(row.get("startDate").getAsString());out.writeUTF(row.get("endDate").getAsString());
    out.writeInt(row.get("discount").getAsInt());out.writeByte(row.get("status").getAsInt());
   }
  }else{
   out.writeInt(LOOKS.entrySet().size());
   for(Map.Entry<String,JsonElement> entry:LOOKS.entrySet()){JsonObject row=entry.getValue().getAsJsonObject();
    out.writeInt(Integer.parseInt(entry.getKey()));out.writeUTF(row.get("name").getAsString());
    out.writeByte(row.get("image").getAsInt());out.writeUTF(row.get("date").getAsString());
    out.writeUTF(normalizeLook(row.get("look").getAsString()));out.writeByte(row.get("status").getAsInt());
   }
  }
  player.sendPacket(out.buffer());
 }
 static {List<Item> rows=new ArrayList<Item>();for(Map.Entry<String,JsonElement> e:read("json/shop_items.json").getAsJsonObject("items").entrySet())rows.add(new Item(e.getValue().getAsJsonObject()));Collections.sort(rows,new Comparator<Item>(){public int compare(Item a,Item b){int ac=a.category==22?12:a.category==21?13:a.category,bc=b.category==22?12:b.category==21?13:b.category;return ac==bc?Integer.compare(b.id,a.id):Integer.compare(ac,bc);}});for(Item item:rows)if(ITEMS.put(item.full(),item)!=null)throw new IllegalStateException("Duplicate full ID");}
 static JsonObject read(String path){try(Reader r=Files.newBufferedReader(Paths.get(ROOT+path),StandardCharsets.UTF_8)){return new JsonParser().parse(r).getAsJsonObject();}catch(IOException e){throw new IllegalStateException("Cannot load shop catalog "+path,e);}}
 public static int[] pair(int full){Item item=ITEMS.get(full);return item==null?MFServer.get_cat_by_id(full):new int[]{item.id,item.category};}
 public static int[] defaults(int full,List<Integer> selected){Item item=ITEMS.get(full);int n=item==null?selected.size():item.colors;int[] result=new int[n];for(int i=0;i<n;i++)result[i]=i<selected.size()?selected.get(i):item.defaults[i];return result;}
 public static void install(MFServer server)throws IOException{
  server.ShopList.clear();ByteBuf b=Unpooled.buffer();ByteBufOutputStream out=new ByteBufOutputStream(b);out.writeInt(ITEMS.size());
  for(Item item:ITEMS.values()){server.ShopList.put(item.full(),new int[]{item.colors,item.cheese,item.fraises,item.fresh?1:0});out.writeShort(item.category);out.writeShort(item.id);out.writeByte(item.colors);out.writeByte(item.fresh?1:0);out.writeByte(item.special?1:0);out.writeInt(item.cheese);out.writeInt(item.fraises);out.writeBoolean(false);}
  server.shop_byte=new byte[b.readableBytes()];b.readBytes(server.shop_byte);b.release();
  MFServer.ShamanShopList.clear();for(JsonElement e:SHAMAN.getAsJsonArray("shamanItems")){JsonObject o=e.getAsJsonObject();MFServer.ShamanShopList.put(o.get("id").getAsInt(),new int[]{o.get("colors").getAsInt(),o.get("isNew").getAsInt(),o.get("isSpecial").getAsInt(),o.get("priceCheese").getAsInt(),o.get("priceFraises").getAsInt()});}
  MFServer.BadgeList.clear();for(Map.Entry<String,JsonElement> e:BADGES.entrySet())MFServer.BadgeList.put(Integer.parseInt(e.getKey()),e.getValue().getAsInt());
  MFServer.fashion.clear();for(Map.Entry<String,JsonElement> e:LOOKS.entrySet()){JsonObject o=e.getValue().getAsJsonObject();if(o.get("status").getAsInt()==1)MFServer.fashion.put(Integer.parseInt(e.getKey()),new String[]{o.get("image").getAsString(),ShopCatalog.normalizeLook(o.get("look").getAsString())});}
  System.out.println("SHOP_LOADED mouse="+ITEMS.size()+" shaman="+MFServer.ShamanShopList.size()+" emojis="+EMOJIS.entrySet().size()+" banners="+BANNERS.entrySet().size());
 }
 public static void extraCatalog(ByteBufOutputStream out,JsonObject catalog)throws IOException{
  Packet.writeEncoded(out,catalog.entrySet().size());for(Map.Entry<String,JsonElement> e:catalog.entrySet()){JsonObject o=e.getValue().getAsJsonObject();Packet.writeEncoded(out,Integer.parseInt(e.getKey()));Packet.writeEncoded(out,o.get("cheese_price").getAsInt());Packet.writeEncoded(out,o.get("strawberry_price").getAsInt());out.writeBoolean(o.get("is_new").getAsBoolean());}
 }
 public static int fullId(int cat,int id){return id>=100?(cat+1)*10000+id:cat*100+id;}
 public static String normalizeLook(String value){String[] p=value.split(";",-1);if(p.length<2)return value;String[] slots=p[1].split(",",-1);StringBuilder b=new StringBuilder(p[0]).append(';');for(int i=0;i<12;i++){if(i>0)b.append(',');b.append(i<slots.length&&!slots[i].isEmpty()?slots[i]:"0");}for(int i=2;i<p.length;i++)b.append(';').append(p[i]);return b.toString();}
 public static void writeOwned(ByteBufOutputStream out,java.util.List<Integer> items)throws IOException{
  java.util.Set<Integer> unique=new java.util.LinkedHashSet<Integer>();
  if(items!=null)for(Integer item:items)if(item!=null&&item>=0)unique.add(item);
  Packet.writeEncoded(out,unique.size());for(int item:unique)Packet.writeEncoded(out,item);
 }
}
