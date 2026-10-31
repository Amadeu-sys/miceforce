package protocol948;

import java.io.InputStream;
import java.lang.reflect.Field;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.sql.*;
import java.util.*;
import org.luaj.vm2.Prototype;
import org.luaj.vm2.compiler.LuaC;
import mfserver.main.MFServer;
import org.luaj.vm2.*;
import org.luaj.vm2.lib.*;
import org.luaj.vm2.lib.jse.*;

/** Compile an upstream module without executing it; optionally export read-only P50 map IDs. */
public final class VerifyParkourBuild {
    private static int functions(Prototype chunk) {
        int count = 1;
        if (chunk.p != null) for (Prototype child : chunk.p) count += functions(child);
        return count;
    }

    private static String setting(String name) throws Exception {
        Field field = MFServer.class.getDeclaredField(name);
        field.setAccessible(true);
        return (String)field.get(null);
    }

    private static void prepareData(List<Integer> ids) throws Exception {
        if (ids.isEmpty()) throw new IllegalStateException("No P50 maps available");
        Path upstream = Paths.get("tools/lua/upstream/parkour");
        Globals globals = new Globals();
        globals.load(new JseBaseLib()); globals.load(new TableLib()); globals.load(new StringLib());
        globals.load(new JseMathLib()); globals.load(new Bit32Lib());
        globals.set("print", new OneArgFunction() {
            public LuaValue call(LuaValue message) { System.out.println(message.tojstring()); return LuaValue.NIL; }
        });
        org.luaj.vm2.LoadState.install(globals); LuaC.install(globals);
        LuaTable maps = new LuaTable();
        for (int i = 0; i < ids.size(); i++) maps.set(i + 1, LuaValue.valueOf(ids.get(i)));
        globals.set("bootstrapMaps", maps); globals.set("bootstrapNow", LuaValue.valueOf((double)System.currentTimeMillis()));
        StringBuilder source = new StringBuilder("local os={time=function() return bootstrapNow end}\n");
        for (String name : new String[]{"tech/filemanager/init.lua", "tech/filemanager/split.lua", "modes/parkour/filemanagers.lua"})
            source.append(new String(Files.readAllBytes(upstream.resolve(name)), StandardCharsets.UTF_8)).append('\n');
        source.append("local data={}\nlocal function saveFile(id,value) data[tostring(id)]=value end\n");
        for (String name : new String[]{"scripts/file_shop.lua", "scripts/file_npc.lua"})
            source.append("do\n").append(new String(Files.readAllBytes(upstream.resolve(name)), StandardCharsets.UTF_8)).append("\nend\n");
        source.append("data['17']={ranks={Idekas=1,['Idekas#0000']=1},maps=bootstrapMaps,maps2={},maps3={},maps4={},maps5={},map_polls={}}\n")
            .append("data['77']={ranking='',coinranking='',diff1ranking='',diff2ranking='',diff3ranking='',weekly={ranks='',ts=tostring(bootstrapNow),wl={}}}\n")
            .append("data['63']={sanction={ts=bootstrapNow,mods={},data=''}}\n")
            .append("local encoded={} for id,value in pairs(data) do filemanagers[id]:check(value); encoded[id]=filemanagers[id]:dump(value); filemanagers[id]:check(filemanagers[id]:load(encoded[id])) end\n")
            .append("return {files=encoded,validate=function(id,raw) local parsed=filemanagers[id]:load(raw);filemanagers[id]:check(parsed);return true end}\n");
        LuaValue prepared = globals.load(source.toString(), "@parkour-bootstrap").call();
        Map<String,String> files = new LinkedHashMap<>();
        for (String id : new String[]{"17", "54", "77", "63", "51"}) {
            String data = prepared.get("files").get(id).checkjstring();
            if (data.codePointCount(0, data.length()) > 65000) throw new IllegalStateException("Initial file exceeds API limit: " + id);
            files.put(id, data);
        }
        String owner;
        com.mongodb.client.MongoClient mongo = com.mongodb.client.MongoClients.create("mongodb://127.0.0.1:27017");
        try {
            org.bson.Document module = mongo.getDatabase("oyun").getCollection("minioyun")
                    .find(new org.bson.Document("moduleName", "parkour")).first();
            if (module == null) throw new IllegalStateException("Parkour is not registered");
            String developer = module.getString("owner");
            owner = developer == null || developer.trim().isEmpty() ? "module:" + module.getString("path").replace('\\','/')
                    : "author:" + developer.trim().toLowerCase(Locale.ROOT);
        } finally { mongo.close(); }
        Map<String,Object> portable = new LinkedHashMap<>();
        portable.put("owner", owner); portable.put("mapsPermission", 50); portable.put("files", files);
        Path output = Paths.get("data/parkour/initial-files.json"); Files.createDirectories(output.getParent());
        Files.write(output, (new com.google.gson.GsonBuilder().setPrettyPrinting().create().toJson(portable) + "\n").getBytes(StandardCharsets.UTF_8));
        com.zaxxer.hikari.HikariConfig config = new com.zaxxer.hikari.HikariConfig();
        config.setJdbcUrl(setting("DB_URL")); config.setUsername(setting("USER")); config.setPassword(setting("PASS"));
        config.setCatalog("game"); config.setMaximumPoolSize(1);
        javax.sql.DataSource previous = MFServer.DS;
        try (com.zaxxer.hikari.HikariDataSource database = new com.zaxxer.hikari.HikariDataSource(config)) {
            MFServer.DS = database;
            for (Map.Entry<String,String> entry : files.entrySet()) {
                int number = Integer.parseInt(entry.getKey());
                veritabani.LuaData.initializeFile(owner, number, entry.getValue());
                String stored = veritabani.LuaData.loadFile(owner, number);
                prepared.get("validate").call(LuaValue.valueOf(entry.getKey()), LuaValue.valueOf(stored));
                // Verify idempotency: a second initialization cannot reset existing data.
                veritabani.LuaData.initializeFile(owner, number, entry.getValue());
                if (!stored.equals(veritabani.LuaData.loadFile(owner, number))) throw new AssertionError("Initialization replaced an existing file");
                System.out.println("PARKOUR_FILE_READY id=" + number + " chars=" + stored.length());
            }
        } finally { MFServer.DS = previous; }
        System.out.println("PARKOUR_DATA_READY maps=" + ids.size() + " files=5 owner=" + owner);
    }

