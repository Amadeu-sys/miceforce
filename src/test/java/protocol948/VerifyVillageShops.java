package org.luaj.vm2.lib;

import mfserver.main.*;
import mfserver.net.*;
import veritabani.*;
import org.bson.Document;
import java.util.*;
import java.lang.reflect.*;
import io.netty.buffer.*;

/** Native catalog and real purchase path, with isolated account storage. */
public class VerifyVillageShops {
    static void check(boolean ok, String why) { if (!ok) throw new AssertionError(why); }
    static Method open;
    static void open(VerifyLuaApi.Client p, String npc) throws Exception { open.invoke(p, npc, null); }
    static int find(MFServer s, String npc, int type, int id) {
        ArrayList<ArrayList> rows = s.villageShopRows(npc, 0);
        for (int i=0;i<rows.size();i++) {
            int[] item=PlayerConnection.eventShopRow(rows.get(i));
            if(item[0]==type&&item[1]==id)return i;
        }
        throw new AssertionError("Missing reward "+npc+":"+type+":"+id);
    }
    public static void main(String[] args) throws Exception {
        MFServer server=new MFServer();MFServer.instance=server;MFServer.channel=new io.netty.channel.embedded.EmbeddedChannel();
        Method load=MFServer.class.getDeclaredMethod("loadDefaultVillageBots");load.setAccessible(true);load.invoke(server);
        open=PlayerConnection.class.getDeclaredMethod("sendBotShop",String.class,L_Room.class);open.setAccessible(true);
        VerifyLuaApi.ControlRoom room=new VerifyLuaApi.ControlRoom(server);
        VerifyLuaApi.Client p=new VerifyLuaApi.Client(server,"VillageTest",912345);p.room=room;
        room.clients.put(p.kullanici.isim,p);room.clients_p.put(p.kullanici.code,p);
        final Document[] saved={null};final int[] writes={0};final boolean[] fail={false}, reject={false};
        MFServer.colKullanici=VerifyLuaApi.jdbcProxy(com.mongodb.client.MongoCollection.class,(o,m,a)->{
            if(m.getName().equals("updateOne")) {
                if(fail[0])throw new IllegalStateException("test storage failure");
                if(reject[0])return com.mongodb.client.result.UpdateResult.acknowledged(0,0L,null);
                saved[0]=(Document)a[1];writes[0]++;return com.mongodb.client.result.UpdateResult.acknowledged(1,1L,null);
            }return null;
        });
        String[] names={"Oracle","Papaille","Elise","Buffy","Delphilante","Indiana Mouse","Prof","Cassidy","Von Drekkemouse"};
        int[] counts={19,6,1,16,14,14,1,5,20};
        for(int n=0;n<names.length;n++) {
            ArrayList<ArrayList> rows=(ArrayList<ArrayList>)server.bots.get(names[n]).get(6);
            check(rows.size()==counts[n],"Wiki catalog count "+names[n]);
            for(ArrayList row:rows)PlayerConnection.eventShopRow(row);
        }
        String[] sellers={"Oracle","Buffy","Cassidy","Delphilante","Von Drekkemouse"};
        int[] ids={450,138,10203,265,373}, coins={2505,2506,2508,2509,2507}, badges={347,349,348,351,350};
        for(int n=0;n<ids.length;n++) {
            p.kullanici.esyalar.put(""+coins[n],new Nesne(51,false));open(p,sellers[n]);
            try(ByteBufInputStream in=p.last()) {
                check(in.readUnsignedShort()==26*256+38,"Native event shop packet");
                in.readUTF();in.readUnsignedByte();
                check(in.readUnsignedByte()==0&&in.readUnsignedByte()==5&&in.readInt()==ids[n],"Native accessory type/int32 ID");
            }
            check(p.buyEventShopItem(find(server,sellers[n],5,ids[n])),"Accessory purchase");
            MarketEsya item=p.kullanici.market.get(""+ids[n]);
            check(item!=null&&!item.kisisellestirme&&!item.kullan&&item.renkler.isEmpty(),"Owned, without free customization/favorite");
            check(p.kullanici.rozetler.contains(badges[n])&&p.kullanici.esyalar.get(""+coins[n]).sayi==1,"Badge and exact price");
            Document fields=saved[0].get("$set",Document.class);
            check(fields.containsKey("market")&&fields.containsKey("rozetler")&&fields.containsKey("esyalar"),"One durable write for reward, badge and debit");
            int before=writes[0];check(!p.buyEventShopItem(0)&&writes[0]==before,"No repeat purchase/debit");
            check(p.packets.stream().anyMatch(b->b.length>=2&&(b[0]&255)==8&&(b[1]&255)==42),"Native badge notification");
        }
        // Failed persistence cannot deduct coins or add even part of the reward.
        p.kullanici.market.remove("450");p.kullanici.rozetler.remove(347);p.kullanici.esyalar.put("2505",new Nesne(50,false));open(p,"Oracle");
        fail[0]=true;try{p.buyEventShopItem(0);throw new AssertionError("Storage failure ignored");}catch(IllegalStateException expected){}fail[0]=false;
        reject[0]=true;check(!p.buyEventShopItem(0),"Missing account rejected");reject[0]=false;
        check(!p.kullanici.market.containsKey("450")&&!p.kullanici.rozetler.contains(347)&&p.kullanici.esyalar.get("2505").sayi==50,"Failure leaves account intact");
        // Titles recheck achievements at purchase time, not just while drawing buttons.
        p.kullanici.esyalar.put("2260",new Nesne(1000,false));open(p,"Von Drekkemouse");
        int title=find(server,"Von Drekkemouse",3,464),before=writes[0];
        p.kullanici.extraStats.survivor=74;check(!p.buyEventShopItem(title)&&writes[0]==before,"Survivor threshold enforced");
        p.kullanici.extraStats.survivor=75;check(p.buyEventShopItem(title)&&p.kullanici.unvanlar.contains(464),"Survivor threshold accepted");
        title=find(server,"Von Drekkemouse",3,474);p.kullanici.extraStats.survivor=100000;
        check(!p.buyEventShopItem(title),"Wins cannot satisfy kill requirement");
        p.kullanici.extraStats.survivor_killed=1000;check(p.buyEventShopItem(title),"Kill title requirement accepted");
        p.kullanici.esyalar.put("2257",new Nesne(10,false));open(p,"Prof");check(p.buyEventShopItem(0)&&p.kullanici.esyalar.get("800").sayi==20&&!p.kullanici.esyalar.containsKey("2257"),"Prof gives twenty cheese tokens");
        p.kullanici.esyalar.put("2620",new Nesne(50,false));open(p,"Papaille");check(p.buyEventShopItem(1)&&p.kullanici.esyalar.get("800").sayi==70,"Papaille accepts no-skill feathers");
        p.kullanici.esyalar.put("2253",new Nesne(100,false));open(p,"Oracle");check(p.buyEventShopItem(find(server,"Oracle",4,2505))&&p.kullanici.esyalar.get("2505").sayi==51,"Premium feather conversion");
        // Six-hour deterministic selections and the full exclusion set, across many periods.
        Set<Integer> excluded=new HashSet<>(Arrays.asList(0,21,407,2251,2439,2515,2516,2498,7,2447));
        for(long epoch=0;epoch<100;epoch++) {
            ArrayList<ArrayList> rows=server.villageShopRows("Elise",epoch);
            check(rows.equals(server.villageShopRows("Elise",epoch)),"Selection stable within room period");
            Map<Integer,Integer> perCoin=new HashMap<>();
            for(int i=1;i<rows.size();i++) {
                int[] item=PlayerConnection.eventShopRow(rows.get(i));
                check(item[0]==4&&!excluded.contains(item[1])&&item[3]>=1&&item[3]<=5&&item[4]>=1&&item[4]<=10,"Elise eligible reward/price/amount");
                perCoin.put(item[2],perCoin.getOrDefault(item[2],0)+1);
            }
            check(perCoin.keySet().equals(new HashSet<>(Arrays.asList(2253,2254,2260,2261))),"Elise accepted coins");
            for(int count:perCoin.values())check(count>=1&&count<=2,"One or two choices per coin");
        }
        check(!server.villageShopRows("Elise",0).equals(server.villageShopRows("Elise",1)),"New period rotates offers");
        open(p,"Elise");p.kullanici.esyalar.put("2253",new Nesne(1,false));check(p.buyEventShopItem(0)&&p.kullanici.esyalar.get("21").sayi==5,"Elise permanent offer");
        System.out.println("VILLAGE_SHOPS_OK catalogs=9 accessories=5 badges=true requirements=true persistenceFailures=true rotation=true");
        System.exit(0);
    }
}
