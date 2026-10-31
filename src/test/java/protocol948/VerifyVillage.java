import mfserver.main.*;import mfserver.util.*;import org.luaj.vm2.*;import org.luaj.vm2.lib.*;import org.luaj.vm2.lib.jse.*;import java.sql.*;import java.io.*;import io.netty.channel.embedded.EmbeddedChannel;
public class VerifyVillage {
 static class VillageRoom extends Room{VillageRoom(MFServer s){super(s,"es-village1");}public void NewRound(){System.out.println("NEWROUND requested map="+(NextMap==null?"null":NextMap.id));}}
 public static void main(String[]args)throws Exception{
  try(Connection c=DriverManager.getConnection("jdbc:mysql://localhost/game?useSSL=false","root","");Statement st=c.createStatement();ResultSet rs=st.executeQuery("select id,perm,length(xml),name from maps where id=801")){while(rs.next())System.out.println("VILLAGE_MAP id="+rs.getInt(1)+" perm="+rs.getInt(2)+" xmlBytes="+rs.getInt(3)+" author="+rs.getString(4));}
  MFServer s=new MFServer();MFServer.channel=new EmbeddedChannel();VillageRoom r=new VillageRoom(s);r.l_room=new L_Room(r,false);r.l_room.t=new LUA_THREAD(r.l_room,z->{});
  Globals globals=JsePlatform.standardGlobals(r.l_room);r.l_room.global=globals;
  try(InputStream in=globals.finder.findResource(r.LUAFile)){globals.load(in,"Village.lua","t",globals).call();}
  com.zaxxer.hikari.HikariConfig config=new com.zaxxer.hikari.HikariConfig();config.setJdbcUrl("jdbc:mysql://localhost/game?useSSL=false");config.setUsername("root");config.setPassword("");config.setMaximumPoolSize(1);MFServer.DS=new com.zaxxer.hikari.HikariDataSource(config);
  MFServer.instance=s;s.update_bots();System.out.println("NPC definitions="+s.bots.size());
  Room live=new Room(s,"es-village1");
  VerifyInventory.Client client=new VerifyInventory.Client(s);client.Lang="ES";client.kullanici.yetki=10;client.isNew=true;
  live.addClient(client);Thread.sleep(1500);
  if(live.Map==null||live.Map.id!=801||live.l_room==null||!live.l_room.t.isAlive())throw new AssertionError("Village bootstrap failed");
  int maps=0,npcs=0;for(byte[] raw:client.packets){io.netty.buffer.ByteBufInputStream packet=new io.netty.buffer.ByteBufInputStream(io.netty.buffer.Unpooled.wrappedBuffer(raw),true);int id=packet.readUnsignedShort();
   if(id==1282){maps++;if(packet.readInt()!=801)throw new AssertionError("Village must retain salon map identity with server XML");}
   if(id==2078){if(maps==0)throw new AssertionError("NPC arrived before map");npcs++;packet.readInt();packet.readUTF();packet.readShort();packet.readBoolean();String look=packet.readUTF();
    mfserver.net.Packet.readEncoded(packet);mfserver.net.Packet.readEncoded(packet);if(mfserver.net.Packet.readEncoded(packet)!=-1)throw new AssertionError("Village NPC must have no animation; 0 starts dance");packet.readBoolean();packet.readBoolean();packet.readByte();packet.readUTF();if(packet.available()!=0)throw new AssertionError("NPC packet alignment");
   }packet.close();
  }
  if(maps!=1||npcs!=s.bots.size()||npcs==0)throw new AssertionError("Missing village map/NPCs: "+maps+"/"+npcs);
  System.out.println("VILLAGE_FULL map="+(live.Map==null?"null":live.Map.id)+" lua="+(live.l_room!=null)+" packets="+client.packets.size());
  if(live.l_room!=null&&live.l_room.t!=null)System.out.println("Lua alive="+live.l_room.t.isAlive());
  System.out.println("VILLAGE_LUA_LOADED");System.exit(0);
 }
}
