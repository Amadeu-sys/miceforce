package veritabani;

import mfserver.main.MFServer;
import mfserver.net.PlayerConnection;
import org.luaj.vm2.lib.L_Room;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

/**
 * Created by sevendr on 17.05.2017.
 */
public class LuaData {
    public static void validatePlayerData(String playerName, String data) {
        if (playerName == null || playerName.isEmpty() || playerName.length() > 64 ||
                playerName.indexOf('\0') >= 0 || data == null || data.codePointCount(0, data.length()) > 65000)
            throw new org.luaj.vm2.LuaError("Invalid Lua player data (name <=64, data <=65000 characters)");
        if (data.getBytes(java.nio.charset.StandardCharsets.UTF_8).length > 65535)
            throw new org.luaj.vm2.LuaError("Lua player data exceeds the TEXT column capacity (65535 UTF-8 bytes)");
    }
    private static void validateFile(String owner, int number, String data) {
        if (owner == null || owner.isEmpty() || owner.length() > 255 || number < 0 || number > 99 ||
                data != null && data.codePointCount(0, data.length()) > 65000)
            throw new IllegalArgumentException("Invalid Lua file");
    }
    private static final java.util.concurrent.ExecutorService FILE_IO = new java.util.concurrent.ThreadPoolExecutor(
            1, 1, 0L, java.util.concurrent.TimeUnit.MILLISECONDS,
            new java.util.concurrent.ArrayBlockingQueue<Runnable>(256), task -> {
                Thread thread = new Thread(task, "Lua file storage"); thread.setDaemon(true); return thread;
            }, new java.util.concurrent.ThreadPoolExecutor.AbortPolicy());

    /** Queue bounded database work; Lua callbacks are queued by L_Room, never executed here. */
    public static boolean submitFileTask(Runnable task) {
        try { FILE_IO.execute(task); return true; }
        catch (java.util.concurrent.RejectedExecutionException busy) { return false; }
    }

    private static void ensureFileTable(Connection connection) throws java.sql.SQLException {
        try (java.sql.Statement statement = connection.createStatement()) {
            statement.executeUpdate("CREATE TABLE IF NOT EXISTS lua_files (" +
                    "owner VARCHAR(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL," +
                    "file_number TINYINT UNSIGNED NOT NULL,data MEDIUMTEXT CHARACTER SET utf8mb4 NOT NULL," +
                    "PRIMARY KEY(owner,file_number)) ENGINE=InnoDB");
        }
    }

    public static String loadFile(String owner, int number) throws java.sql.SQLException {
        validateFile(owner, number, null);
        try (Connection connection = MFServer.DS.getConnection()) {
            ensureFileTable(connection);
            try (PreparedStatement statement = connection.prepareStatement(
                    "SELECT data FROM lua_files WHERE owner=? AND file_number=?")) {
                statement.setString(1, owner); statement.setInt(2, number);
                try (ResultSet result = statement.executeQuery()) {
                    return result.next() ? result.getString(1) : "";
                }
            }
        }
    }

    /** Bootstrap only missing/empty slots, leaving existing module progress intact. */
    public static void initializeFile(String owner, int number, String data) throws java.sql.SQLException {
        if (owner == null || owner.isEmpty() || owner.length() > 255 || number < 0 || number > 99 ||
                data == null || data.codePointCount(0, data.length()) > 65000)
            throw new IllegalArgumentException("Invalid initial Lua file");
        try (Connection connection = MFServer.DS.getConnection()) {
            ensureFileTable(connection);
            try (PreparedStatement statement = connection.prepareStatement(
                    "INSERT INTO lua_files(owner,file_number,data) VALUES(?,?,?) " +
                    "ON DUPLICATE KEY UPDATE data=IF(data='',VALUES(data),data)")) {
                statement.setString(1, owner); statement.setInt(2, number); statement.setString(3, data);
                statement.executeUpdate();
            }
        }
    }

    public static void saveFile(String owner, int number, String data) throws java.sql.SQLException {
        validateFile(owner, number, data);
        if (data == null) throw new IllegalArgumentException("Lua file data cannot be null");
        try (Connection connection = MFServer.DS.getConnection()) {
            ensureFileTable(connection);
            try (PreparedStatement statement = connection.prepareStatement(
                    "INSERT INTO lua_files(owner,file_number,data) VALUES(?,?,?) ON DUPLICATE KEY UPDATE data=VALUES(data)")) {
                statement.setString(1, owner); statement.setInt(2, number); statement.setString(3, data);
                statement.executeUpdate();
            }
        }
    }

