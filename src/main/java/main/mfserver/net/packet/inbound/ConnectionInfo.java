package mfserver.net.packet.inbound;

import io.netty.buffer.ByteBufInputStream;
import mfserver.net.Packet;
import java.io.IOException;

public class ConnectionInfo extends Packet {
    public String key, clientType, userAgent, query; public int version;
    @Override
    public void readData(ByteBufInputStream buf) throws IOException {
        version=buf.readUnsignedShort();clientType=buf.readUTF();key=buf.readUTF();userAgent=buf.readUTF();
        buf.readUTF();buf.readInt();buf.readUTF();buf.readUTF();buf.readUTF();buf.readInt();buf.readInt();query=buf.readUTF();
        if(buf.available()!=0)throw new IOException("Unexpected ConnectionInfo trailer");
    }
}
