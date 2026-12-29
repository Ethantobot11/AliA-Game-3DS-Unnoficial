package citro.backend;

import citro.object.CitroText;
class CitroTextEvent extends CitroEvent {
	public static var TEXT_INPUT:String = "textInput";
	public var text:String = "";
	public function new(type:String = TEXT_INPUT, text:String = "") {
		super(type);
		this.text = text;
	}
}
















