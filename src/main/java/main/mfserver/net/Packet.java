/**
 * This file is part of Ogar.
 * <p>
 * Ogar is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 * <p>
 * Ogar is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 * <p>
 * You should have received a copy of the GNU General Public License
 * along with Ogar.  If not, see <http://www.gnu.org/licenses/>.
 */
package mfserver.net;

import io.netty.buffer.ByteBuf;
import io.netty.buffer.ByteBufInputStream;

import java.io.IOException;
import io.netty.buffer.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;

public abstract class Packet {

    /**
     * Writes packet data, excluding the packet ID, to the specified buffer.
     * <p>
     *
     * @param buf
     */

    /**
     * Reads packet data, excluding the packet ID, from the specified buffer.
     * <p>
     *
     * @param buf
     */
    public ByteBuf BUF;

    public abstract void readData(ByteBufInputStream buf) throws IOException;

    public void readData_orj(ByteBuf buf) throws IOException {
        BUF = buf;
        readData(new ByteBufInputStream(buf));

    }

    public void done() {
        if (this.BUF != null) {
            BUF.release();
        }
    }

    public static final int VERSION = 948;
    public static final int AUTH_MASK = (int)2690890412L;
    public static final int CHALLENGE = 1263098933;
    private static final int[] MSG_KEYS={141,244,19,155,130,6,6,141,106,142,150,207,203,43,210,252,190,192,1,221};
    // Client 1.948 invocation keys, verified against placements from separate sessions.
    // Identification derives its key at an earlier initialization stage and cannot be reused here.
    private static final int[] INVOCATION_KEYS={-231966322,-559061248,1004968678,-1017381};
    public static boolean usesMsgCipher(int c,int cc) {
        return (c==26&&cc==7)||(c==149&&cc==26)||(c==29&&cc==2)||(c==6&&(cc==6||cc==10||cc==26))||(c==60&&cc==3);
    }
    /** Copies one complete frame; counter and packet identifiers stay unmodified. */
    public static ByteBuf decryptMsg(ByteBuf original) {
        int at=original.readerIndex();
        ByteBuf decoded=original.copy();
        int counter=original.getUnsignedByte(at);
        for(int i=3;i<decoded.writerIndex();i++)
            decoded.setByte(i,decoded.getUnsignedByte(i)^MSG_KEYS[(counter+i-3)%20]);
        return decoded;
    }

    /** The client's invocation body uses XXTEA, independently of the msg stream. */
    public static ByteBuf decryptInvocation(ByteBuf original) throws IOException {
        int at = original.readerIndex();
        if (original.readableBytes() < 13) throw new IOException("Truncated invocation envelope");
        int count = original.getUnsignedShort(at + 3);
        if (count < 2 || count > 128 || original.readableBytes() != 5 + count * 4)
            throw new IOException("Invalid invocation block count");
        int[] keys = INVOCATION_KEYS;
        int[] words = new int[count];
        for (int i=0;i<count;i++) words[i]=original.getInt(at+5+i*4);
        int delta=0x9e3779b9, rounds=6+52/count, sum=rounds*delta, y=words[0];
        for (int r=0;r<rounds;r++) {
            int e=(sum >>> 2)&3;
            for (int p=count-1;p>=0;p--) {
                int z=words[(p+count-1)%count];
                int mix=((z>>>5 ^ y<<2)+(y>>>3 ^ z<<4)) ^ ((sum ^ y)+(keys[(p&3)^e] ^ z));
                y=words[p]-=mix;
            }
            sum-=delta;
        }
        ByteBuf result=Unpooled.buffer(3+count*4);
        result.writeBytes(original,at,3);
        for (int word:words) result.writeInt(word);
        return result;
    }
    public static synchronized void trace(String direction, ByteBuf b, int offset) {
        if (b.readableBytes() < offset + 2) return;
        int start = b.readerIndex() + offset;
        String line = java.time.Instant.now() + " " + direction + " packet="
            + b.getUnsignedByte(start) + "," + b.getUnsignedByte(start + 1)
            + " bytes=" + b.readableBytes() + "\n";
        try {
            Files.write(Paths.get("logs/protocol948.log"), line.getBytes(StandardCharsets.UTF_8),
                StandardOpenOption.CREATE, StandardOpenOption.APPEND);
        } catch (IOException e) { throw new IllegalStateException("Cannot write protocol log", e); }
    }

 public static void writeEncoded(ByteBufOutputStream out,int value)throws IOException{
  while(true){int part=value&127;value>>=7;boolean done=(value==0&&(part&64)==0)||(value==-1&&(part&64)!=0);out.writeByte(part|(done?0:128));if(done)return;}
 }
 public static int readEncoded(ByteBufInputStream in)throws java.io.IOException{
  long result=0;int shift=0,value;
  do{if(shift>=35)throw new java.io.IOException("Oversized encoded integer");value=in.readUnsignedByte();result|=(long)(value&127)<<shift;shift+=7;}while((value&128)!=0);
  if((value&64)!=0)result|=(-1L)<<shift;
  if(result<Integer.MIN_VALUE||result>Integer.MAX_VALUE)throw new java.io.IOException("Encoded integer overflow");
  return (int)result;
 }
}
