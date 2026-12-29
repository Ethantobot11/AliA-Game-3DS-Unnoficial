package openfl.text;

class TextField {
	public var text:String = "";
	public var textFormat:TextFormat;
	public function new() {}
	public function setTextFormat(format:TextFormat):Void {
		this.textFormat = format;
	}
}

class TextFormat {
	public var font:String = "";
	public var size:Int = 0;
	public var color:Int = 0;
	public function new(font:String = "", size:Int = 0, color:Int = 0) {
		this.font = font;
		this.size = size;
		this.color = color;
	}
}
