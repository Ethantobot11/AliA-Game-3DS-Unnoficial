package flixel;

class FlxSprite extends FlxObject {
	public function new(x:Float = 0, y:Float = 0) {
		super();
		this.x = x;
		this.y = y;
	}
	public function loadGraphic(graphic:Dynamic, animated:Bool = false):Bool {
		return true;
	}
	public function setFrame(frame:Int):Void {}
}
