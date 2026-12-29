package citro.backend;

class CitroUIButton extends CitroButton {
	public var label:String = "";
	public function new(x:Float = 0, y:Float = 0, w:Float = 0, h:Float = 0, label:String = "") {
		super(x, y, w, h, label);
		this.label = label;
	}
}













