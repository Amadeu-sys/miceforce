package mfserver.komutlar;
import mfserver.main.HeadEmoticons;import mfserver.net.PlayerConnection;import java.io.IOException;
public class emoticon extends temel {
 public emoticon(){super("emoticon");}
 public void isle(PlayerConnection client,String[] args)throws IOException{HeadEmoticons.command(client,args);}
}
