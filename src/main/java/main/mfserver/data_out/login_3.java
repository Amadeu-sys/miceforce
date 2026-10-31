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
public class login_3 extends base {

    public login_3(PlayerConnection client) throws IOException {
        super((byte) 100, (byte) 6, client);
        this.buf.writeShort(0);
        this.buf.writeByte(0);

    }

}
