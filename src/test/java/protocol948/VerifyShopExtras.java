import mfserver.main.MFServer;
import mfserver.net.*;
import veritabani.Kullanici;
import io.netty.channel.embedded.EmbeddedChannel;
import io.netty.buffer.*;
import io.netty.buffer.ByteBuf;
import org.bson.*;
import org.bson.codecs.*;
import org.bson.codecs.configuration.*;
import org.bson.codecs.pojo.PojoCodecProvider;
import com.mongodb.MongoClientSettings;
import static org.bson.codecs.configuration.CodecRegistries.*;

public class VerifyShopExtras {
 static class Client extends PlayerConnection {
  ByteBuf reply;
  Client(MFServer server){super(new ClientHandler(server,"127.0.0.1"),new EmbeddedChannel());}
  public void sendPacket(ByteBuf packet){if(reply!=null)reply.release();reply=packet;}
  public void sendPacket(ByteBufOutputStream out){if(reply!=null)reply.release();reply=out.buffer();}
 }
 static void check(boolean ok,String message){if(!ok)throw new AssertionError(message);}
 public static void main(String[] args)throws Exception{
  MFServer server=new MFServer();
  PlayerConnection p=new PlayerConnection(new ClientHandler(server,"127.0.0.1"),new EmbeddedChannel());
  p.kullanici=new Kullanici();p.kullanici.code=987;p.kullanici.isim="ProtocolTest";
  p.kullanici.marketPey=200;p.kullanici.marketCilek=20;
  check(ShopTransactions.banners(p.kullanici).contains(1)&&ShopTransactions.applyExtra(p,32,1,0),"Default banner unavailable");
  check(!ShopTransactions.applyExtra(p,32,2,0),"Unowned banner equipped");
  check(ShopTransactions.applyExtra(p,25,11,0)&&p.kullanici.marketPey==0,"Exact cheese balance");
  check(!ShopTransactions.applyExtra(p,25,11,1)&&p.kullanici.marketCilek==20,"Duplicate charged");
  check(ShopTransactions.applyExtra(p,25,12,1)&&p.kullanici.marketCilek==0,"Fraises purchase");
  check(!ShopTransactions.applyExtra(p,25,13,0),"Insufficient balance");
  check(!ShopTransactions.applyExtra(p,33,1,1),"Unavailable currency accepted");
  check(!ShopTransactions.applyExtra(p,25,999999,0)&&!ShopTransactions.applyExtra(p,25,13,2),"Invalid request accepted");
  p.kullanici.marketPey=1500;
  check(!ShopTransactions.applyExtra(p,33,1,0)&&p.kullanici.marketPey==1500,"Default banner charged");
  check(ShopTransactions.applyExtra(p,33,2,0)&&p.kullanici.marketPey==0,"Banner purchase");
  check(ShopTransactions.applyExtra(p,32,1,0)&&ShopTransactions.banner(p.kullanici)==1,"Banner equip");
  CodecRegistry registry=fromRegistries(MongoClientSettings.getDefaultCodecRegistry(),fromCodecs(server.new BsonMapCodec()),fromProviders(PojoCodecProvider.builder().register("veritabani").automatic(true).build()));
  Codec<Kullanici> codec=registry.get(Kullanici.class);
  BsonDocument document=new BsonDocument();
  codec.encode(new BsonDocumentWriter(document),p.kullanici,EncoderContext.builder().build());
  Kullanici restored=codec.decode(new BsonDocumentReader(document),DecoderContext.builder().build());
  check(restored.shopEmojis.equals(p.kullanici.shopEmojis)&&restored.shopBanners.equals(p.kullanici.shopBanners)&&restored.equippedBanner==1&&restored.marketPey==0&&restored.marketCilek==0,"Mongo codec persistence");
  BsonDocument update=veritabani.AltanPOJO.getUpdateFor(p.kullanici,"shopEmojis","shopBanners","equippedBanner","marketPey","marketCilek").toBsonDocument(org.bson.Document.class,registry);
  check(update.getDocument("$set").getInt32("equippedBanner").getValue()==1,"Update persistence");
  Kullanici old=codec.decode(new BsonDocumentReader(BsonDocument.parse("{_id:988,isim:'LegacyTest'}")),DecoderContext.builder().build());
  check(old.shopEmojis.isEmpty()&&old.shopBanners.isEmpty()&&ShopTransactions.banner(old)==0,"Existing account defaults");
  check(ShopTransactions.applyExtra(p,32,0,0)&&ShopTransactions.banner(p.kullanici)==0,"Banner unequip");
  server.LoadShopData();Client client=new Client(server);client.kullanici=new Kullanici();client.state=PlayerConnection.ConnectionState.LOGINED;
  client.kullanici.marketPey=1500;
  ByteBuf request=Unpooled.buffer();ByteBufOutputStream writer=new ByteBufOutputStream(request);
  writer.writeByte(7);writer.writeByte(149);writer.writeByte(33);mfserver.net.Packet.writeEncoded(writer,2);mfserver.net.Packet.writeEncoded(writer,0);
  java.lang.reflect.Method handle=PlayerConnection.class.getDeclaredMethod("handlePacket",ByteBuf.class);handle.setAccessible(true);handle.invoke(client,request);request.release();
  check(client.incID==7&&client.kullanici.shopBanners.contains(2)&&client.kullanici.marketPey==0&&client.reply!=null,"Banner purchase packet");
  request=Unpooled.buffer();writer=new ByteBufOutputStream(request);
  writer.writeByte(8);writer.writeByte(149);writer.writeByte(32);mfserver.net.Packet.writeEncoded(writer,1);
  handle.invoke(client,request);request.release();
  check(client.incID==8&&ShopTransactions.banner(client.kullanici)==1,"Banner equip packet");client.reply.release();
  client.kullanici.isim="ProfileTest";client.kullanici.tag="0000";server.clients.put("ProfileTest",client);
  MFServer.AVATARS.put(client.kullanici.code,0);client.reply=null;client.sendProfile("ProfileTest#0000");
  check(client.reply!=null,"Missing profile");ByteBufInputStream profile=new ByteBufInputStream(client.reply);
  check(profile.readUnsignedShort()==8*256+16,"Profile header");profile.readUTF();profile.readInt();profile.readInt();profile.readByte();profile.readByte();profile.readUTF();profile.readUTF();
  for(int i=0;i<10;i++)profile.readInt();profile.readUnsignedShort();int count=profile.readUnsignedShort();for(int i=0;i<count;i++){profile.readUnsignedShort();profile.readByte();}
  profile.readUTF();profile.readUnsignedShort();count=profile.readUnsignedShort();for(int i=0;i<count;i++)profile.readUnsignedShort();
  count=profile.readUnsignedByte();for(int i=0;i<count;i++){profile.readByte();profile.readInt();profile.readInt();profile.readUnsignedShort();}
  profile.readByte();count=profile.readUnsignedByte();for(int i=0;i<count;i++)profile.readByte();profile.readBoolean();profile.readInt();
  check(profile.readUnsignedShort()==1&&profile.available()==0,"Profile banner/schema");client.reply.release();
  java.lang.reflect.Method emojis=PlayerConnection.class.getDeclaredMethod("sendPurchasedEmojis");emojis.setAccessible(true);
  client.reply=null;
  for(boolean owned:new boolean[]{false,true}){
   client.kullanici.shopEmojis.clear();if(owned){client.kullanici.shopEmojis.add(11);client.kullanici.shopEmojis.add(128);}
   emojis.invoke(client);ByteBufInputStream available=new ByteBufInputStream(client.reply);
   check(available.readUnsignedShort()==144*256+44,"Emoji selector packet");
   check(mfserver.net.Packet.readEncoded(available)==(owned?2:0),"Emoji selector count");
   if(owned)check(mfserver.net.Packet.readEncoded(available)==11&&mfserver.net.Packet.readEncoded(available)==128,"Emoji selector ownership");
   check(available.available()==0,"Unexpected shop data in emoji selector");client.reply.release();client.reply=null;
  }
  for(int value:new int[]{0,1,63,64,127,128,255,32767,Integer.MAX_VALUE,-1}){
   ByteBuf bytes=Unpooled.buffer();mfserver.net.Packet.writeEncoded(new ByteBufOutputStream(bytes),value);
   check(mfserver.net.Packet.readEncoded(new ByteBufInputStream(bytes))==value&&bytes.readableBytes()==0,"Encoded integer "+value);bytes.release();
  }
  System.out.println("SHOP_EXTRAS_OK purchases=true duplicate_protection=true equip_unequip=true mongo_codec_roundtrip=true legacy_accounts=true no_accounts_changed");System.exit(0);
 }
}
