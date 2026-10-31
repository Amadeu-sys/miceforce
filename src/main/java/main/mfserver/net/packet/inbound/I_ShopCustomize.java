package mfserver.net.packet.inbound;

import io.netty.buffer.ByteBufInputStream;
import mfserver.net.Packet;
import java.io.IOException;

public class I_ShopCustomize extends Packet {
    public int item; public java.util.ArrayList<Integer> colors;
    @Override
    public void readData(ByteBufInputStream buf) throws IOException {
        item=buf.readInt();int count=buf.readUnsignedByte();
        if(count>32||buf.available()!=count*4)throw new IOException("Invalid customization colors");
        colors=new java.util.ArrayList<Integer>();for(int i=0;i<count;i++)colors.add(buf.readInt());
        if(buf.available()!=0)throw new IOException("Unexpected I_ShopCustomize trailer");
    }
}
