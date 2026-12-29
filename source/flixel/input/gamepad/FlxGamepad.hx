package flixel.input.gamepad;

class FlxGamepad {
	public var button:Array<FlxGamepadButton> = [];
	public function new() {
		for (i in 0...16) button.push(new FlxGamepadButton());
	}
	public function justPressed(buttonID:Int):Bool {
		if (buttonID >= 0 && buttonID < button.length)
			return button[buttonID].justPressed;
		return false;
	}
}

class FlxGamepadMapping {
	public var map:Map<Int, Int> = new Map();
}
