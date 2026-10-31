import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import mfserver.main.*;
import mfserver.net.*;
import veritabani.*;
import java.util.*;
import java.lang.reflect.*;

public class VerifyShamanObjects {
    static void check(boolean value,String message){if(!value)throw new AssertionError(message);}
    static byte[] hex(String value){byte[] out=new byte[value.length()/2];for(int i=0;i<out.length;i++)out[i]=(byte)Integer.parseInt(value.substring(2*i,2*i+2),16);return out;}
    static class Client extends PlayerConnection {
        final List<byte[]> packets=new ArrayList<>();
        Client(MFServer server,int code){super(new ClientHandler(server,"127.0.0.1"),new EmbeddedChannel());kullanici=new Kullanici();kullanici.code=code;kullanici.isim="Objecttest"+code;state=ConnectionState.LOGINED;}
        public void sendPacket(ByteBuf data){byte[] raw=new byte[data.readableBytes()];data.readBytes(raw);data.release();packets.add(raw);}
    }
    static ByteBufInputStream packet(byte[] raw){return new ByteBufInputStream(Unpooled.wrappedBuffer(raw),true);}
    public static void main(String[] args)throws Exception {
        // Real client captures across separate sessions, including nonzero skin/flags.
        String[][] captures={
            {"1605140004456f891e132e9c9cc518fcd36ac24234","32002abd059701000000010101000000"},
            {"3c0514000426d6295ae0f69cdd8790a3a3f62326a1","32002a8906a701000000010101000000"},
            {"4f051400048ee152cea26c1501e1d32ba84f42c389","3c002aa1018601000000010101000000"}
        };
        for(String[] capture:captures){
            ByteBuf frame=Unpooled.wrappedBuffer(hex(capture[0])),body=Packet.decryptInvocation(frame);
            byte[] result=new byte[body.readableBytes()-3];body.skipBytes(3);body.readBytes(result);
            check(Arrays.equals(result,hex(capture[1])),"Real client invocation failed");body.release();frame.release();
        }
        // Independent encrypted fixture for a controlled round and coordinates.
        byte[] wire=hex("0905140004271c04ed92963eefb226929d4f46560e");
        ByteBuf original=Unpooled.wrappedBuffer(wire);ByteBuf plain=Packet.decryptInvocation(original);
        byte[] decoded=new byte[plain.readableBytes()];plain.readBytes(decoded);plain.release();
        check(Arrays.equals(Arrays.copyOfRange(decoded,3,decoded.length),hex("07c8012ac801ac020000000000000000")),"Invocation cipher vector");
        check(original.readerIndex()==0&&original.readableBytes()==wire.length,"Cipher modified original frame");original.release();
        MFServer server=new MFServer();MFServer.channel=new EmbeddedChannel();Room room=new Room(server,"es-objecttest");room.Round=7;
        Client shaman=new Client(server,1),observer=new Client(server,2);shaman.room=room;observer.room=room;shaman.isShaman=true;
        room.clients.put(shaman.kullanici.isim,shaman);room.clients.put(observer.kullanici.isim,observer);room.allShamanSkills.put("13",1);room.allShamanSkills.put("10",1);
        Method handle=PlayerConnection.class.getDeclaredMethod("handle",ByteBuf.class);handle.setAccessible(true);
        original=Unpooled.wrappedBuffer(wire);handle.invoke(shaman,original);original.release();
        check(shaman.channel.isActive()&&shaman.packets.size()==1,"Spring was not sent to its shaman");
        try(ByteBufInputStream in=packet(shaman.packets.get(0))){check(in.readUnsignedShort()==1294,"Spring packet identifier");for(int value:new int[]{200,300,3,0,0})check(Packet.readEncoded(in)==value,"Spring fields");check(in.readBoolean()&&in.available()==0,"Spring trailer");}
        byte[] relay=observer.packets.get(observer.packets.size()-1);
        try(ByteBufInputStream in=packet(relay)){check(in.readUnsignedShort()==1300&&in.readInt()==200,"Placement relay ID");for(int value:new int[]{42,200,300,0,0,0})check(Packet.readEncoded(in)==value,"Placement relay fields");check(!in.readBoolean()&&in.readByte()==0&&in.readByte()==0&&in.available()==0,"Placement relay flags/colors");}
        Method direct=PlayerConnection.class.getDeclaredMethod("handlePacket",ByteBuf.class);direct.setAccessible(true);
        byte[] speed=decoded.clone();speed[6]=43;
        original=Unpooled.wrappedBuffer(speed);direct.invoke(shaman,original);original.release();
        try(ByteBufInputStream in=packet(shaman.packets.get(1))){in.readShort();Packet.readEncoded(in);Packet.readEncoded(in);check(Packet.readEncoded(in)==1,"Speed skill object missing");}
        int sent=shaman.packets.size()+observer.packets.size();
        for(int denied=0;denied<3;denied++){
            byte[] rejected=decoded.clone();shaman.isShaman=denied!=0;shaman.isDead=denied==1;if(denied==2)rejected[3]=8;
            original=Unpooled.wrappedBuffer(rejected);direct.invoke(shaman,original);original.release();
            check(shaman.packets.size()+observer.packets.size()==sent,"Rejected placement produced effects");
        }
        room.Round=60;shaman.isShaman=true;shaman.isDead=false;
        int before=shaman.packets.size();original=Unpooled.wrappedBuffer(hex(captures[2][0]));handle.invoke(shaman,original);original.release();
        check(shaman.packets.size()==before+1,"Real spring invocation was discarded");
        try(ByteBufInputStream in=packet(shaman.packets.get(before))){
            check(in.readUnsignedShort()==1294,"Real spring effect identifier");
            for(int value:new int[]{161,134,3,0,0})check(Packet.readEncoded(in)==value,"Real spring coordinates/type");
            check(in.readBoolean()&&in.available()==0,"Real spring trailer");
        }
        try(ByteBufInputStream in=new ByteBufInputStream(Room.packShamanObject(500,6,-120,450,90,-2,3,false,true,Arrays.asList(0x123456,0xabcdef)),true)){
            check(in.readUnsignedShort()==1300&&in.readInt()==500,"Server object ID");for(int value:new int[]{6,-120,450,9000,-200,300})check(Packet.readEncoded(in)==value,"Server object precision");
            check(!in.readBoolean()&&in.readByte()==1&&in.readByte()==2&&in.readInt()==0x123456&&in.readInt()==0xabcdef&&in.available()==0,"Server object flags/customization");
        }
        original=Unpooled.wrappedBuffer(new byte[]{0,5,20,0,3,0,0,0,0,0,0,0,0});
        try{Packet.decryptInvocation(original);throw new AssertionError("Invalid block count accepted");}catch(java.io.IOException expected){}finally{original.release();}
        System.out.println("VerifyShamanObjects OK: encrypted invocation, spring/speed, relay, Lua/server format, permissions and stale rounds");System.exit(0);
    }
}
