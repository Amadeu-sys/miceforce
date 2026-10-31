/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package mfserver.data_out;

import mfserver.net.PlayerConnection;

import java.io.IOException;

/**
 * @author sevendr
 */
public class GetCheese extends base {
    public GetCheese(PlayerConnection client) throws IOException {
        this(client.kullanici.code);
        client.hasCheese = true;

    }
    public GetCheese(int code) throws IOException {
        super();
        this.buf = mfserver.main.MFServer.getStream();
        this.buf.writeByte(144);
        this.buf.writeByte(6);
        this.buf.writeInt(code);
        this.buf.writeBoolean(true);


    }
}
