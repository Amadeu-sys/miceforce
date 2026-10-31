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
public class map_err extends base_old {

    public map_err(PlayerConnection client, int type) throws IOException {
        super((byte) 16, (byte) 4, client);
        this.objects = new Object[]{type};

    }

}
