package mfserver.util.sutun;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.google.gson.JsonPrimitive;
import com.google.gson.reflect.TypeToken;
import mfserver.main.MFServer;

import java.lang.reflect.Type;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.TreeMap;

/**
 * Created by sevendr on 12/06/17.
 */
public class Inventory {
    public static final class Rule {
        public int category = 100, sort, priority = 1, countdown;
        public boolean canUse, canEquip, canTrade, canUseWhenDead, fromEvent = true, hide;
        public String image = "";
        public String pencil;
    }

    private static final Rule UNKNOWN = new Rule();
    private static final java.util.Map<Integer, Rule> RULES = loadRules();

    private static java.util.Map<Integer, Rule> loadRules() {
        try (java.io.Reader reader = java.nio.file.Files.newBufferedReader(
                java.nio.file.Paths.get("data/inventory.json"), java.nio.charset.StandardCharsets.UTF_8)) {
            Type type = new TypeToken<java.util.LinkedHashMap<Integer, Rule>>() {}.getType();
            return new Gson().fromJson(reader, type);
        } catch (java.io.IOException error) {
            throw new IllegalStateException("Cannot load data/inventory.json", error);
        }
    }

    public static Rule rule(int id) { return RULES.getOrDefault(id, UNKNOWN); }
    public static boolean canUse(int id) { Rule r = rule(id); return !r.hide && r.canUse; }
    public static boolean canEquip(int id) { Rule r = rule(id); return !r.hide && r.canUse && r.canEquip; }
    public static boolean canTrade(int id) { Rule r = rule(id); return !r.hide && r.canTrade; }

    public TreeMap<Integer, Nesne> nesneler = new TreeMap<>();

    public Inventory(String json) {

        Gson gson = MFServer.get_Gson();
        Type type = new TypeToken<HashMap<Integer, ArrayList>>() {
        }.getType();
        HashMap<Integer, ArrayList> esyalar = gson.fromJson(json, type);
        esyalar.forEach((k, v) -> {
            int sayi = MFServer.obj_to_int(v.get(0));
            boolean kullan = (boolean) v.get(1);
            nesneler.put(k, new Nesne(sayi, kullan));
        });

    }

    public String serialize() {

        JsonObject jsonArray = new JsonObject();

        nesneler.forEach((k, v) -> {
            JsonArray ja = new JsonArray();
            ja.add(new JsonPrimitive(v.sayi));
            ja.add(new JsonPrimitive(v.kullan));
            jsonArray.add(String.valueOf(k), ja);
        });

        return jsonArray.toString();
    }

    public static class Nesne {
        public int sayi = 0;
        public boolean kullan = false;

        public Nesne(int sayi, boolean kullan) {
            this.sayi = sayi;
            this.kullan = kullan;
        }
    }
}


