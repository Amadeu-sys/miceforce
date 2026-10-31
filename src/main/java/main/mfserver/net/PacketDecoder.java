package mfserver.net;
import io.netty.buffer.ByteBuf;
import io.netty.channel.ChannelHandlerContext;
import io.netty.handler.codec.ByteToMessageDecoder;
import io.netty.handler.codec.CorruptedFrameException;
import java.util.List;

class PacketDecoder extends ByteToMessageDecoder {
 protected void decode(ChannelHandlerContext ctx,ByteBuf in,List<Object> out)throws Exception {
  if(!in.isReadable())return;
  int start=in.readerIndex();
  if(in.getUnsignedByte(start)==60){
   byte[] policy="<policy-file-request/>\0".getBytes("US-ASCII");
   int compare=Math.min(in.readableBytes(),policy.length);
   boolean matches=true;
   for(int i=0;i<compare;i++)if(in.getByte(start+i)!=policy[i]){matches=false;break;}
   if(matches){if(in.readableBytes()<policy.length)return;out.add(in.readRetainedSlice(policy.length));return;}
  }
  int length=0;
  for(int shift=0;shift<28;shift+=7){
   if(!in.isReadable()){in.readerIndex(start);return;}
   int b=in.readUnsignedByte();length|=(b&127)<<shift;
   if((b&128)==0){
    if(length<2||length>1048576)throw new CorruptedFrameException("Invalid 680 packet length");
    int total=length+1; // Counter is outside the length reported by the client.
    if(in.readableBytes()<total){in.readerIndex(start);return;}
    out.add(in.readRetainedSlice(total));return;
   }
  }
  throw new CorruptedFrameException("Invalid 680 length prefix");
 }
}
