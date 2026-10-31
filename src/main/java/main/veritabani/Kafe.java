package veritabani;

import io.netty.buffer.ByteBuf;
import io.netty.buffer.ByteBufOutputStream;
import mfserver.main.MFServer;
import mfserver.net.PlayerConnection;
import mfserver.util.BenchMark;

import java.io.IOException;
import java.sql.*;

/**
 * Created by sevendr on 23.02.2017.
 */
public class Kafe {
    public static boolean canWrite(PlayerConnection pc) {
        return pc.kullanici.peynir >= 25000 && !pc.kullanici.cafeBan;
    }

    public static ByteBufOutputStream topicListPacket(PlayerConnection pc) throws IOException {
        ByteBufOutputStream out = MFServer.getStream();
        out.writeByte(30); out.writeByte(40);
        out.writeBoolean(canWrite(pc)); out.writeBoolean(pc.kullanici.yetki >= 4);
        return out;
    }

    public static ByteBufOutputStream threadPacket(PlayerConnection pc, int id, boolean exists) throws IOException {
        return threadPacket(pc, id, exists, false);
    }

    public static ByteBufOutputStream threadPacket(PlayerConnection pc, int id, boolean exists, boolean needsReview) throws IOException {
        ByteBufOutputStream out = MFServer.getStream();
        out.writeByte(30); out.writeByte(41); out.writeBoolean(exists);
        if (exists) {
            out.writeInt(id); out.writeBoolean(needsReview && pc.kullanici.yetki >= 4); out.writeBoolean(canWrite(pc));
        }
        return out;
    }

    public static void writePost(ByteBufOutputStream out, int id, int avatar, int age,
                                 String author, String message, boolean canVote, int points) throws IOException {
        out.writeInt(id); out.writeInt(avatar); out.writeInt(Math.max(0, age));
        out.writeUTF(author); out.writeUTF(message); out.writeBoolean(canVote);
        out.writeShort(Math.max(Short.MIN_VALUE, Math.min(Short.MAX_VALUE, points)));
        out.writeUTF(""); // No moderator attribution/status is stored in the existing schema.
        out.writeByte(0);
    }

    public static void writeTopic(ByteBufOutputStream out, int id, String title, int avatar,
                                  int count, String author, int age) throws IOException {
        out.writeInt(id); out.writeUTF(title); out.writeInt(avatar); out.writeInt(count);
        out.writeUTF(author); out.writeInt(Math.max(0, age));
    }

    public static void konular( PlayerConnection pc) {
        MFServer.executor.execute(new BenchMark(() -> {
            try (Connection connection = MFServer.DS.getConnection();
                 PreparedStatement statement = connection.prepareStatement(
                         "select * from cafe_thread where language = ? order BY time DESC LIMIT 25")) {

                int T = MFServer.timestamp();

                statement.setInt(1, pc.LangByte);
                ResultSet rs = statement.executeQuery();

                ByteBufOutputStream p = topicListPacket(pc);
                while (rs.next()) {
                    int id =rs.getInt("id");
                    int player_id =rs.getInt("player_id");
                         if (pc.kullanici.engellenenler.contains(player_id)) continue;
                    writeTopic(p, id, rs.getString("title"), MFServer.get_avatar(player_id),
                            rs.getInt("post_count"), MFServer.plusReady(rs.getString("last_player")), T-rs.getInt("time"));
                }
                pc.sendPacket(p);
            } catch (SQLException | IOException ex) {
                ex.printStackTrace();
            }
        },"KONULAR"));
    }

