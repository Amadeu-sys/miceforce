/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package org.luaj.vm2.lib;

/**
 * @author sevendr
 */

import org.luaj.vm2.Varargs;

public class LimiterLib extends DebugLib {

    public L_Room room;


    public LimiterLib(L_Room room) {
        this.room = room;
    }

    private void checkCall() {
        if (room.get_interrupted()) throw new ScriptInterruptException();
        if (callstack().calls >= 256) throw new org.luaj.vm2.LuaError("Lua call depth exceeds 256");
    }

    @Override public void onCall(org.luaj.vm2.LuaFunction function) {
        checkCall(); super.onCall(function);
    }

    @Override public void onCall(org.luaj.vm2.LuaClosure closure, Varargs args, org.luaj.vm2.LuaValue[] stack) {
        checkCall(); super.onCall(closure, args, stack);
    }

    @Override
    public void onInstruction(int pc, Varargs v, int top) {
        if (room.get_interrupted()) {
            throw new ScriptInterruptException();
        }
        super.onInstruction(pc, v, top);
    }

    public static class ScriptInterruptException extends RuntimeException {
    }
}
