/**
 * *****************************************************************************
 * Copyright (c) 2010-2011 Luaj.org. All rights reserved.
 * <p>
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 * <p>
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 * <p>
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
 * THE SOFTWARE.
 * ****************************************************************************
 */
package org.luaj.vm2.lib;

import org.luaj.vm2.*;

/**
 * Subclass of {@link LibFunction} which implements the lua standard package and
 * module library functions.
 * <p>
 * <h3>Lua Environment Variables</h3>
 * The following variables are available to lua scrips when this library has
 * been loaded:
 * <ul>
 * <li><code>"package.loaded"</code> Lua table of loaded modules.
 * <li><code>"package.path"</code> Search path for lua scripts.
 * <li><code>"package.preload"</code> Lua table of uninitialized preload
 * functions.
 * <li><code>"package.searchers"</code> Lua table of functions that search for
 * object to load.
 * </ul>
 * <p>
 * <h3>Java Environment Variables</h3>
 * These Java environment variables affect the library behavior:
 * <ul>
 * <li><code>"luaj.package.path"</code> Initial value for
 * <code>"package.path"</code>. Default value is <code>"?.lua"</code>
 * </ul>
 * <p>
 * <h3>Loading</h3>
 * Typically, this library is included as part of a call to either
 * {@link org.luaj.vm2.lib.jse.JsePlatform#standardGlobals()} or
 * {@link org.luaj.vm2.lib.jme.JmePlatform#standardGlobals()}
 * <pre> {@code
 * Globals globals = JsePlatform.standardGlobals();
 * System.out.println( globals.get("require").call"foo") );
 * } </pre>
 * <p>
 * To instantiate and use it directly, link it into your globals table via
 * {@link LuaValue#load(LuaValue)} using code such as:
 * <pre> {@code
 * Globals globals = new Globals();
 * globals.load(new JseBaseLib());
 * globals.load(new PackageLib());
 * System.out.println( globals.get("require").call("foo") );
 * } </pre>
 * <h3>Limitations</h3>
 * This library has been implemented to match as closely as possible the
 * behavior in the corresponding library in C. However, the default filesystem
 * search semantics are different and delegated to the bas library as outlined
 * in the {@link BaseLib} and {@link org.luaj.vm2.lib.jse.JseBaseLib}
 * documentation.
 * <p>
 *
 * @see LibFunction
 * @see BaseLib
 * @see org.luaj.vm2.lib.jse.JseBaseLib
 * @see org.luaj.vm2.lib.jse.JsePlatform
 * @see org.luaj.vm2.lib.jme.JmePlatform
 * @see <a href="http://www.lua.org/manual/5.2/manual.html#6.3">Lua 5.2 Package
 * Lib Reference</a>
 */
public class tfm extends TwoArgFunction {

    /**
     * The default value to use for package.path. This can be set with the
     * system property <code>"luaj.package.path"</code>, and is
     * <code>"?.lua"</code> by default.
     */
    /**
     * The globals that were used to load this library.
     */
    Globals globals;

    /**
     * The table for this package.
     */
    LuaTable package_;

    private L_Room room;

    public tfm(L_Room room) {

        this.room = room;
    }

    /**
     * Perform one-time initialization on the library by adding package
     * functions to the supplied environment, and returning it as the return
     * value. It also creates the package.preload and package.loaded tables for
     * use by other libraries.
     *
     * @param modname the module name supplied if this is loaded via 'require'.
     * @param env     the environment to load into, typically a Globals instance.
     */
    public LuaValue call(LuaValue modname, LuaValue env) {

        package_ = new LuaTable();
        // Module API enums are per environment: scripts may modify their own
        // tables without changing the constants seen by another room.
        LuaTable enums = new LuaTable();
        enums.set("bonus", constants("point=0 speed=1 death=2 spring=3 booster=5 electricArc=6"));
        enums.set("emote", constants("dance=0 laugh=1 cry=2 kiss=3 angry=4 clap=5 sleep=6 facepaw=7 sit=8 confetti=9 flag=10 marshmallow=11 selfie=12 highfive=13 highfive_1=14 highfive_2=15 partyhorn=16 hug=17 hug_1=18 hug_2=19 jigglypuff=20 kissing=21 kissing_1=22 kissing_2=23 carnaval=24 rockpaperscissors=25 rockpaperscissors_1=26 rockpaperscissor_2=27"));
        enums.set("ground", constants("wood=0 ice=1 trampoline=2 lava=3 chocolate=4 earth=5 grass=6 sand=7 cloud=8 water=9 stone=10 snow=11 rectangle=12 circle=13 invisible=14 web=15 yellowGrass=17 pinkGrass=18 acid=19"));
        enums.set("particle", constants("whiteGlitter=0 blueGlitter=1 orangeGlitter=2 cloud=3 dullWhiteGlitter=4 heart=5 bubble=6 tealGlitter=9 spirit=10 yellowGlitter=11 ghostSpirit=12 redGlitter=13 waterBubble=14 plus1=15 plus10=16 plus12=17 plus14=18 plus16=19 meep=20 redConfetti=21 greenConfetti=22 blueConfetti=23 yellowConfetti=24 diagonalRain=25 curlyWind=26 wind=27 rain=28 star=29 littleRedHeart=30 littlePinkHeart=31 daisy=32 bell=33 egg=34 projection=35 mouseTeleportation=36 shamanTeleportation=37 lollipopConfetti=38 yellowCandyConfetti=39 pinkCandyConfetti=40"));
        enums.set("shamanObject", constants("arrow=0 littleBox=1 box=2 littleBoard=3 board=4 ball=6 trampoline=7 anvil=10 cannon=17 bomb=23 orangePortal=26 blueBalloon=28 redBalloon=29 greenBalloon=30 yellowBalloon=31 rune=32 chicken=33 snowBall=34 cupidonArrow=35 apple=39 sheep=40 littleBoardIce=45 littleBoardChocolate=46 iceCube=54 cloud=57 bubble=59 tinyBoard=60 companionCube=61 stableRune=62 balloonFish=65 longBoard=67 triangle=68 sBoard=69 paperPlane=80 rock=85 pumpkinBall=89 tombstone=90 paperBall=95"));
        package_.set("enum", enums);
        env.set("tfm", package_);
        env.set("print", new print());

        return env;
    }

    private static LuaTable constants(String definitions) {
        LuaTable result = new LuaTable();
        for (String definition : definitions.split(" ")) {
            String[] pair = definition.split("=");
            result.set(pair[0], Integer.parseInt(pair[1]));
        }
        return result;
    }

    final class print extends VarArgFunction {

        public Varargs invoke(Varargs args) {
            try {
                StringBuilder message = new StringBuilder();
                for (int i = 1; i <= args.narg(); i++) {
                    if (i > 1) message.append('\t');
                    message.append(envToString(args.arg(i)));
                }
                String mes = message.toString();
                room.sendLuaMessage(mes);
            } catch (LuaError er) {
                room.sendError(er);
            }
            return LuaValue.NIL;
        }
    }

    private String envToString(LuaValue value) {
        // tostring respects a script's __tostring metamethod, unlike the
        // diagnostic Varargs.tojstring() representation.
        if (room.global != null) return room.global.get("tostring").call(value).tojstring();
        return value.tojstring();
    }

}
