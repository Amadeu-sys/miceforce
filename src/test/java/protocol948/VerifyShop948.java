import mfserver.main.*;
import mfserver.net.*;
import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import veritabani.*;
import java.lang.reflect.*;
public class VerifyShop948 {
 static class Client extends PlayerConnection {ByteBuf packet;Client(ClientHandler h){super(h,new EmbeddedChannel());}public void sendPacket(ByteBufOutputStream out){packet=out.buffer();}public void sendPacket(ByteBuf data){data.release();}}
 static void check(boolean ok,String why)throws Exception{if(!ok)throw new Exception(why);}
 static int encoded(ByteBufInputStream in)throws Exception{int v=0,s=0,b;do{b=in.readUnsignedByte();v|=(b&127)<<s;s+=7;}while((b&128)!=0);if(s<32&&(b&64)!=0)v|=(-1<<s);return v;}
 public static void main(String[] args)throws Exception{
  MFServer server=new MFServer();MFServer.channel=new EmbeddedChannel();server.LoadShopData();
  check(ShopCatalog.ITEMS.size()==1727&&server.ShopList.size()==1727&&MFServer.ShamanShopList.size()==458,"Catalog not active");
  for(ShopCatalog.Item item:ShopCatalog.ITEMS.values()){check(item.colors==item.defaults.length,"Palette length");check(ShopCatalog.pair(item.full())[0]==item.id&&ShopCatalog.pair(item.full())[1]==item.category,"Full ID roundtrip");}
  ClientHandler h=new ClientHandler(server,"127.0.0.1");Client p=new Client(h);p.kullanici=new Kullanici();p.kullanici.tip="1;0,0,0,0,0,0,0";p.kullanici.kurkRenk="78583a";p.kullanici.marketPey=1000000;
  ShopCatalog.Item hat=ShopCatalog.ITEMS.get(1);check(hat.colors==5&&hat.defaults[0]==0x999999,"Source palette");
  int before=p.kullanici.marketPey;check(ShopTransactions.apply(p,19,1,false)==1,"Purchase");check(p.kullanici.marketPey==before-hat.cheese&&!p.kullanici.market.get("1").kisisellestirme,"Purchase state");
  check(ShopTransactions.apply(p,19,1,false)==0,"Duplicate purchase charged");check(ShopTransactions.apply(p,18,1,false)==2,"Equip");
  check(ShopTransactions.customize(p,21,1,false,new int[]{0xff0000})==0,"Locked customization");
  check(ShopTransactions.customize(p,20,1,false,null)==1&&p.kullanici.market.get("1").renkler.size()==5,"Unlock defaults");
  check(ShopTransactions.customize(p,21,1,false,new int[]{0xff0000})==2,"Customization");check(p.kullanici.market.get("1").renkler.get(0)==0xff0000&&p.kullanici.market.get("1").renkler.get(1)==hat.defaults[1],"Defaults not retained");
  check(p.kullanici.tip.contains("1_ff0000+d46927+d46927+f4ce3d+d46927"),"Equipped palette");
  check(ShopTransactions.customize(p,21,1,false,new int[6])==0,"Color limit");
  ShopCatalog.Item skin=null;for(ShopCatalog.Item item:ShopCatalog.ITEMS.values())if(item.category==22&&item.id>=100&&!item.special&&item.cheese>0){skin=item;break;}
  check(skin!=null&&ShopTransactions.apply(p,19,skin.full(),false)==1&&ShopTransactions.apply(p,18,skin.full(),false)==2&&p.kullanici.tip.startsWith(skin.id+";"),"32-bit skin");
  check(ShopTransactions.applyExtra(p,25,11,0),"Buy emoji");
  check(!ShopTransactions.applyExtra(p,33,1,0)&&ShopTransactions.applyExtra(p,32,1,0),"Default banner equip without purchase");
  Method send=PlayerConnection.class.getDeclaredMethod("sendShopList");send.setAccessible(true);
  for(int refresh=0;refresh<2;refresh++){
   send.invoke(p);ByteBuf b=p.packet;ByteBufInputStream in=new ByteBufInputStream(b);check(in.readUnsignedShort()==8*256+20,"Packet header");in.readInt();in.readInt();in.readUTF();int owned=encoded(in);check(owned==2,"Owned count");
   for(int i=0;i<owned;i++){int id=encoded(in);check(!in.readBoolean(),"Automatic favourite");int colors=encoded(in);if(id==1){check(colors==5,"Owned palette count");for(int j=0;j<colors;j++)check(encoded(in)==(j==0?0xff0000:hat.defaults[j]),"Owned palette RGB");}else{check(colors==-1,"Skin unlocked automatically");}}
   check(in.readInt()==1727,"Mouse catalog count");for(ShopCatalog.Item item:ShopCatalog.ITEMS.values()){check(in.readUnsignedShort()==item.category&&in.readUnsignedShort()==item.id&&in.readUnsignedByte()==item.colors,"Catalog identity/colors");in.readBoolean();in.readByte();check(in.readInt()==item.cheese&&in.readInt()==item.fraises&&!in.readBoolean(),"Catalog prices");}
   int outfits=in.readUnsignedByte();for(int i=0;i<outfits;i++){in.readUnsignedShort();in.readUTF();in.readByte();}int clothes=in.readUnsignedShort();for(int i=0;i<clothes;i++)in.readUTF();check(in.readUnsignedShort()==0,"Unexpected owned shaman");
   check(in.readUnsignedShort()==458,"Shaman catalog count");for(int i=0;i<458;i++){in.readInt();in.readByte();in.readBoolean();in.readByte();in.readInt();in.readUnsignedShort();}
   int emojis=encoded(in);check(emojis==ShopCatalog.EMOJIS.entrySet().size(),"Emoji catalog count");for(int i=0;i<emojis;i++){encoded(in);encoded(in);encoded(in);in.readBoolean();}check(encoded(in)==1&&encoded(in)==11,"Owned emojis");
   int banners=encoded(in);check(banners==ShopCatalog.BANNERS.entrySet().size(),"Banners");for(int i=0;i<banners;i++){encoded(in);encoded(in);encoded(in);in.readBoolean();}check(encoded(in)==1&&encoded(in)==1&&encoded(in)==1&&in.available()==0,"Owned/equipped banner trailer");b.release();
  }
  System.out.println("SHOP948_OK mouse=1727 shaman=458 emojis="+ShopCatalog.EMOJIS.entrySet().size()+" palettes=1727 purchase_equip_customize=true defaults_preserved=true refreshes=2 unread=0 no_accounts_changed");System.exit(0);
 }
}
