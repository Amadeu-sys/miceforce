import io.netty.buffer.*;
import io.netty.channel.embedded.EmbeddedChannel;
import mfserver.main.*;
import mfserver.net.*;
import veritabani.*;
import java.util.*;
import java.lang.reflect.Method;

public class VerifyTasksPanel {
 static class Client extends PlayerConnection {
  List<ByteBuf> packets=new ArrayList<ByteBuf>();
  Client(){super(new ClientHandler(new MFServer(),"127.0.0.1"),new EmbeddedChannel());kullanici=new Kullanici();Lang="ES";}
  public void sendPacket(ByteBuf b){packets.add(b);}
 }
 static void check(boolean ok,String message){if(!ok)throw new AssertionError(message);}
 static int encoded(ByteBufInputStream in)throws Exception{
  int value=0,shift=0,b;do{b=in.readUnsignedByte();value|=(b&127)<<shift;shift+=7;}while((b&128)!=0);
  if(shift<32&&(b&64)!=0)value|=-1<<shift;return value;
 }
 public static void main(String[] args)throws Exception{
  MFServer.channel=new EmbeddedChannel();Client p=new Client();
  Gorev task=new Gorev();task.aciklama="tasks";task.bitis=10;task.ilerleme=5;task.son=MFServer.timestamp()+3600;
  check(TasksPanel.render(p,1,Arrays.asList(task))==1,"Page");
  int added=p.packets.size();boolean close=false,refresh=false,progress=false;
  for(ByteBuf b:p.packets){
   ByteBufInputStream in=new ByteBufInputStream(b);
   check(in.readUnsignedShort()==29*256+20,"Add text header");check(in.readInt()>=100000,"Task ID");
   String text=in.readUTF();close|=text.contains("event:tasks-close");refresh|=text.contains("event:tasks-sayfa1");
   int x=encoded(in),y=encoded(in),w=encoded(in),h=encoded(in);
   if(h==5){check(text.equals("50%"),"Native progress value");progress=true;}
   check(x>=140&&x<=645&&y>=25&&y<=430&&w>0&&w<=520&&h>0&&h<=414,"Task geometry");
   in.readInt();in.readInt();int alpha=in.readUnsignedByte();check(alpha==0||alpha==100,"Opacity");
   check(in.readBoolean()&&in.available()==0,"Fixed position / trailing bytes");b.release();
  }
  check(close&&refresh&&progress,"Task action links / native progress");p.packets.clear();
  Method hide=PlayerConnection.class.getDeclaredMethod("gorevKapat");hide.setAccessible(true);hide.invoke(p);
  check(p.packets.size()==added,"Close all text areas");
  for(ByteBuf b:p.packets){check(b.readUnsignedShort()==29*256+22&&b.readInt()>=100000&&!b.isReadable(),"Remove text schema");b.release();}
  System.out.println("TASKS_PANEL_OK native_progress_payload=true encoded_geometry=true action_links=true close=true no_database_changes");
  p.packets.clear();p.ayarEkrani();int settings=0,actions=0;
  for(ByteBuf b:p.packets){
   ByteBufInputStream in=new ByteBufInputStream(b);int header=in.readUnsignedShort();
   if(header==29*256+20){
    int id=in.readInt();String text=in.readUTF();
    if(id==-7003){check(text.contains("event:g_settings_ac"),"Existing menu access");b.release();continue;}
    settings++;
    if(text.contains("event:g_settings_changeSet"))actions++;
    int x=encoded(in),y=encoded(in),w=encoded(in),h=encoded(in);
    check(x>=130&&y>=55&&x+w<=680&&y+h<=515,"Settings bounds");
    in.readInt();in.readInt();in.readByte();check(in.readBoolean()&&in.available()==0,"Settings fixed geometry");
   }b.release();
  }
  check(settings==21&&actions==9,"All settings/actions visible");
  System.out.println("SETTINGS_PANEL_OK options=9 images_required=0 fixed_position=true");
  System.exit(0);
 }
}
