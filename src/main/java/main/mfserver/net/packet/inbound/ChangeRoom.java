package mfserver.net.packet.inbound;

import io.netty.buffer.ByteBufInputStream;
import mfserver.net.Packet;
import java.io.IOException;

public class ChangeRoom extends Packet {
    public String community,name;
    public byte[] options;
    @Override
    public void readData(ByteBufInputStream buf) throws IOException {
        community=buf.readUTF();name=buf.readUTF();
        // Room creation and room-list entries can append optional settings.
        // Keep them separate from the destination; joining does not require them.
        options=new byte[buf.available()];
        buf.readFully(options);
    }
}
