package;

import g2x.G2;
import g2x.G2Game;
import g2x.G2State;
import g2x.G2Sprite;
import g2x.G2Text;
import backend.ClientPrefs;
import backend.CrashHandler;
import states.TitleState;

class Main {
	public static function main():Void {
		CrashHandler.init();

		if (ClientPrefs.data == null) {
			ClientPrefs.data = new ClientPrefs();
		}

		ClientPrefs.init();

		try {
			G2Game.start(new TitleState());
		} catch (e:Dynamic) {
			CrashHandler.logException(e, "Uncaught Fatal Exception in Main Game Loop!");
		}
	}
}
