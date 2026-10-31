import mfserver.main.CommandsHelp;import java.nio.file.*;import java.nio.charset.StandardCharsets;import java.util.*;import com.google.gson.*;
public class VerifyCommands{
 public static void main(String[] args)throws Exception{
  JsonArray entries;try(java.io.Reader in=Files.newBufferedReader(Paths.get("data/commands.json"),StandardCharsets.UTF_8)){entries=new JsonParser().parse(in).getAsJsonObject().getAsJsonArray("entries");}
  Set<String> names=new HashSet<String>();for(JsonElement e:entries){JsonObject row=e.getAsJsonObject();if(!names.add(row.get("name").getAsString())||row.get("description").getAsString().isEmpty()||row.get("detail").getAsString().isEmpty())throw new Exception("Invalid catalog row");}
  for(int rank=1;rank<=10;rank++){
   String first=CommandsHelp.render("commands "+rank);if(!first.contains("Filtro: "+rank))throw new Exception("Missing rank filter");
   int pages=Integer.parseInt(first.split("Página 1/",2)[1].split(" ",2)[0]);
   for(int page=1;page<=pages;page++)if(CommandsHelp.render("commands "+rank+" "+page).getBytes("UTF-8").length>60000)throw new Exception("Oversized panel");
  }
  for(String filter:new String[]{"todos","errores","pendientes","tecnicos","admin","mod","mapcrew","funcorp","luacrew","sentinel","fashion","tester","artist","helper","trial","otros"}){
   String first=CommandsHelp.render("commands "+filter);int pages=Integer.parseInt(first.split("Página 1/",2)[1].split(" ",2)[0]);for(int page=1;page<=pages;page++)CommandsHelp.render("commands "+filter+" "+page);
  }
  if(!CommandsHelp.render("commands detalle votekick").contains("INACTIVO")||!CommandsHelp.render("commands detalle crown").contains("PRUEBA TECNICA")||!CommandsHelp.render("commands detalle lsc").contains("CON ERROR"))throw new Exception("Incorrect states");
  if(!CommandsHelp.render("commands todos 999").contains("fuera de rango")||!CommandsHelp.render("commands 11").contains("Filtro desconocido"))throw new Exception("Invalid input handling");
  System.out.println("COMMANDS_948_OK entries="+names.size()+" ranks=1-10 filters=16 pages=checked destructive_commands_executed=0");
 }
}
