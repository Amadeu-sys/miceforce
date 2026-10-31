package mfserver.main;
import mfserver.net.PlayerConnection;
import mfserver.util.Dil;
import org.luaj.vm2.lib.L_Room;
import org.bson.Document;
import veritabani.Gorev;
import java.io.IOException;
import java.util.*;
public final class TasksPanel {
 private static String esc(String s){return s==null?"":s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;");}
 private static String text(String s,String color,int size){return "<font face='Verdana' size='"+size+"' color='#"+color+"'>"+s+"</font>";}
 private static int add(PlayerConnection p,int slot,String content,int x,int y,int w,int h,int bg,int border,int opacity)throws IOException {
  int id=100000+slot;p.gorevUI[0][slot]=id;
  p.sendPacket(L_Room.packAddTextArea(id,content,x,y,w,h,bg,border,opacity,true));return slot+1;
 }
 private static String reward(Gorev g){
  List<Document> all=new ArrayList<Document>();if(g.odul!=null)all.add(g.odul);else if(g.oduller!=null)all.addAll(g.oduller);
  List<String> names=new ArrayList<String>();for(Document d:all){Object type=d.get("odulTip");int t=type instanceof Number?((Number)type).intValue():-1;
   if(t==0)names.add("Titulo "+d.get("unvan"));else if(t==1)names.add("Insignia "+d.get("rozet"));else if(t==2)names.add("Piel "+d.get("kurk"));else names.add("Recompensa especial");
  }
  return names.isEmpty()?"Sin recompensa indicada":String.join(" / ",names);
 }
 public static int render(PlayerConnection p,int requested,List<Gorev> tasks)throws IOException {
  int pages=Math.max(1,(tasks.size()+2)/3);int page=Math.max(1,Math.min(requested,pages));
  p.gorevUI=new int[2][40];int slot=0;
  slot=add(p,slot,"",140,25,520,414,0x172530,0x537386,100);
  slot=add(p,slot,text("<b>"+esc(Dil.yazi(p.Lang,"tasks"))+"</b>","F6D58B",18),157,34,420,28,0,0,0);
  slot=add(p,slot,text("Tus retos, progreso y recompensas","AFC6D2",10),158,63,415,18,0,0,0);
  slot=add(p,slot,"<p align='center'><a href='event:tasks-close'>"+text("<b>X</b>","FFFFFF",13)+"</a></p>",620,37,25,24,0x70434B,0xB8787D,100);
  if(tasks.isEmpty())slot=add(p,slot,"<p align='center'>"+text("<b>No tienes tareas por ahora.</b><br>Vuelve mas tarde para ver nuevos retos.","D9E5EB",12)+"</p>",167,155,465,70,0x223744,0x3E5968,100);
  int begin=(page-1)*3;
  for(int i=begin;i<Math.min(begin+3,tasks.size());i++){
   Gorev g=tasks.get(i);int y=88+(i-begin)*100;
   long goal=Math.max(1L,g.tip==5?g.bitis*3600L:g.bitis);long current=Math.max(0L,Math.min((long)g.ilerleme,goal));int percent=(int)(current*100/goal);
   boolean complete=percent>=100;boolean expired=g.bitti&&!complete;
   slot=add(p,slot,"",157,y,486,92,0x223744,0x3E5968,100);
   String description;try{description=Dil.yazi(p.Lang,g.aciklama,g.bitis);}catch(Exception ex){description="Objetivo: "+g.bitis;}
   slot=add(p,slot,text("<b>"+esc(description)+"</b>","F0E1B5",11),168,y+7,326,34,0,0,0);
   long remaining=Math.max(0L,(long)g.son-MFServer.timestamp());
   String state=complete?"Completada - recompensa entregada":expired?"Tiempo agotado":remaining>=3600?"Tiempo: "+(remaining/3600)+" h "+((remaining%3600)/60)+" min":"Tiempo: "+(remaining/60)+" min";
   if(expired&&g._id!=null)state="<a href='event:tasks-sil"+g._id.toHexString()+"'>Tiempo agotado - quitar tarea</a>";
   slot=add(p,slot,text(state,complete?"8FE1B0":expired?"E9A5A5":"AFC6D2",9),169,y+42,326,20,0,0,0);
   // The native client bridge renders this percentage as a ProgressBar.
   slot=add(p,slot,percent+"%",169,y+65,315,5,0x12222D,0x12222D,100);
   slot=add(p,slot,text(current+"/"+goal+" ("+percent+"%)","DCE8ED",9),169,y+72,326,20,0,0,0);
   slot=add(p,slot,"<p align='center'>"+text("RECOMPENSA","8FAAB8",9)+"<br>"+text("<b>"+esc(reward(g))+"</b>","F6D58B",10)+"</p>",503,y+24,129,55,0,0,0);
  }
  String prev=page>1?"<a href='event:tasks-sayfa"+(page-1)+"'>Anterior</a>":"Anterior";
  String next=page<pages?"<a href='event:tasks-sayfa"+(page+1)+"'>Siguiente</a>":"Siguiente";
  slot=add(p,slot,"<p align='center'>"+text(prev,page>1?"E3F0F4":"718591",11)+"</p>",158,405,113,23,0x294555,0x466778,100);
  slot=add(p,slot,"<p align='center'>"+text("Pagina "+page+" / "+pages,"D8E5EC",11)+"</p>",280,407,140,22,0,0,0);
  slot=add(p,slot,"<p align='center'>"+text("<a href='event:tasks-sayfa"+page+"'>Actualizar</a>","ACE0DE",10)+"</p>",423,407,100,22,0,0,0);
  slot=add(p,slot,"<p align='center'>"+text(next,page<pages?"E3F0F4":"718591",11)+"</p>",529,405,113,23,0x294555,0x466778,100);
  return page;
 }
 public static int show(PlayerConnection p,int requested)throws IOException {
  List<Gorev> list=new ArrayList<Gorev>();boolean pending=false;
  for(Gorev g:MFServer.colGorev.find(new Document("pId",p.kullanici.code)).sort(new Document("bitti",1).append("ilerleme",-1))){if(p.gorevSonaErdi(g))g.bitti=true;if(!g.bitti)pending=true;list.add(g);}
  p.sendPacket(MFServer.getBuf().writeByte(144).writeByte(5).writeBoolean(pending));
  return render(p,requested,list);
 }
}
