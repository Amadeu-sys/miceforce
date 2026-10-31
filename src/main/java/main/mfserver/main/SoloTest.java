package mfserver.main;
import mfserver.net.PlayerConnection;
import java.util.*;import java.nio.file.*;
public final class SoloTest {
 public static final boolean ENABLED=load();
 private static boolean load(){Properties p=new Properties();try(java.io.InputStream in=Files.newInputStream(Paths.get("data/local-test.properties"))){p.load(in);return Boolean.parseBoolean(p.getProperty("soloStats","false"));}catch(Exception e){return false;}}
 public static boolean eligible(Room room){if(!ENABLED||room==null||room.playerCount()<1)return false;for(PlayerConnection p:room.clients.values())if(!p.hidden&&!"127.0.0.1".equals(p.ip)&&!"::1".equals(p.ip))return false;return true;}
 public static int statsCount(Room room,int actual){return eligible(room)?Math.max(actual,10):actual;}
 public static int recordFirsts(Room room,int actual){return eligible(room)?Math.max(actual,100001):actual;}
}
