package org.luaj.vm2.lib;

import mfserver.main.*;import mfserver.net.*;import veritabani.*;
import io.netty.buffer.*;import io.netty.channel.embedded.EmbeddedChannel;
import io.netty.buffer.ByteBuf;
import org.bson.*;import org.bson.codecs.*;import org.bson.codecs.configuration.*;import org.bson.codecs.pojo.*;
import java.lang.reflect.*;

public class VerifyShopFavorites {
 static class Client extends VerifyLuaApi.Client {
  Client(MFServer s){super(s,"FavoriteTest",91777);}
  public void sendPacket(ByteBufOutputStream out){sendPacket(out.buffer());}
 }
 static void check(boolean ok,String why){if(!ok)throw new AssertionError(why);}
 static Method handle;
 static void request(Client p,int item,boolean favorite)throws Exception{
  ByteBuf b=Unpooled.buffer();b.writeByte(1).writeByte(149).writeByte(27).writeInt(item).writeBoolean(favorite);
  try{handle.invoke(p,b);}finally{b.release();}
 }
 static void checkPacket(Client p,boolean favorite)throws Exception{
  Method shop=PlayerConnection.class.getDeclaredMethod("sendShopList");shop.setAccessible(true);shop.invoke(p);
  try(ByteBufInputStream in=p.last()){
   check(in.readUnsignedShort()==8*256+20,"Shop reply");in.readInt();in.readInt();in.readUTF();
   check(Packet.readEncoded(in)==1&&Packet.readEncoded(in)==1,"Owned object identity");
   check(in.readBoolean()==favorite,"Favorite reaches native shop on reload");
   check(Packet.readEncoded(in)==-1,"Favorite does not unlock customization");
  }
 }
 public static void main(String[]args)throws Exception{
  MFServer s=new MFServer();MFServer.channel=new EmbeddedChannel();ShopCatalog.install(s);
  Client p=new Client(s);MarketEsya item=new MarketEsya(0);p.kullanici.market.put("1",item);
  CodecRegistry registry=CodecRegistries.fromRegistries(com.mongodb.MongoClientSettings.getDefaultCodecRegistry(),CodecRegistries.fromProviders(PojoCodecProvider.builder().register(MarketEsya.class).automatic(true).build()));
  Codec<MarketEsya> codec=registry.get(MarketEsya.class);BsonDocument stored=new BsonDocument();
  codec.encode(new BsonDocumentWriter(stored),item,EncoderContext.builder().build());
  int[] writes={0};boolean[] fail={false},missing={false};
  MFServer.colKullanici=VerifyLuaApi.jdbcProxy(com.mongodb.client.MongoCollection.class,(o,m,a)->{
   if(m.getName().equals("updateOne")){
    if(fail[0])throw new IllegalStateException("Simulated write failure");
    if(missing[0])return com.mongodb.client.result.UpdateResult.acknowledged(0,0L,null);
    Document set=((Document)a[1]).get("$set",Document.class);
    check(set.size()==1&&set.containsKey("market.1.kullan"),"Only the selected favorite is persisted");
    stored.put("kullan",BsonBoolean.valueOf(set.getBoolean("market.1.kullan")));writes[0]++;
    return com.mongodb.client.result.UpdateResult.acknowledged(1,1L,null);
   }return null;
  });
  handle=PlayerConnection.class.getDeclaredMethod("handle",ByteBuf.class);handle.setAccessible(true);
  request(p,1,true);check(item.kullan&&writes[0]==1,"Real receiver saves immediately");
  request(p,1,true);check(writes[0]==1,"Repeated set is idempotent");
  request(p,999999,true);check(writes[0]==1,"Unowned object cannot be favorited");
  Client reconnect=new Client(s);reconnect.kullanici.market.put("1",codec.decode(new BsonDocumentReader(stored),DecoderContext.builder().build()));
  checkPacket(reconnect,true);
  request(reconnect,1,false);check(writes[0]==2&&!stored.getBoolean("kullan").getValue(),"Unfavorite persists too");
  Client restarted=new Client(s);restarted.kullanici.market.put("1",codec.decode(new BsonDocumentReader(stored),DecoderContext.builder().build()));checkPacket(restarted,false);
  fail[0]=true;try{ShopTransactions.setFavorite(restarted,1,true);throw new AssertionError("Storage failure ignored");}catch(IllegalStateException expected){}fail[0]=false;
  missing[0]=true;check(!ShopTransactions.setFavorite(restarted,1,true),"Missing account rejected");
  check(!restarted.kullanici.market.get("1").kullan&&!stored.getBoolean("kullan").getValue(),"Failed write does not change memory/storage");
  check(!restarted.kullanici.market.get("1").kisisellestirme&&restarted.kullanici.tip.equals("1;0,0,0,0,0,0,0,0,0"),"Favorite does not equip or customize");
  System.out.println("SHOP_FAVORITES_OK nativeReceiver=true immediateSave=true bsonReload=true shopFlag=true unfavorite=true failureAtomic=true");System.exit(0);
 }
}
