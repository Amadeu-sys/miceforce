package mfserver.net.packet.inbound;

import io.netty.buffer.ByteBufInputStream;
import mfserver.net.Packet;
import java.io.IOException;

public class SetLanguage extends Packet {
    public String code;
    @Override
    public void readData(ByteBufInputStream buf) throws IOException {
        code=buf.readUTF();
        if(buf.available()!=0)throw new IOException("Unexpected SetLanguage trailer");
    }
}
