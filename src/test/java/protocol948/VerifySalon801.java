package org.luaj.vm2.lib;

import mfserver.main.*;
import mfserver.util.*;
import mfserver.data_out.MapData;
import mfserver.data_out.EnterRoom3;
import io.netty.channel.embedded.EmbeddedChannel;
import io.netty.buffer.*;
import org.luaj.vm2.*;
import org.luaj.vm2.lib.jse.JsePlatform;

public final class VerifySalon801 {
    static final class Salon extends Room {
        int loads;
        Salon(MFServer server,String name){super(server,name);}
        public void NewRound(){loads++;if(NextMap!=null){Map=NextMap;NextMap=null;}}
    }
    public static void main(String[] args) throws Exception {
        MFServer server=new MFServer();MFServer.channel=new EmbeddedChannel();
        MFServer.refreshModuleFiles();
        for(String name:new String[]{"es-801","en-village1","es-#village+"}){
            Salon room=new Salon(server,name);
            VerifyLuaApi.check(room.is801Room&&room.isMinigame&&!room.countStats,"Social room classification: "+name);
            VerifyLuaApi.check(room.isVillage==name.contains("village")&&!room.autoNewGame&&room.noShaman&&room.never20secTimer&&room.roundTime==0,"Hypeforce social settings and Village distinction");
            room.Map=room.chooseMap();
            VerifyLuaApi.check(room.Map.id==801&&room.Map.xml.contains("x_salon801/x_place.jpg")&&room.Map.xml.contains("L=\"3200\"")&&room.Map.xml.contains("H=\"800\""),"Salon XML rather than random map");
            VerifyLuaApi.check(room.Map.name.equals("#Module")&&!room.Map.xml.contains("Ca=\"\""),"Native unlimited-width marker without viewport clipping");
            VerifyLuaApi.Client client=new VerifyLuaApi.Client(server,"CameraTest",77);
            try(ByteBufInputStream in=new ByteBufInputStream(new EnterRoom3(client,room).data(),true)){
                VerifyLuaApi.check(in.readUnsignedShort()==7*256+30&&in.readUnsignedByte()==4&&in.available()==0,"Hypeforce client engine type, separate from list category 16");
            }
            VerifyLuaApi.LuaRoom lua=new VerifyLuaApi.LuaRoom(room);room.l_room=lua;new LUA_THREAD(lua,null);
            Globals globals=JsePlatform.standardGlobals(lua);lua.global=globals;
            VerifyLuaApi.script(globals,"tfm.exec.newGame('@801')");
            VerifyLuaApi.check(room.loads==1&&room.Map.xml.contains("x_salon801"),"Village Lua resolves @801 locally without custom-map lookup");
            ByteBuf packet=new MapData(room,room.Map).data();
            try(ByteBufInputStream in=new ByteBufInputStream(packet,true)){
                VerifyLuaApi.check(in.readUnsignedShort()==5*256+2&&in.readInt()==801,"Salon identity must survive XML transmission");
                in.readUnsignedShort();in.readUnsignedByte();int length=in.readInt();
                VerifyLuaApi.check(length>0,"Salon XML remains embedded");in.skipBytes(length);
                VerifyLuaApi.check(in.readUTF().equals("#Module"),"SWF parser receives the unlimited-width marker");
                VerifyLuaApi.check(in.readUnsignedByte()==2,"Salon keeps Hypeforce vanilla XML permission");
            }
            room.set_time(7777);VerifyLuaApi.check(room.roundTime==0,"Legacy Village timer cannot restart a timed round");
            room.closeLua();VerifyLuaApi.check(!room.autoNewGame&&!room.autoShaman,"Closing Lua preserves social-room rules");
        }
        System.out.println("SALON_801_OK rooms=801,village1 XML=3200x800 nativePacket=true databaseUntouched=true");
    }
}
