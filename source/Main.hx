package;

import citro.CitroGame;
import citro.CitroG;
import data.backend.ClientPrefs;
import data.controls.Controls;
import data.debug.CrashHandler;
import data.debug.FPSCounter;
import states.TitleState;

#if ACHIEVEMENTS_ALLOWED
import data.backend.Achievements;
#end
@:headerInclude("3ds.h")
class Main
{
	public static var fpsVar:FPSCounter;
	public static final platform:String = "3DS";

	public static function main():Void
	{
		CrashHandler.init();
		ClientPrefs.loadDefaultKeys();
		ClientPrefs.loadPrefs();
		Controls.instance = new Controls();

		#if ACHIEVEMENTS_ALLOWED
		Achievements.load();
		#end

		fpsVar = new FPSCounter();
		fpsVar.visible = ClientPrefs.data.showFPS;
		CitroG.globalOverlay = fpsVar;

		CitroGame.start(new TitleState());
	}
}






















