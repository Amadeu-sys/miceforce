package mfserver.net.packet.inbound;

import io.netty.buffer.ByteBufInputStream;
import mfserver.net.Packet;
import java.io.IOException;

public class Login extends Packet {
    public String name,password,url,room; public int marker,proof,protocol;
    public boolean validProof(){return marker==46&&protocol==18&&proof==(Packet.CHALLENGE^Packet.AUTH_MASK);}
    @Override
    public void readData(ByteBufInputStream buf) throws IOException {
        name=buf.readUTF();marker=buf.readUnsignedByte();password=buf.readUTF();url=buf.readUTF();room=buf.readUTF();proof=buf.readInt();protocol=buf.readUnsignedShort();buf.readUnsignedByte();buf.readUTF();
        if(buf.available()!=0)throw new IOException("Unexpected Login trailer");
    }
}
