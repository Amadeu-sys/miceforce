package mfserver.komutlar;

import mfserver.net.PlayerConnection;
import mfserver.main.MFServer;

import java.io.IOException;

public class settings extends temel {
    public settings(){
        super("settings");
    }

    public void isle(PlayerConnection client, String[] args) throws IOException {
        client.kullanici.disableSettings = !client.kullanici.disableSettings;
        if (MFServer.colKullanici != null) {
            try {
                client.kullanici.updateOne("code", "disableSettings");
            } catch (ReflectiveOperationException ex) {
                throw new IOException("No se pudo guardar la visibilidad del botón de ajustes", ex);
            }
        }
        client.sendSettingsButton();
    }
}
