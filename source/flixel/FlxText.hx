package flixel;

class FlxText extends FlxObject {
	public var text:String = "";
	public var size:Int = 8;
	public var color:Int = 0xFFFFFF;
	public function new(x:Float = 0, y:Float = 0, width:Float = 0, text:String = "") {
		super(x, y);
		this.text = text;
	}
	public function setFormat(font:Dynamic = null, size:Int = 8, color:Int = 0xFFFFFF):Void {
		this.size = size;
		this.color = color;
	}
}
