package mfserver.util;

import mfserver.main.MFServer;
import org.bson.Document;
import veritabani.Kullanici;
import veritabani.SRC;

import java.io.*;
import java.util.ArrayList;

import static com.mongodb.client.model.Filters.eq;
import static com.mongodb.client.model.Projections.include;

public class DelikVerisi {
    public static io.netty.buffer.ByteBuf movementPacket(int code, byte[] frame) throws IOException {
        DataInputStream in = new DataInputStream(new ByteArrayInputStream(frame));
        io.netty.buffer.ByteBufOutputStream out = new io.netty.buffer.ByteBufOutputStream(io.netty.buffer.Unpooled.buffer());
        out.writeByte(144);out.writeByte(48);mfserver.net.Packet.writeEncoded(out,code);
        out.writeBoolean(in.readBoolean());out.writeBoolean(in.readBoolean());
        in.readShort();mfserver.net.Packet.writeEncoded(out,in.readShort());
        in.readShort();mfserver.net.Packet.writeEncoded(out,in.readShort());
        mfserver.net.Packet.writeEncoded(out,in.readShort());mfserver.net.Packet.writeEncoded(out,in.readShort());
        mfserver.net.Packet.writeEncoded(out,0);mfserver.net.Packet.writeEncoded(out,40);
        out.writeBoolean(in.readBoolean());mfserver.net.Packet.writeEncoded(out,in.readShort());mfserver.net.Packet.writeEncoded(out,0);
        return out.buffer();
    }

    public long start;
    public long pey;
    public long delik;
    public boolean ayna;
    public ArrayList<byte[]> arrs=new ArrayList<>();
    public ArrayList<Long> vakitler=new ArrayList<>();
    public ArrayList<Long> pingler=new ArrayList<>();
    public double fp = 10.0 / 3.0;
    public int harita;
    public int code;
    public boolean isAyna;
    public Long hId;
    public String ad;

    public DelikVerisi(int harita,Long hId,String ad) {
        this.harita = harita;
        this.hId = hId;
        this.ad=ad;
    }
    public static void parse(Long hid, SRC<DelikVerisi> cb) {
        MFServer.executor.execute(() -> {
            DelikVerisi result = null;
            try {
                Document record = MFServer.colHoleLog.find(eq("_id", hid)).first();
                if (record != null) {
                    Number player = (Number) record.get("code");
                    Number map = (Number) record.get("map");
                    Kullanici account = MFServer.colKullanici.find(eq("_id", player.intValue())).projection(include("isim")).first();
                    DelikVerisi replay = new DelikVerisi(map.intValue(), hid, account == null ? "Tengri" : account.isim);
                    replay.parse(record.get("data", org.bson.types.Binary.class).getData());
                    result = replay;
                }
            } catch (Exception error) {
                MFServer.log.warning("Invalid Tengri recording " + hid + ": " + error.getMessage());
            }
            cb.onResult(result);
        });
    }

    public void parse(byte[] st) throws IOException {
        if (st == null || st.length < 44 || st.length > 8 * 1024 * 1024)
            throw new IOException("Invalid recording size");
        int payload = st.length - 25;
        if (payload % 27 != 0 && payload % 19 != 0)
            throw new IOException("Truncated recording frame");
        arrs.clear();vakitler.clear();pingler.clear();
        ByteArrayInputStream arr = new ByteArrayInputStream(st);
        boolean hasping=(arr.available()-25)%27==0;
        DataInputStream data = new DataInputStream(arr);
        start=data.readLong();
        pey=data.readLong()-start;
        delik=data.readLong()-start;
        if (start <= 0 || delik < 0 || delik > 7200000L || pey > delik)
            throw new IOException("Invalid recording timestamps");
        this.isAyna=data.readBoolean();
        ayna = isAyna;
        while (arr.available()>0){
            ByteArrayOutputStream bot = new ByteArrayOutputStream();
            DataOutputStream dot=new DataOutputStream(bot);
            Number x=data.readShort()*fp;
            Number y=data.readShort()*fp;
            int vx=data.readShort();
            int vy=data.readShort();
            boolean direct1=data.readBoolean();
            boolean direct2=data.readBoolean();
            boolean jump=data.readBoolean();
            long vakit=data.readLong();
            long ping=0;
            if(hasping)ping=data.readLong();
            long elapsed = vakit - start;
            if (elapsed < 0 || elapsed > 7200000L || (!vakitler.isEmpty() && elapsed < vakitler.get(vakitler.size()-1)))
                throw new IOException("Unordered recording frames");
            dot.writeBoolean(direct1);
            dot.writeBoolean(direct2);
            dot.writeShort(0);
            dot.writeShort(x.intValue());
            dot.writeShort(0);
            dot.writeShort(y.intValue());
            dot.writeShort(vx);
            dot.writeShort(vy);
            dot.writeBoolean(jump);
            dot.writeShort(0);
            vakitler.add(elapsed);
            pingler.add(ping);
            arrs.add(bot.toByteArray());
        }
    }
}
