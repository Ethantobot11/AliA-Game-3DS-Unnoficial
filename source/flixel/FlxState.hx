package flixel;

class FlxState {
	public var members:Array<FlxObject> = [];
	public function new() {}
	public function create():Void {}
	public function update():Void {
		for (m in members) m.update();
	}
	public function destroy():Void {}
}
