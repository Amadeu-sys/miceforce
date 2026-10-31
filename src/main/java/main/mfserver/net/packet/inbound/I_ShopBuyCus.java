package mfserver.net.packet.inbound;

import io.netty.buffer.ByteBufInputStream;
import mfserver.net.Packet;
import java.io.IOException;

public class I_ShopBuyCus extends Packet {
    public int item; public boolean withfra;
    @Override
    public void readData(ByteBufInputStream buf) throws IOException {
        item=buf.readInt();withfra=buf.readBoolean();
        if(buf.available()!=0)throw new IOException("Unexpected I_ShopBuyCus trailer");
    }
}
