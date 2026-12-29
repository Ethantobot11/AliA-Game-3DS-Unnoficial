package data.backend;

import citro.state.CitroState;
import citro.state.CitroSubState;
import citro.CitroG;

class GameState extends CitroState
{
	public static var timePassedOnState:Float = 0;

	override public function create() {
		super.create();
		timePassedOnState = 0;
	}

	override public function update(delta:Int) {
		timePassedOnState += delta / 1000.0;
		super.update(delta);
	}

	public static function switchState(nextState:CitroState) {
		CitroG.switchState(nextState);
	}

	public static function resetState() {
		CitroG.switchState(CitroG.state);
	}
}






















