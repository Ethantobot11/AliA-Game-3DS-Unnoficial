package citro.backend;

import citro.CitroG;
class CitroGamepadManager {
	public static var gamepads:Array<CitroGamepad> = [];
	public static function getGamepad(index:Int):CitroGamepad {
		if (index >= 0 && index < gamepads.length) return gamepads[index];
		return null;
	}
}
























