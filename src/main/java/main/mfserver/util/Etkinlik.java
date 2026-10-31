package mfserver.util;

import java.util.HashMap;
import java.util.HashSet;

/**
 * Created by sevendr on 6.06.2017.
 */
public class Etkinlik {
    public int id = 20;
    public int tarih;
    /** Optional administrator-assigned Lua achievement code. */
    public String achievementCode;

    public String adventurePointKey() {
        return id + "_" + tarih;
    }
    public HashSet<Integer> unvanlar = new HashSet<>();
    public HashMap<Integer, Integer> rozetler = new HashMap<>();
    public HashSet<Integer> kalintilar = new HashSet<>();

}