    public static void konuyu_ac(int konu,
                                PlayerConnection pc) throws SQLException, IOException {
        try (Connection connection = MFServer.DS.getConnection();
             PreparedStatement statement = connection.prepareStatement(
                     "select p.*, exists(select 1 from cafe_vote v where v.post_id=p.id and v.pid=?) as already_voted from cafe_post p where thread_id=? order BY time ASC, id ASC")) {
            boolean needsReview;
            try (PreparedStatement topic = connection.prepareStatement("select moderated from cafe_thread where id=? and language=?")) {
                topic.setInt(1, konu); topic.setInt(2, pc.LangByte);
                try (ResultSet rows = topic.executeQuery()) {
                    if (!rows.next()) { pc.sendPacket(threadPacket(pc, konu, false)); return; }
                    needsReview = !rows.getBoolean(1);
                }
            }
            pc.konular.add(konu);
            ByteBufOutputStream p = threadPacket(pc, konu, true, needsReview);
            int T = MFServer.timestamp();
            statement.setInt(1, pc.kullanici.code);
            statement.setInt(2, konu);
            ResultSet rs = statement.executeQuery();
            while (rs.next()) {
                String[] ver = MFServer.getIsim(rs.getInt("player_id"));
                //   if (pc.ignores.contains(isim)) continue;
                int t = rs.getInt("time");
                int point = rs.getInt("vote");

                int player_id =rs.getInt("player_id");
                if (pc.kullanici.engellenenler.contains(player_id)) continue;
                boolean canvote = !rs.getBoolean("already_voted") && player_id != pc.kullanici.code
                        && !pc.kullanici.cafeBan && pc.kullanici.peynir >= 10000;
                writePost(p, rs.getInt("id"), MFServer.get_avatar(player_id), T-t,
                        MFServer.plusReady(ver[0],ver[1]), rs.getString("message"), canvote, point);

            }
            pc.sendPacket(p);
        }
    }

    /** Native 149,6 review: 0 keeps the topic, 1 removes the topic and its replies. */
    public static boolean applyReview(Connection connection, PlayerConnection pc, int topicId, int action) throws SQLException {
        if (pc.kullanici.yetki < 4 || (action != 0 && action != 1)) return false;
        try (PreparedStatement topic = connection.prepareStatement("select id from cafe_thread where id=? and language=? for update")) {
            topic.setInt(1, topicId); topic.setInt(2, pc.LangByte);
            try (ResultSet rows = topic.executeQuery()) { if (!rows.next()) return false; }
        }
        if (action == 0) {
            try (PreparedStatement keep = connection.prepareStatement("update cafe_thread set moderated=1, moderated_by=? where id=?")) {
                keep.setString(1, MFServer.plusReady(pc.kullanici.isim, pc.kullanici.tag));
                keep.setInt(2, topicId); keep.executeUpdate();
            }
        } else {
            try (PreparedStatement votes = connection.prepareStatement("delete v from cafe_vote v inner join cafe_post p on p.id=v.post_id where p.thread_id=?");
                 PreparedStatement posts = connection.prepareStatement("delete from cafe_post where thread_id=?");
                 PreparedStatement topic = connection.prepareStatement("delete from cafe_thread where id=?")) {
                votes.setInt(1, topicId); votes.executeUpdate();
                posts.setInt(1, topicId); posts.executeUpdate();
                topic.setInt(1, topicId); topic.executeUpdate();
            }
        }
        return true;
    }

    public static void reviewTopic(PlayerConnection pc, int topicId, int action) {
        if (pc.kullanici.yetki < 4 || (action != 0 && action != 1)) return;
        MFServer.executor.execute(new BenchMark(() -> {
            try (Connection connection = MFServer.DS.getConnection()) {
                connection.setAutoCommit(false);
                try {
                    if (!applyReview(connection, pc, topicId, action)) { connection.rollback(); return; }
                    connection.commit();
                } catch (SQLException ex) { connection.rollback(); throw ex; }
                konuyu_ac(topicId, pc); konular(pc);
                for (PlayerConnection viewer : pc.server.Cafers.values()) {
                    if (viewer != pc && viewer.konular.contains(topicId)) {
                        konuyu_ac(topicId, viewer); konular(viewer);
                    }
                }
            } catch (SQLException | IOException ex) { ex.printStackTrace(); }
        }, "CAFE_REVIEW"));
    }

