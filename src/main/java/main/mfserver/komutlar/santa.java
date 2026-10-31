package mfserver.komutlar;

import mfserver.main.MFServer;
import mfserver.net.PlayerConnection;

import java.io.IOException;

public class santa extends temel {
    public santa(){
        super("santa");
    }

    public void isle(PlayerConnection client, String[] args) throws IOException {
        client.sendPacket(MFServer.pack_old(26, 12, new Object[]{"http://mp3.miceforce.com/nlR0MkrRklg"} ));
        client.giveTitleforMusic(4052, 240);

    }
}
