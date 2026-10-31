package mfserver.net.packet.inbound;

import io.netty.buffer.ByteBufInputStream;
import mfserver.net.Packet;
import java.io.IOException;

public class I_GetCheese extends Packet {
    public int round,cheeseX,cheeseY,playerX,distance;
    @Override
    public void readData(ByteBufInputStream buf) throws IOException {
        round=buf.readInt();cheeseX=buf.readShort();cheeseY=buf.readShort();playerX=buf.readShort();distance=buf.readShort();
        if(buf.available()!=0)throw new IOException("Unexpected I_GetCheese trailer");
    }
}
