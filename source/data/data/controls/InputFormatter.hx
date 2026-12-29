package data.controls;

import cpp.UInt32;
import haxe3ds.services.HID.HIDKey;

@:headerInclude("3ds.h")
class InputFormatter
{
	public static function getKeyName(key:UInt32):String
	{
		if (key == 0) return '---';
		if (key == HIDKey.A) return 'A';
		if (key == HIDKey.B) return 'B';
		if (key == HIDKey.X) return 'X';
		if (key == HIDKey.Y) return 'Y';
		if (key == HIDKey.L) return 'L';
		if (key == HIDKey.R) return 'R';
		if (key == HIDKey.ZL) return 'ZL';
		if (key == HIDKey.ZR) return 'ZR';
		if (key == HIDKey.START) return 'Start';
		if (key == HIDKey.SELECT) return 'Select';
		if (key == HIDKey.TOUCH) return 'Touch';
		if (key == HIDKey.DUP) return 'D-Up';
		if (key == HIDKey.DDOWN) return 'D-Down';
		if (key == HIDKey.DLEFT) return 'D-Left';
		if (key == HIDKey.DRIGHT) return 'D-Right';
		if (key == HIDKey.CPAD_UP) return 'Pad Up';
		if (key == HIDKey.CPAD_DOWN) return 'Pad Down';
		if (key == HIDKey.CPAD_LEFT) return 'Pad Left';
		if (key == HIDKey.CPAD_RIGHT) return 'Pad Right';
		if (key == HIDKey.UP) return 'Up';
		if (key == HIDKey.DOWN) return 'Down';
		if (key == HIDKey.LEFT) return 'Left';
		if (key == HIDKey.RIGHT) return 'Right';
		if (key == HIDKey.CSTICK_UP) return 'C-Up';
		if (key == HIDKey.CSTICK_DOWN) return 'C-Down';
		if (key == HIDKey.CSTICK_LEFT) return 'C-Left';
		if (key == HIDKey.CSTICK_RIGHT) return 'C-Right';
		return 'Key ' + key;
	}

	public static function getGamepadName(key:UInt32):String return getKeyName(key);

	public static function getActionName(action:String):String
	{
		var binds = ClientPrefs.keyBinds.get(action);
		if (binds == null || binds.length == 0) return '---';
		return [for (k in binds) getKeyName(k)].join(' / ');
	}
}






















