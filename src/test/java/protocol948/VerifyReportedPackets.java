import mfserver.main.*;
import mfserver.net.*;
import mfserver.data_out.Shaman;
import mfserver.util.Etkinlik;
import veritabani.*;
import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import java.lang.reflect.Method;
import java.util.*;

/** Decodes the reported responses with the field order of the current SWF. */
public class VerifyReportedPackets {
    static void check(boolean value, String message) { if (!value) throw new AssertionError(message); }
    static ByteBufInputStream read(ByteBuf packet) { return new ByteBufInputStream(packet, true); }
    static class Client extends PlayerConnection {
        final List<byte[]> packets = new ArrayList<>();
        Client(MFServer server) {
            super(new ClientHandler(server, "127.0.0.1"), new EmbeddedChannel());
            kullanici = new Kullanici(); kullanici.code = 5; kullanici.isim = "Packettest";
            state = ConnectionState.LOGINED;
        }
        public void sendPacket(ByteBuf packet) {
            byte[] raw = new byte[packet.readableBytes()]; packet.readBytes(raw);
            packet.release(); packets.add(raw);
        }
    }
    public static void main(String[] args) throws Exception {
        MFServer server = new MFServer(); MFServer.channel = new EmbeddedChannel();
        try (ByteBufInputStream in = read(MFServer.pack_old(14, 4, new Object[0]))) {
            check(in.readUnsignedShort() == 257 && in.readUnsignedShort() == 2, "Vote reset envelope");
            check(in.readUnsignedShort() == 3588 && in.available() == 0, "Vote reset function");
        }
        try (ByteBufInputStream in = read(PlayerConnection.packPromotionConfiguration(22, 80, 10, 175))) {
            check(in.readUnsignedShort() == 7171, "Promotion identifier");
            check(in.readShort() == 22 && in.readShort() == 80 && in.readByte() == 10 && in.readShort() == 175 && in.available() == 0, "Shop configuration alignment");
        }
        for (String message : new String[]{"", "Prueba áé"}) {
            try (ByteBufInputStream in = read(PlayerConnection.packGiftConfiguration(true, message))) {
                check(in.readUnsignedShort() == 7181 && in.readBoolean() && in.readUTF().equals(message) && in.available() == 0, "Gift configuration alignment");
            }
        }
        Client player = new Client(server); player.kullanici.seviye.seviye = 200; player.kullanici.ikon = 450;
        for (boolean disabled : new boolean[]{true, false}) {
            try (ByteBufInputStream in = read(Shaman.assignment(player, 2, disabled))) {
                check(in.readUnsignedShort() == 2060 && in.readInt() == 5 && in.readByte() == 2, "Assignment identity/mode");
                check(in.readShort() == 200 && in.readUnsignedShort() == 450 && in.readBoolean() == disabled && in.readInt() == 0 && in.available() == 0, "Assignment fields");
            }
            try (ByteBufInputStream in = read(Shaman.transformation(player, 2, disabled))) {
                check(in.readUnsignedShort() == 2069 && in.readInt() == 5 && in.readByte() == 2, "Transformation identity/mode");
                check(in.readUnsignedByte() == 200 && in.readUnsignedShort() == 450 && in.readBoolean() == disabled && in.available() == 0, "Transformation fields");
            }
        }
        Room vampireRoom = new Room(server, "es-vampiretest");
        Client vampire = new Client(server), witness = new Client(server);
        vampire.kullanici.isim = "Vampire"; witness.kullanici.isim = "Witness"; witness.kullanici.code = 6;
        vampireRoom.clients.put("Vampire", vampire); vampireRoom.clients.put("Witness", witness);
        vampireRoom.clients_p.put(5, vampire); vampireRoom.clients_p.put(6, witness);
        vampireRoom.setVampirePlayer("Vampire"); vampireRoom.setVampirePlayer(6);
        check(vampire.isVampire && witness.isVampire, "Vampire server state");
        for (Client recipient : new Client[]{vampire, witness}) {
            check(recipient.packets.size() == 2, "Vampire transformation broadcast missing");
            for (int i = 0; i < 2; i++) try (ByteBufInputStream in = read(Unpooled.wrappedBuffer(recipient.packets.get(i)))) {
                check(in.readUnsignedShort() == 2114 && in.readInt() == 5 + i, "Vampire identity");
                check(in.readBoolean() && in.readBoolean() && in.available() == 0, "Vampire flags/trailing data");
            }
        }
        for (int count = 0; count <= 5; count++) {
            Room links = new Room(server, "es-linktest" + count); List<Client> clients = new ArrayList<>();
            for (int i = 0; i < count; i++) {
                Client p = new Client(server); p.kullanici.code = 100 + i; p.kullanici.isim = "Link" + i;
                clients.add(p); links.clients.put(p.kullanici.isim, p);
            }
            links.linkAllMice();
            for (Client recipient : clients) {
                check(recipient.packets.size() == count / 2, "Unexpected mouse link count");
                Set<Integer> paired = new HashSet<>();
                for (byte[] raw : recipient.packets) try (ByteBufInputStream in = read(Unpooled.wrappedBuffer(raw))) {
                    check(in.readUnsignedShort() == 1328 && in.readBoolean(), "Mouse link header");
                    int first = in.readInt(), second = in.readInt();
                    check(first != second && first >= 100 && first < 100 + count && second >= 100 && second < 100 + count, "Invalid mouse pair");
                    check(paired.add(first) && paired.add(second) && in.available() == 0, "Incomplete/duplicate mouse pair");
                }
            }
        }
        server.clients.put("Packettest", player);
        Etkinlik event = new Etkinlik(); event.id = 123; event.tarih = 1700000000;
        event.rozetler.put(448, 100000); event.kalintilar.add(800);
        MFServer.etkinlikler.clear(); MFServer.etkinlikler.add(event);
        player.etkinlikPuan.put(event, 90000); player.kullanici.rozetler.add(448);
        player.kullanici.esyalar.put("800", new Nesne(80000, false));
        Method handler = PlayerConnection.class.getDeclaredMethod("handlePacket", ByteBuf.class); handler.setAccessible(true);
        ByteBuf request = Unpooled.buffer(); ByteBufOutputStream out = new ByteBufOutputStream(request);
        out.writeByte(0); out.writeByte(8); out.writeByte(70); out.writeUTF("Packettest");
        handler.invoke(player, request); check(!request.isReadable() && player.channel.isActive(), "Adventure request failed"); request.release();
        check(!player.packets.isEmpty(), "Adventure response missing");
        try (ByteBufInputStream in = read(Unpooled.wrappedBuffer(player.packets.get(player.packets.size()-1)))) {
            check(in.readUnsignedShort() == 2118 && in.readUTF().equals("Packettest"), "Adventure identity");
            in.readUTF(); in.readInt(); in.readShort(); in.readShort();
            check(in.readUnsignedShort() == 1 && in.readUnsignedShort() == 13 && in.readUnsignedByte() == 1 && in.readUnsignedShort() == 123, "Adventure event");
            check(in.readInt() == 1700000000 && in.readInt() == 90000 && !in.readBoolean(), "Adventure score width");
            check(in.readByte() == 1 && in.readByte() == 2 && !in.readBoolean() && in.readShort() == 448 && in.readInt() == 100000 && in.readBoolean() && in.readByte() == 0, "Adventure reward width/criterion");
            check(in.readByte() == 1 && in.readByte() == 1 && !in.readBoolean() && in.readShort() == 800 && in.readInt() == 80000 && in.available() == 0, "Adventure inventory width");
        }
        System.out.println("VerifyReportedPackets OK: vote, promotion, gifts, shaman, vampires, mouse links and adventures; no database writes");
        System.exit(0);
    }
}
