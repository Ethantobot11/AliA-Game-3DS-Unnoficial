package flixel.group;

class FlxGroup {
	public var members:Array<Dynamic> = [];
	public function new() {}
	public function add(member:Dynamic):Void {
		members.push(member);
	}
	public function update():Void {}
	public function draw():Void {}
	public function destroy():Void {}
	public class FlxTypedGroup {
		public function new() {}
	}
}
