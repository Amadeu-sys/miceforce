package mfserver.net;
import io.netty.buffer.ByteBuf;
import io.netty.channel.ChannelHandlerContext;
import io.netty.handler.codec.MessageToByteEncoder;

class PacketEncoder extends MessageToByteEncoder<ByteBuf> {
 protected void encode(ChannelHandlerContext ctx,ByteBuf msg,ByteBuf out){
  int length=msg.readableBytes();
  do{int b=length&127;length>>>=7;out.writeByte(length==0?b:b|128);}while(length!=0);
  out.writeBytes(msg);
 }
}
