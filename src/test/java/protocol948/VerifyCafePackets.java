import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import mfserver.main.*;
import mfserver.net.*;
import veritabani.*;
import java.util.*;
import java.util.concurrent.*;
import com.zaxxer.hikari.*;

/** Native cafe decoders, plus read-only checks against the existing SQL schema. */
public class VerifyCafePackets {
    static void check(boolean b, String message) { if (!b) throw new AssertionError(message); }
    static class Client extends PlayerConnection {
        final BlockingQueue<byte[]> packets = new LinkedBlockingQueue<>();
        Client(MFServer server) {
            super(new ClientHandler(server,"127.0.0.1"),new EmbeddedChannel());
            kullanici=new Kullanici(); kullanici.code=-2147483000; kullanici.isim="Cafetest";
        }
        public void sendPacket(ByteBuf data) {
            byte[] raw=new byte[data.readableBytes()];data.readBytes(raw);data.release();packets.add(raw);
        }
        public void sendPacket(ByteBufOutputStream data) { sendPacket(data.buffer()); }
    }
    static ByteBufInputStream read(ByteBufOutputStream data) { return new ByteBufInputStream(data.buffer(),true); }
    public static void main(String[] args) throws Exception {
        MFServer server=new MFServer(); MFServer.channel=new EmbeddedChannel();Client client=new Client(server);
        for (int cheese:new int[]{24999,25000}) for (int rank:new int[]{1,4}) for(boolean banned:new boolean[]{false,true}) {
            client.kullanici.peynir=cheese;client.kullanici.yetki=rank;client.kullanici.cafeBan=banned;
            boolean allowed=cheese>=25000&&!banned;
            ByteBufOutputStream out=Kafe.topicListPacket(client);
            for(int i=1;i<=2;i++) Kafe.writeTopic(out,i,"Tema á "+i,123+i,i,"Autor#0000",i);
            try(ByteBufInputStream in=read(out)) {
                check(in.readUnsignedShort()==7720&&in.readBoolean()==allowed&&in.readBoolean()==(rank>=4),"Topic list permissions");
                for(int i=1;i<=2;i++)check(in.readInt()==i&&in.readUTF().equals("Tema á "+i)&&in.readInt()==123+i&&in.readInt()==i&&in.readUTF().equals("Autor#0000")&&in.readInt()==i,"Topic row alignment");
                check(in.available()==0,"Topic trailing data");
            }
            out=Kafe.threadPacket(client,25,true,true);
            Kafe.writePost(out,1,7,12,"Autor#0000","Mensaje ñ",true,-12);
            Kafe.writePost(out,2,8,13,"Otro#0000","Respuesta",false,99999);
            try(ByteBufInputStream in=read(out)) {
                check(in.readUnsignedShort()==7721&&in.readBoolean()&&in.readInt()==25&&in.readBoolean()==(rank>=4)&&in.readBoolean()==allowed,"Thread header");
                for(int i=1;i<=2;i++) {
                    check(in.readInt()==i&&in.readInt()==6+i&&in.readInt()==11+i,"Post identity/time");
                    check(in.readUTF().equals(i==1?"Autor#0000":"Otro#0000")&&in.readUTF().equals(i==1?"Mensaje ñ":"Respuesta"),"Post text");
                    check(in.readBoolean()==(i==1)&&in.readShort()==(i==1?-12:32767)&&in.readUTF().isEmpty()&&in.readByte()==0,"Post vote/moderation fields");
                }
                check(in.available()==0,"Post trailing data");
            }
        }
        try(ByteBufInputStream in=read(Kafe.threadPacket(client,25,false))) {
            check(in.readUnsignedShort()==7721&&!in.readBoolean()&&in.available()==0,"Missing thread response");
        }
        client.kullanici.yetki=1;
        java.lang.reflect.Method handler=PlayerConnection.class.getDeclaredMethod("handlePacket",ByteBuf.class);handler.setAccessible(true);
        client.state=PlayerConnection.ConnectionState.LOGINED;
        for(int action:new int[]{0,1}) {
            ByteBuf request=Unpooled.buffer();request.writeByte(0).writeByte(149).writeByte(6).writeInt(25).writeByte(action);
            handler.invoke(client,request);
            check(!request.isReadable()&&client.channel.isActive(),"149,6 request decoding/permission guard");request.release();
        }
        client.kullanici.yetki=4;
        try(ByteBufInputStream in=read(Kafe.threadPacket(client,25,true,false))) {
            in.skipBytes(7);check(!in.readBoolean(),"Reviewed topic still offers pending moderation controls");
        }
        if(args.length>0) {
            HikariConfig config=new HikariConfig();config.setJdbcUrl("jdbc:mysql://127.0.0.1/game?useSSL=false");
            boolean rollbackTest=args[0].equals("--sql-rollback");
            config.setUsername("root");config.setPassword("");config.setReadOnly(!rollbackTest);config.setMaximumPoolSize(2);
            try(HikariDataSource data=new HikariDataSource(config)) {
                MFServer.DS=data;
                // An impossible community isolates this read from real users' topics.
                client.LangByte=-2147483000;
                Kafe.konular(client);byte[] raw=client.packets.poll(5,TimeUnit.SECONDS);
                check(raw!=null&&raw.length==4,"Read-only empty topic list query");
                Kafe.konuyu_ac(-2147483000,client);raw=client.packets.poll(5,TimeUnit.SECONDS);
                check(raw!=null&&raw.length==3&&raw[2]==0,"Read-only missing topic query");
                if(rollbackTest) {
                    try(java.sql.Connection connection=data.getConnection()) {
                        connection.setAutoCommit(false);
                        int id=0;
                        try {
                            id=Kafe.insertTopic(connection,client,"Prueba transaccional","Primer mensaje ñ");
                            check(id>0&&Kafe.insertReply(connection,client,id,"Respuesta"),"Topic/reply persistence");
                            try(java.sql.PreparedStatement query=connection.prepareStatement("select post_count,(select count(*) from cafe_post where thread_id=?) as actual from cafe_thread where id=?")) {
                                query.setInt(1,id);query.setInt(2,id);
                                try(java.sql.ResultSet rows=query.executeQuery()) {check(rows.next()&&rows.getInt(1)==2&&rows.getInt(2)==2,"Topic/post counters");}
                            }
                            client.LangByte++;
                            check(!Kafe.insertReply(connection,client,id,"Otra comunidad"),"Cross-community reply accepted");
                            client.LangByte--;
                            check(!Kafe.insertReply(connection,client,-2147483000,"Tema inexistente"),"Orphan reply accepted");
                            client.kullanici.yetki=1;
                            check(!Kafe.applyReview(connection,client,id,1),"Non-moderator could delete topic");
                            client.kullanici.yetki=4;
                            check(!Kafe.applyReview(connection,client,id,2),"Invalid moderation action accepted");
                            check(Kafe.applyReview(connection,client,id,0),"Keep action failed");
                            try(java.sql.PreparedStatement query=connection.prepareStatement("select moderated,moderated_by,post_count from cafe_thread where id=?")) {
                                query.setInt(1,id);try(java.sql.ResultSet rows=query.executeQuery()) {
                                    check(rows.next()&&rows.getBoolean(1)&&rows.getString(2).startsWith("Cafetest")&&rows.getInt(3)==2,"Keep action lost content or reviewer");
                                }
                            }
                            check(Kafe.applyReview(connection,client,id,1),"Delete action failed");
                            try(java.sql.PreparedStatement query=connection.prepareStatement("select count(*) from cafe_post where thread_id=?")) {
                                query.setInt(1,id);try(java.sql.ResultSet rows=query.executeQuery()) {check(rows.next()&&rows.getInt(1)==0,"Deleted topic kept its replies");}
                            }
                        } finally {connection.rollback();}
                        try(java.sql.PreparedStatement query=connection.prepareStatement("select count(*) from cafe_thread where id=?")) {
                            query.setInt(1,id);try(java.sql.ResultSet rows=query.executeQuery()) {check(rows.next()&&rows.getInt(1)==0,"Test topic remained after rollback");}
                        }
                    }
                }
            }
        }
        System.out.println("VerifyCafePackets OK: packet alignment, permissions, SQL queries and transactional topic/replies; no test content retained");
        System.exit(0);
    }
}
