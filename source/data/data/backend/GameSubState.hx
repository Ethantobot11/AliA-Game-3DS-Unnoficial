package data.backend;

import citro.state.CitroSubState;
class GameSubState extends CitroSubState
{
	public static var instance:GameSubState;

	public function new() {
		super();
		instance = this;
	}

	override public function update(delta:Int) {
		super.update(delta);
	}
}























