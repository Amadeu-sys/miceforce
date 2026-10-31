package mfserver.main;
import java.io.*;import java.nio.charset.StandardCharsets;import java.nio.file.*;import java.util.*;
import com.google.gson.*;import mfserver.net.PlayerConnection;import org.luaj.vm2.lib.L_Room;
public final class CommandsHelp {
 private static final int PAGE_SIZE=16;
 private static String esc(String s){return s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;");}
 private static String text(JsonObject row,String field){return row.get(field).getAsString();}
 private static String label(String value){if(value.equals("tecnico"))return "PRUEBA TECNICA";if(value.equals("pendiente"))return "POR PROBAR";if(value.equals("inactivo"))return "INACTIVO";if(value.equals("error"))return "CON ERROR";return "REVISAR";}
 private static String color(String value){return value.equals("tecnico")?"VP":value.equals("error")||value.equals("inactivo")?"R":"J";}
 public static boolean handles(String input){if(input==null)return false;String s=input.trim().toLowerCase(Locale.ROOT);if(s.startsWith("/"))s=s.substring(1);return s.equals("commands")||s.startsWith("commands ");}
 private static List<JsonObject> entries()throws IOException{
  try(Reader reader=Files.newBufferedReader(Paths.get("data/commands.json"),StandardCharsets.UTF_8)){
   List<JsonObject> result=new ArrayList<JsonObject>();for(JsonElement row:new JsonParser().parse(reader).getAsJsonObject().getAsJsonArray("entries"))result.add(row.getAsJsonObject());return result;
  }
 }
 private static boolean matches(JsonObject row,String filter){
  if(filter.equals("todos"))return true;
  if(filter.equals("errores")){String state=text(row,"status");return state.equals("error")||state.equals("inactivo")||state.equals("revisar");}
  if(filter.equals("pendientes"))return text(row,"status").equals("pendiente");
  if(filter.equals("tecnicos"))return text(row,"status").equals("tecnico");
  if(filter.matches("(?:[1-9]|10)")){int rank=Integer.parseInt(filter);for(JsonElement p:row.getAsJsonArray("ranks"))if(p.getAsInt()==rank)return true;return false;}
  if(text(row,"group").equals(filter))return true;
  for(JsonElement role:row.getAsJsonArray("teams"))if(role.getAsString().equals(filter))return true;
  return false;
 }
 private static void append(StringBuilder out,JsonObject row,boolean detailed){
  String state=text(row,"status"),c=color(state);
  out.append("<J><b>/").append(esc(text(row,"name"))).append("</b></J> <").append(c).append(">[").append(label(state)).append("]</").append(c).append(">\n");
  out.append("<N>").append(esc(text(row,"description"))).append("</N>\n");
  out.append("<BL>Acceso: ").append(esc(text(row,"permission"))).append("</BL>\n");
  out.append("<N2>").append(esc(text(row,"detail"))).append("</N2>\n");
  if(detailed)out.append("Fuente: ").append(esc(text(row,"source"))).append("\n");
  out.append("\n");
 }
 public static String render(String input)throws IOException{
  String[] args=input.trim().replaceFirst("^/","").split("\\s+");String filter=args.length>1?args[1].toLowerCase(Locale.ROOT):"todos";
  List<JsonObject> all=entries();
  if(filter.equals("detalle")){
   if(args.length<3)return "Uso: /commands detalle nombre";
   String name=args[2].replaceFirst("^/","");for(JsonObject row:all)if(text(row,"name").equalsIgnoreCase(name)){StringBuilder out=new StringBuilder("<J><b>COMANDO</b></J>\n\n");append(out,row,true);return out.toString();}return "Comando no incluido en el catálogo: "+esc(name);
  }
  if(filter.equals("all"))filter="todos";if(filter.equals("normal"))filter="jugador";if(filter.equals("co-admin"))filter="coadmin";
  String valid="todos jugador helper trial mod coadmin admin mapcrew funcorp luacrew sentinel fashion tester artist otros errores pendientes tecnicos";
  if(!filter.matches("(?:[1-9]|10)")&&!Arrays.asList(valid.split(" ")).contains(filter))return "Filtro desconocido. Usa /commands 1 hasta /commands 10, /commands errores o /commands detalle nombre.";
  List<JsonObject> selected=new ArrayList<JsonObject>();for(JsonObject row:all)if(matches(row,filter))selected.add(row);
  int pages=Math.max(1,(selected.size()+PAGE_SIZE-1)/PAGE_SIZE),page=1;
  if(args.length>2)try{page=Integer.parseInt(args[2]);}catch(NumberFormatException e){return "Página inválida. Ejemplo: /commands todos 2";}
  if(page<1||page>pages)return "Página fuera de rango: 1–"+pages+". Usa /commands "+esc(filter)+" 1";
  StringBuilder out=new StringBuilder("<J><b>COMANDOS MICEFORCE</b></J>\n");
  out.append("Filtro: ").append(esc(filter)).append(" | Página ").append(page).append('/').append(pages).append(" | Entradas: ").append(selected.size()).append('/').append(all.size()).append("\n");
  out.append("/commands [1–10/equipo/todos/errores/pendientes] [página]\n/commands detalle nombre\n");
  out.append("<N2>POR PROBAR no significa que falle. PRUEBA TECNICA no confirma una partida completa. Los filtros no cambian permisos; salas, equipos y argumentos también cuentan.</N2>\n\n");
  for(int i=(page-1)*PAGE_SIZE;i<Math.min(page*PAGE_SIZE,selected.size());i++)append(out,selected.get(i),false);
  if(selected.isEmpty())out.append("No hay comandos exclusivos registrados para este filtro. Revisa /commands 1 hasta /commands 10.\n");
  if(page>1)out.append("Anterior: /commands ").append(esc(filter)).append(' ').append(page-1).append("\n");
  if(page<pages)out.append("Siguiente: /commands ").append(esc(filter)).append(' ').append(page+1).append("\n");
  return out.toString();
 }
 public static void show(PlayerConnection client,String input)throws IOException{client.sendPacket(L_Room.packLog(render(input)));}
}
