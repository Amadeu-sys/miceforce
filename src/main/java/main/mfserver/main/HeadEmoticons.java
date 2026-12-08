package mfserver.main;
import com.google.gson.*;import io.netty.buffer.*;import mfserver.net.PlayerConnection;import org.bson.Document;
import java.io.*;import java.nio.charset.StandardCharsets;import java.nio.file.*;import java.util.*;
public final class HeadEmoticons {
 public static final class Entry {public int number,id,x,y,width,height;public float scale;public String image;}
 private static final List<Entry> OPTIONS=load();
    private static List<Entry> load() {
        Path images = Paths.get("web/images/local").toAbsolutePath().normalize();
        try (Reader in = Files.newBufferedReader(Paths.get("data/emoticons.json"), StandardCharsets.UTF_8)) {
            JsonElement catalog = new JsonParser().parse(in);
            if (!catalog.isJsonObject()) throw new IOException("Expected an emoji catalog object");
            JsonElement entries = catalog.getAsJsonObject().get("entries");
            if (entries == null || !entries.isJsonArray()) throw new IOException("Missing emoji entries");

            List<Entry> rows = new ArrayList<>();
            Set<Integer> ids = new HashSet<>();
            Gson gson = new Gson();
            int number = 0;
            int missingImages = 0;
            for (JsonElement value : entries.getAsJsonArray()) {
                ++number;
                Entry row = gson.fromJson(value, Entry.class);
                if (row == null || row.number != number || row.image == null || row.image.isEmpty()
                        || !mfserver.net.ShopCatalog.EMOJIS.has(String.valueOf(row.id)) || !ids.add(row.id)) {
                    throw new IOException("Invalid head emoji entry " + number);
                }
                Path image = images.resolve(row.image).normalize();
                if (!images.equals(image.getParent())) {
                    throw new IOException("Invalid image path for head emoji " + number);
                }
                if (Files.isRegularFile(image)) {
                    rows.add(row);
                } else {
                    ++missingImages;
                }
            }
            if (missingImages > 0) {
                MFServer.log.warning("Head emojis unavailable: " + missingImages
                        + " images missing from " + images);
            }
            return Collections.unmodifiableList(rows);
        } catch (IOException | JsonParseException | InvalidPathException e) {
            MFServer.log.warning("Cannot load persistent emojis: " + e.getMessage());
            return Collections.emptyList();
        }
    }

    public static int count() { return OPTIONS.size(); }

    public static Entry byNumber(int number) {
        for (Entry row : OPTIONS) if (row.number == number) return row;
        return null;
    }

 public static Entry byId(int id){for(Entry row:OPTIONS)if(row.id==id)return row;return null;}
 public static int imageId(int code){return Integer.MIN_VALUE+code;}
 public static ByteBuf removePacket(int code){return Unpooled.buffer().writeByte(29).writeByte(18).writeInt(imageId(code)).writeBoolean(false);}
 public static ByteBuf addPacket(int code,Entry row)throws IOException{
  ByteBufOutputStream out=new ByteBufOutputStream(Unpooled.buffer());out.writeByte(29);out.writeByte(19);out.writeInt(imageId(code));out.writeUTF(row.image);out.writeByte(2);out.writeInt(code);
  out.writeInt(row.x);out.writeInt(row.y);out.writeFloat(row.scale);out.writeFloat(row.scale);out.writeFloat(0);out.writeFloat(1);out.writeFloat(0);out.writeFloat(0);out.writeBoolean(false);return out.buffer();
 }
 public static void clear(Room room,int code){if(room==null)return;for(PlayerConnection viewer:room.clients.values())viewer.sendPacket(removePacket(code));}
 public static boolean visible(PlayerConnection owner,PlayerConnection viewer){
  if(owner==null||viewer==null||owner.kullanici==null||viewer.kullanici==null||owner.room==null||owner.room!=viewer.room||owner.hidden||owner.isDead)return false;
  return owner==viewer||!(owner.onlyme||viewer.onlyme||owner.room.onlyme);
 }
 public static void sendTo(PlayerConnection owner,PlayerConnection viewer)throws IOException{
  if(owner==null||owner.kullanici==null||viewer==null)return;
  viewer.sendPacket(removePacket(owner.kullanici.code));Entry row=byId(owner.kullanici.equippedHeadEmoji);
  if(row!=null&&visible(owner,viewer))viewer.sendPacket(addPacket(owner.kullanici.code,row));
 }
 public static void broadcast(PlayerConnection owner)throws IOException{if(owner.room!=null)for(PlayerConnection viewer:owner.room.clients.values())sendTo(owner,viewer);}
 public static void syncTo(PlayerConnection viewer)throws IOException{if(viewer.room!=null)for(PlayerConnection owner:viewer.room.clients.values())sendTo(owner,viewer);}
 public static void onStart(PlayerConnection viewer){try{syncTo(viewer);broadcast(viewer);}catch(IOException e){MFServer.log.warning(MFServer.stackTraceToString(e));}}
 public static void command(PlayerConnection player,String[] args)throws IOException{
  Entry selected=byId(player.kullanici.equippedHeadEmoji);
  if(args.length==0){player.sendMessage("<J>Emojis disponibles: "+count()+". Usa /emoticon lista para ver la numeración, o /emoticon 0 para quitarlo. <BL>Actual: "+(selected==null?"ninguno":String.valueOf(selected.number))+".");return;}
  if(args.length!=1){player.sendMessage("<R>Uso: /emoticon número, /emoticon 0 o /emoticon lista.");return;}
  if(args[0].equalsIgnoreCase("lista")){
   StringBuilder message=new StringBuilder("<J>Emojis (número → ID de tienda): <N>");for(Entry row:OPTIONS)message.append(row.number).append("→").append(row.id).append("  ");player.sendMessage(message.toString());return;
  }
  int number;
  if(args[0].equalsIgnoreCase("off")||args[0].equalsIgnoreCase("quitar"))number=0;
  else try{number=Integer.parseInt(args[0]);}catch(NumberFormatException e){player.sendMessage("<R>Usa /emoticon lista para ver los números disponibles, o /emoticon 0 para quitarlo.");return;}
  Entry choice=byNumber(number);
  if(number!=0&&choice==null){player.sendMessage("<R>Usa /emoticon lista para ver los números disponibles, o /emoticon 0 para quitarlo.");return;}
  int id=choice==null?0:choice.id;
  try{
   if(MFServer.colKullanici==null||MFServer.colKullanici.updateOne(new Document("_id",player.kullanici.code),new Document("$set",new Document("equippedHeadEmoji",id))).getMatchedCount()!=1)throw new IllegalStateException("Account not found");
  }catch(Exception e){player.sendMessage("<R>No se pudo guardar el emoji. Tu selección anterior se conserva; inténtalo de nuevo.");MFServer.log.warning("Head emoji save failed: "+e.getClass().getSimpleName());return;}
  player.kullanici.equippedHeadEmoji=id;broadcast(player);
  player.sendMessage(choice==null?"<VP>Emoji quitado y cambio guardado.":"<VP>Emoji "+number+" equipado y guardado. Usa /emoticon 0 para quitarlo.");
 }
}
