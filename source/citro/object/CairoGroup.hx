package citro.object;

class CairoGroup extends CairoObject {
	public var members:Array<CairoObject> = [];
	public function new() {
		super();
		members = [];
	}
	public function add(member:CairoObject):Void {
		members.push(member);
	}
	public function remove(member:CairoObject):Void {
		members.remove(member);
	}
	public function clear():Void {
		members = [];
	}
	public function update():Void {}
	public function draw():Void {}
}
