package mfserver.main;
public final class ModuleRooms {
 public static boolean discover(Room room){
  if(room.LUAFile!=null||!room.outname.startsWith("#"))return false;
  MFServer.refreshModuleFiles();
  String name=room.outname.substring(1).toLowerCase(java.util.Locale.ROOT);
  for(String key:namesLongestFirst()){
   if(key.equals("hal_event")||!matches(name,key))continue;
   room.LuaKey=key;room.LUAFile=MFServer.moduleFile(key);room.isMinigame=true;room.countStats=false;
   if(key.equals("villageplus")){
    room.is801Room=true;room.isVillage=true;room.autoRespawn=true;room.roundTime=0;
    room.autoNewGame=false;room.autoShaman=false;room.noShaman=true;room.never20secTimer=true;
   }
   if(key.equals("amongus"))room.password=MFServer.getRandom(12);
   return true;
  }
  return false;
 }
 public static String list(MFServer server){
  MFServer.refreshModuleFiles();
  java.util.Map<java.nio.file.Path,Integer> players=new java.util.HashMap<>();
  for(Room room:server.rooms.values()){
   if(!room.isMinigame||room.is801Room||room.isTribeHouse||room.LUAFile==null)continue;
   java.nio.file.Path path=java.nio.file.Paths.get(room.LUAFile).toAbsolutePath().normalize();
   players.put(path,players.getOrDefault(path,0)+room.playerCount());
  }
  StringBuilder out=new StringBuilder("<V>[•] <BL>Module list:\n");
  for(java.util.Map.Entry<String,veritabani.MiniOyun> entry:new java.util.TreeMap<>(MFServer.MINIGAMES).entrySet()){
   veritabani.MiniOyun module=entry.getValue();
   if(!module.official||entry.getKey().equals("hal_event"))continue;
   int count=module.path==null||module.path.isEmpty()?0:players.getOrDefault(java.nio.file.Paths.get(module.path).toAbsolutePath().normalize(),0);
   String name=entry.getKey().replace("&","&amp;").replace("<","&lt;").replace(">","&gt;");
   out.append("<VP>#").append(name).append(" <BL>: ").append(count).append('\n');
  }
  return out.toString().trim();
 }
 public static java.util.List<String> namesLongestFirst(){
  java.util.List<String> names=new java.util.ArrayList<>(MFServer.MINIGAMES.keySet());
  names.sort(java.util.Comparator.comparingInt(String::length).reversed().thenComparing(java.util.Comparator.naturalOrder()));
  return names;
 }
 public static boolean matches(String name,String prefix){
  if(prefix.equals("villageplus")&&(name.equals("village+")||name.matches("village\\+\\d+")))return true;
  if(!MFServer.MINIGAMES.containsKey(prefix))return name.startsWith(prefix);
  if(!name.startsWith(prefix))return false;
  return name.length()==prefix.length()||Character.isDigit(name.charAt(prefix.length()));
 }
}
