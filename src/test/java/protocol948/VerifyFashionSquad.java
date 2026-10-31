package org.luaj.vm2.lib;

import com.google.gson.*;
import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import mfserver.main.MFServer;
import mfserver.net.*;
import java.lang.reflect.*;
import java.util.*;

public class VerifyFashionSquad {
 static void check(boolean ok,String why){if(!ok)throw new AssertionError(why);}
 static Method receive;
 static void request(VerifyLuaApi.Client p,int cc,boolean trailer)throws Exception{
  ByteBuf b=Unpooled.buffer();b.writeByte(1).writeByte(149).writeByte(cc);if(trailer)b.writeByte(1);
  try{receive.invoke(p,b);}finally{b.release();}
 }
 static void outfits(VerifyLuaApi.Client p)throws Exception{
  request(p,12,false);
  try(ByteBufInputStream in=p.last()){
   check(in.readUnsignedShort()==144*256+22,"Native outfits response 144,22");
   check(in.readInt()==ShopCatalog.LOOKS.entrySet().size(),"Complete catalog, including non-active outfits");
   for(Map.Entry<String,JsonElement> e:ShopCatalog.LOOKS.entrySet()){
    JsonObject row=e.getValue().getAsJsonObject();
    check(in.readInt()==Integer.parseInt(e.getKey())&&in.readUTF().equals(row.get("name").getAsString()),"Outfit identifier/name");
    check(in.readByte()==row.get("image").getAsInt(),"Background is one byte, not a short");
    check(in.readUTF().equals(row.get("date").getAsString()),"Stored date is preserved");
    check(in.readUTF().equals(ShopCatalog.normalizeLook(row.get("look").getAsString())),"Full twelve-slot look");
    check(in.readByte()==row.get("status").getAsInt(),"Native status");
   }
   check(in.available()==0,"Outfits packet alignment");
  }
 }
 public static void main(String[] args)throws Exception{
  MFServer s=new MFServer();MFServer.channel=new EmbeddedChannel();
  receive=PlayerConnection.class.getDeclaredMethod("handle",ByteBuf.class);receive.setAccessible(true);
  VerifyLuaApi.Client p=new VerifyLuaApi.Client(s,"FashionTest",99123);
  p.kullanici.yetki=1;request(p,12,false);request(p,16,false);check(p.packets.isEmpty(),"Ordinary accounts cannot read staff panels");
  p.kullanici.isFashion=true;outfits(p);p.kullanici.isFashion=false;p.kullanici.yetki=10;outfits(p);
  JsonArray existing=ShopCatalog.SALES.getAsJsonArray("sales"),fixture=new JsonArray();
  JsonObject sale=new JsonObject();sale.addProperty("id",9);sale.addProperty("item","22_502");sale.addProperty("startDate","2026-10-25");sale.addProperty("endDate","2026-10-31");sale.addProperty("discount",25);sale.addProperty("status",2);fixture.add(sale);
  ShopCatalog.SALES.add("sales",fixture);
  try{
   request(p,16,false);try(ByteBufInputStream in=p.last()){
    check(in.readUnsignedShort()==144*256+29&&in.readInt()==1&&in.readInt()==9,"Native sales response and int32 count/ID");
    check(in.readUTF().equals("22_502")&&in.readUTF().equals("2026-10-25")&&in.readUTF().equals("2026-10-31"),"Promotion item/dates");
    check(in.readInt()==25&&in.readUnsignedByte()==2&&in.available()==0,"Discount is int32; status is byte");
   }
  }finally{ShopCatalog.SALES.add("sales",existing);}
  int before=p.packets.size();try{request(p,12,true);throw new AssertionError("Unexpected trailer accepted");}catch(InvocationTargetException expected){check(expected.getCause() instanceof java.io.IOException,"Trailer validation");}
  check(p.packets.size()==before,"Invalid request sends no panel");
  request(p,16,false);try(ByteBufInputStream in=p.last()){check(in.readUnsignedShort()==144*256+29&&in.readInt()==existing.size(),"Actual configured sales, with no fabricated promotions");}
  System.out.println("FASHION_SQUAD_WINDOWS_OK requests=149,12/149,16 responses=144,22/144,29 permissions=true alignment=true");System.exit(0);
 }
}
