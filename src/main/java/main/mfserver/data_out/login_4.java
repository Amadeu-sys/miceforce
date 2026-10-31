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
public class login_4 extends base {

    public login_4(PlayerConnection client) throws IOException {
        super((byte) 16, (byte) 9, client);
        this.buf.writeByte(8);
        this.buf.writeByte(0);

    }

}
