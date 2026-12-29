package flixel;

class FlxGroup extends FlxObject {
	public var members:Array<FlxObject> = [];
	public function new() {
		super();
	}
	public function add(member:FlxObject):Void {
		members.push(member);
	}
	public function update():Void {
		for (m in members) m.update();
	}
	public function draw():Void {
		for (m in members) m.draw();
	}
	public function destroy():Void {
		members = [];
	}
}
