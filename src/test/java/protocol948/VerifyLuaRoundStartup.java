package org.luaj.vm2.lib;

import mfserver.main.*;
import mfserver.net.Packet;
import mfserver.util.*;
import io.netty.channel.embedded.EmbeddedChannel;
import io.netty.buffer.*;
import org.luaj.vm2.*;
import org.luaj.vm2.lib.jse.JsePlatform;

public final class VerifyLuaRoundStartup {
    public static void main(String[] args) throws Exception {
        MFServer server=new MFServer();MFServer.channel=new EmbeddedChannel();
        VerifyLuaApi.ControlRoom game=new VerifyLuaApi.ControlRoom(server);game.autoNewGame=false;
        VerifyLuaApi.Client client=new VerifyLuaApi.Client(server,"Idekas",1);client.room=game;game.clients.put("Idekas",client);
        VerifyLuaApi.LuaRoom lua=new VerifyLuaApi.LuaRoom(game);game.l_room=lua;LUA_THREAD worker=new LUA_THREAD(lua,null);
        game.set_time(0);VerifyLuaApi.check(game.getRoundTime2()[1].tolong()==0,"Expired round time cannot become negative");
        Globals globals=JsePlatform.standardGlobals(lua);lua.global=globals;client.packets.clear();
        VerifyLuaApi.script(globals,"tfm.exec.displayParticle(9,-70000,70000,2.5,-12.75,.3,-.5,'Idekas')");
        try(ByteBufInputStream in=client.last()){
            VerifyLuaApi.check(in.readUnsignedShort()==29*256+27&&in.readUnsignedByte()==9,"Particle opcode and type");
            for(int value:new int[]{-70000,70000,250,-1275,30,-50})VerifyLuaApi.check(Packet.readEncoded(in)==value,"Signed encoded geometry and hundredths");
            VerifyLuaApi.check(in.available()==0,"Exact particle packet boundary");
        }
        client.packets.clear();VerifyLuaApi.script(globals,"hidden=tfm.exec.addShamanObject(6000,100,200,0,9,0,false)");
        int imageId;
        try(ByteBufInputStream in=client.last()){
            VerifyLuaApi.check(in.readUnsignedShort()==29*256+19,"Invisible object receives native graphic replacement");imageId=in.readInt();in.readUTF();
            VerifyLuaApi.check(in.readUnsignedByte()==1&&in.readInt()==globals.get("hidden").toint(),"Replacement targets the created body");in.readInt();in.readInt();
            in.readFloat();in.readFloat();in.readFloat();VerifyLuaApi.check(in.readFloat()==0,"Replacement is fully transparent");
        }
        VerifyLuaApi.check(game.objectList.containsKey(globals.get("hidden").toint()),"Invisible body retains physics metadata");
        VerifyLuaApi.script(globals,"tfm.exec.removeObject(hidden)");
        try(ByteBufInputStream in=client.last()){VerifyLuaApi.check(in.readUnsignedShort()==29*256+18&&in.readInt()==imageId,"Removing body cleans its replacement image");}
        int before=client.packets.size();VerifyLuaApi.script(globals,"tfm.exec.addShamanObject(60,100,200,0,0,0,false)");
        VerifyLuaApi.check(client.packets.size()==before+1,"The visible tiny plank remains visible");
        System.out.println("LUA_ROUND_STARTUP_OK remaining=0 particleEncoding=true invisiblePlank=true cleanup=true");
    }
}
