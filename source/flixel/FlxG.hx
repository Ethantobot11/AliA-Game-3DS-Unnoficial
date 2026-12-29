package flixel;

class FlxG {
	public static var width:Int = 400;
	public static var height:Int = 240;
	public static var game:FlxGame;
}

class FlxGame {
	public var state:FlxState;
	public function new(state:FlxState) {
		this.state = state;
	}
}