    public static void konu_ac(String title, String ileti,
                              PlayerConnection pc) {
        MFServer.executor.execute(new BenchMark(() -> {
            try (Connection connection = MFServer.DS.getConnection()) {
                connection.setAutoCommit(false);
                int code;
                try {
                    code = insertTopic(connection, pc, title, ileti);
                    connection.commit();
                } catch (SQLException ex) { connection.rollback(); throw ex; }
                pc.server.incr_logs("cafe", 1);
                konuyu_ac(code, pc);
                konular(pc);
            } catch (SQLException | IOException ex) {
                ex.printStackTrace();
            }

        },"INSERT_KONU"));
    }

    /** Caller owns the transaction, so the topic and its first message commit together. */
    public static int insertTopic(Connection connection, PlayerConnection pc, String title, String message) throws SQLException {
        int code;
        try (PreparedStatement statement = connection.prepareStatement(
                "INSERT INTO cafe_thread (player_id,title,post_count,last_player,time,language) VALUES(?,?,0,'',?,?)",
                Statement.RETURN_GENERATED_KEYS)) {
            statement.setInt(1, pc.kullanici.code); statement.setString(2, title);
            statement.setInt(3, MFServer.timestamp()); statement.setInt(4, pc.LangByte);
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (!keys.next()) throw new SQLException("Cafe topic ID was not generated");
                code = keys.getInt(1);
            }
        }
        if (!insertReply(connection, pc, code, message)) throw new SQLException("Cafe topic disappeared during creation");
        return code;
    }

    public static boolean insertReply(Connection connection, PlayerConnection pc, int topicId, String message) throws SQLException {
        try (PreparedStatement topic = connection.prepareStatement("select id from cafe_thread where id=? and language=? for update")) {
            topic.setInt(1, topicId); topic.setInt(2, pc.LangByte);
            try (ResultSet rows = topic.executeQuery()) { if (!rows.next()) return false; }
        }
        int now = MFServer.timestamp();
        try (PreparedStatement post = connection.prepareStatement("insert into cafe_post (thread_id,player_id,message,time) values(?,?,?,?)");
             PreparedStatement topic = connection.prepareStatement("update cafe_thread set post_count=post_count+1,last_player=?,time=? where id=?")) {
            post.setInt(1, topicId); post.setInt(2, pc.kullanici.code); post.setString(3, message); post.setInt(4, now);
            post.executeUpdate();
            topic.setString(1, MFServer.plusReady(pc.kullanici.isim, pc.kullanici.tag)); topic.setInt(2, now); topic.setInt(3, topicId);
            topic.executeUpdate();
        }
        return true;
    }

    public static void ileti_yolla(String ileti, Integer tid,
                                  PlayerConnection pc) {
        MFServer.executor.execute(new BenchMark(() -> {
            try (Connection connection = MFServer.DS.getConnection();
                 PreparedStatement statement1 = connection
                         .prepareStatement("select post_count from cafe_thread where id=?")) {
                connection.setAutoCommit(false);
                try {
                    if (!insertReply(connection, pc, tid, ileti)) { connection.rollback(); return; }
                    connection.commit();
                } catch (SQLException ex) { connection.rollback(); throw ex; }
                pc.server.incr_logs("cafe", 1);
                statement1.setInt(1, tid);
                ResultSet rs = statement1.executeQuery();
                if (rs.next()) {
                    int p_c = rs.getInt(1);
                    ByteBufOutputStream bs = MFServer.getStream();
                    bs.writeByte(30);
                    bs.writeByte(44);
                    bs.writeInt(tid);
                    bs.writeUTF(MFServer.plusReady(pc.kullanici.isim,pc.kullanici.tag));
                    bs.writeInt(p_c);
                    ByteBuf buf = bs.buffer();
                    for (PlayerConnection cl : pc.server.Cafers.values()) {
                        if (cl.konular.contains(tid)) {
                            cl.sendPacket(buf.retainedSlice());
                        }
                    }
                    buf.release();
                    Kafe.konuyu_ac(tid, pc);
                    Kafe.konular(pc);
                }


            } catch (SQLException ex) {
                ex.printStackTrace();

            } catch (IOException e) {
                e.printStackTrace();
            }
        },"INSERT_POST"));
    }
}