    public static void main(String[] args) throws Exception {
        StringBuilder nested = new StringBuilder();
        for (int level = 0; level < 3; level++) {
            if (level > 0) nested.append("local function f").append(level).append("() ");
            nested.append("local ");
            for (int i = 0; i < 80; i++) nested.append(i == 0 ? "" : ",").append("v").append(i);
            nested.append("; ");
        }
        nested.append("return 42 end return f2() end return f1()");
        LuaC.instance.compile(new java.io.ByteArrayInputStream(nested.toString().getBytes(StandardCharsets.UTF_8)), "@nested-locals");
        StringBuilder excess = new StringBuilder("local ");
        for (int i = 0; i < 201; i++) excess.append(i == 0 ? "" : ",").append("v").append(i);
        try {
            LuaC.instance.compile(new java.io.ByteArrayInputStream(excess.toString().getBytes(StandardCharsets.UTF_8)), "@excess-locals");
            throw new AssertionError("A single function exceeded the 200-local limit");
        } catch (org.luaj.vm2.LuaError expected) {
            if (!expected.getMessage().contains("local variables")) throw expected;
        }
        System.out.println("LUA_COMPILER_LIMITS_OK nested=240 perFunction=200");
        Path script = Paths.get(args[0]);
        try (InputStream input = Files.newInputStream(script)) {
            Prototype compiled = LuaC.instance.compile(input, "@parkour-official");
            System.out.println("PARKOUR_SYNTAX_OK bytes=" + Files.size(script) + " functions=" + functions(compiled));
        }
        if (args.length < 2) return;
        List<Integer> ids = new ArrayList<>();
        try (Connection connection = DriverManager.getConnection(setting("DB_URL"), setting("USER"), setting("PASS"));
             PreparedStatement statement = connection.prepareStatement("SELECT id FROM game.maps WHERE perm=? ORDER BY id")) {
            statement.setInt(1, 50); statement.setQueryTimeout(15);
            try (ResultSet rows = statement.executeQuery()) { while (rows.next()) ids.add(rows.getInt(1)); }
        }
        Path output = Paths.get(args[1]);
        Files.createDirectories(output.toAbsolutePath().getParent());
        Files.write(output, (new com.google.gson.Gson().toJson(ids) + "\n").getBytes(StandardCharsets.UTF_8));
        System.out.println("PARKOUR_P50_MAPS_OK count=" + ids.size() + " output=" + output.toAbsolutePath());
        if (args.length > 2 && "--prepare-data".equals(args[2])) prepareData(ids);
    }
}