    public static String getFileOwner(L_Room lua) {
        if (lua.debug) return lua.developer.isEmpty() ? null : "author:" + lua.developer.toLowerCase(java.util.Locale.ROOT);
        if ("an".equals(lua.developer) && !lua.eventAd.isEmpty()) return "event:" + lua.eventAd;
        if (lua.room.LUAFile != null) {
            for (MiniOyun module : MFServer.MINIGAMES.values()) {
                if (lua.room.LUAFile.equals(module.path) && module.owner != null && !module.owner.trim().isEmpty())
                    return "author:" + module.owner.trim().toLowerCase(java.util.Locale.ROOT);
            }
            String author = MFServer.moduleOwner(lua.room.LUAFile);
            if (author != null && !author.trim().isEmpty())
                return "author:" + author.trim().toLowerCase(java.util.Locale.ROOT);
            // Bundled modules without author metadata must not share a global NONE namespace.
            return "module:" + lua.room.LUAFile.replace('\\', '/');
        }
        if (lua.room.event && !lua.eventAd.isEmpty()) return "event:" + lua.eventAd;
        return null;
    }

    // Legacy installations have no unique key on (minioyun,isim).
    // Serialize writers in this process and update all matches rather than inserting on every save.
    public static synchronized void savePlayerData(String playerName, String data, String mg) {
        validatePlayerData(playerName, data);
        try (Connection connection = MFServer.DS.getConnection()) {
            connection.setAutoCommit(false);
            try {
                boolean exists;
                try (PreparedStatement find = connection.prepareStatement(
                        "SELECT 1 FROM minigames WHERE minioyun=? AND isim=? LIMIT 1 FOR UPDATE")) {
                    find.setString(1, mg); find.setString(2, playerName);
                    try (ResultSet result = find.executeQuery()) { exists = result.next(); }
                }
                if (exists) {
                    try (PreparedStatement update = connection.prepareStatement(
                            "UPDATE minigames SET veri=? WHERE minioyun=? AND isim=?")) {
                        update.setString(1, data); update.setString(2, mg); update.setString(3, playerName);
                        update.executeUpdate();
                    }
                } else {
                    try (PreparedStatement insert = connection.prepareStatement(
                            "INSERT INTO minigames (minioyun,isim,veri) VALUES(?,?,?)")) {
                        insert.setString(1, mg); insert.setString(2, playerName); insert.setString(3, data);
                        insert.executeUpdate();
                    }
                }
                connection.commit();
            } catch (Exception error) {
                try { connection.rollback(); } catch (java.sql.SQLException rollback) { error.addSuppressed(rollback); }
                throw error;
            }
        } catch (Exception error) {
            java.util.logging.Logger.getLogger(LuaData.class.getName()).log(
                    java.util.logging.Level.WARNING, "Lua player data save failed", error);
        }
    }

    public static String getDeveloperName(L_Room l_room) {
        if ("an".equals(l_room.developer) && !l_room.eventAd.isEmpty()) return "_" + l_room.eventAd;
        if (l_room.debug) {
            PlayerConnection pc = l_room.room.clients.get(l_room.developer);
            if (pc != null) {
                if (pc.kullanici.yetki == 10 || pc.kullanici.isLuacrew)
                    return "#" + pc.kullanici.isim;
            }
        }
        if (l_room.room.event) {
            return "_"+l_room.eventAd;
        }
        if (l_room.room.LUAFile == null) return "NONE";
        return l_room.room.LUAFile;
    }

    public static void loadPlayerData(String playerName, L_Room l_room) {
        try {
            l_room.eventPlayerDataLoaded(playerName, readPlayerData(playerName, getDeveloperName(l_room)));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public static String readPlayerData(String playerName, String scope) throws java.sql.SQLException {
        validatePlayerData(playerName, "");
        try (Connection connection = MFServer.DS.getConnection();
             PreparedStatement statement = connection
                     .prepareStatement("select veri from minigames where minioyun=? and isim=?")) {

            statement.setString(1, scope);
            statement.setString(2, playerName);
            try (ResultSet rs = statement.executeQuery()) {
            String veri = "";
            if (rs.next()) {
                veri = rs.getString(1);
            }
            return veri;
            }
        }
    }// eventPlayerDataLoaded ( playerName, playerData )
}
