package citro.backend;

import citro.CitroG;
class CitroGamepad {
	public var button:Array<CitroGamepadButton> = [];
	public function new() {
		for (i in 0...16) button.push(new CitroGamepadButton());
	}
	public function justPressed(buttonID:Int):Bool {
		if (buttonID >= 0 && buttonID < button.length)
			return button[buttonID].justPressed;
		return false;
	}
}
























