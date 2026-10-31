import mfserver.main.MFServer;
import mfserver.net.ClientHandler;
import mfserver.net.PlayerConnection;
import mfserver.data_out.login_1;
import veritabani.Kullanici;
import io.netty.buffer.ByteBuf;
import io.netty.buffer.ByteBufInputStream;
import io.netty.channel.embedded.EmbeddedChannel;
import io.netty.buffer.Unpooled;
import io.netty.buffer.ByteBufOutputStream;
import mfserver.net.Packet;
import mfserver.net.packet.inbound.Login;
import mfserver.net.packet.inbound.ConnectionInfo;

public class VerifyIdentification948 {
    static class Client extends PlayerConnection {
        java.util.List<ByteBuf> replies = new java.util.ArrayList<ByteBuf>();
        Client(ClientHandler handler){super(handler,new EmbeddedChannel());}
        public void sendPacket(ByteBuf packet){replies.add(packet);}
        public void sendPacket(ByteBufOutputStream packet){replies.add(packet.buffer());}
    }
    public static void main(String[] args) throws Exception {
        MFServer server = new MFServer();
        MFServer.channel = new EmbeddedChannel();
        EmbeddedChannel channel = new EmbeddedChannel();
        PlayerConnection player = new PlayerConnection(new ClientHandler(server, "127.0.0.1"), channel);
        player.kullanici = new Kullanici();
        player.kullanici.code = 123;
        player.kullanici.isim = "ProtocolTest";
        player.kullanici.tag = "0000";
        player.kullanici.yetki = 1;
        ByteBuf packet = new login_1(player).data();
        try {
            ByteBufInputStream in = new ByteBufInputStream(packet);
            if (in.readUnsignedShort() != 26 * 256 + 2 || in.readInt() != 123) throw new AssertionError("Identification header");
            in.readUTF(); in.readInt(); in.readUnsignedByte(); in.readInt();
            if (!in.readBoolean()) throw new AssertionError("Registered account marked as guest: profile and account menus disabled");
            int permissions = in.readUnsignedByte();
            for (int i = 0; i < permissions; i++) in.readUnsignedByte();
            in.readBoolean();
            if (in.readUnsignedShort() != 255 || in.readUnsignedShort() != 1) throw new AssertionError("Identification trailer");
            in.readUTF(); in.readUTF();
            if (in.available() != 0) throw new AssertionError("Unread identification bytes");
        } finally { packet.release(); channel.finishAndReleaseAll(); }
        ByteBuf credentials = Unpooled.buffer();
        ByteBufOutputStream out = new ByteBufOutputStream(credentials);
        out.writeUTF("ProtocolTest");out.writeByte(46);out.writeUTF("synthetic-password");out.writeUTF("http://127.0.0.1:8081/client.swf");out.writeUTF("racing2");
        out.writeInt(Packet.CHALLENGE ^ Packet.AUTH_MASK);out.writeShort(18);out.writeByte(0);out.writeUTF("");
        Login login = new Login();login.readData(new ByteBufInputStream(credentials));
        if(!login.validProof()||!login.room.equals("racing2")||credentials.readableBytes()!=0)throw new AssertionError("Native login reader");
        login.proof=0;if(login.validProof())throw new AssertionError("Invalid authentication proof accepted");credentials.release();
        ClientHandler handler = new ClientHandler(server,"127.0.0.1");handler.ip="127.0.0.1";
        Client client = new Client(handler);MFServer.IP_STATS.put("127.0.0.1",false);
        MFServer.tersLangs=new java.util.HashMap<String,Integer>();MFServer.tersLangs.put("ES",1);
        ByteBuf greeting=Unpooled.buffer();out=new ByteBufOutputStream(greeting);
        out.writeByte(3);out.writeByte(28);out.writeByte(1);out.writeShort(Packet.VERSION);
        out.writeUTF("desktop");out.writeUTF("WKLUx");out.writeUTF("synthetic-agent");out.writeUTF("");
        out.writeInt(0);out.writeUTF("");out.writeUTF("");out.writeUTF("");out.writeInt(800);out.writeInt(600);out.writeUTF("L=ES");
        ConnectionInfo info=new ConnectionInfo();info.readData(new ByteBufInputStream(greeting.slice(3,greeting.readableBytes()-3)));
        if(info.version!=Packet.VERSION||!info.key.equals("WKLUx"))throw new AssertionError("Native greeting reader");
        java.lang.reflect.Method dispatch=PlayerConnection.class.getDeclaredMethod("handlePacket",ByteBuf.class);dispatch.setAccessible(true);dispatch.invoke(client,greeting);
        if(client.state!=PlayerConnection.ConnectionState.VERIFIED||client.incID!=3||greeting.readableBytes()!=0)throw new AssertionError("Native greeting dispatch");
        greeting.release();for(ByteBuf reply:client.replies)reply.release();client.replies.clear();
        ByteBuf rejected=Unpooled.buffer();out=new ByteBufOutputStream(rejected);
        out.writeByte(4);out.writeByte(26);out.writeByte(8);out.writeUTF("ProtocolTest");out.writeByte(46);out.writeUTF("synthetic-password");out.writeUTF("");out.writeUTF("1");out.writeInt(0);out.writeShort(18);out.writeByte(0);out.writeUTF("");
        dispatch.invoke(client,rejected);rejected.release();
        if(client.replies.size()!=1||client.replies.get(0).getUnsignedShort(0)!=26*256+12)throw new AssertionError("Native invalid proof rejection");
        for(ByteBuf reply:client.replies)reply.release();
        System.out.println("IDENTIFICATION948_OK registered_account=true unread=0");
        System.exit(0);
    }
}
