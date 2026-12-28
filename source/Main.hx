package;

import haxe3ds.services.RomFS;
import citro.CitroGame;
import citro.CitroG;
import backend.ClientPrefs;
import backend.CrashHandler;
import states.TitleState;

class Main {
    public static function main():Void {
        RomFS.init();
        CrashHandler.init();

        if (CitroG.save.data == null) {
            CitroG.save.data = {};
        }

        ClientPrefs.init();

        try {
            CitroGame.start(new TitleState());
        } catch (e:Dynamic) {
            CrashHandler.logException(e, "Uncaught Fatal Exception in Main Game Loop!");
        }
    }
}
