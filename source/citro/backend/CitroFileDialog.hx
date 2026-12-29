package citro.backend;

class CitroFileDialog {
	public var title:String = "";
	public var fileTypes:Array<String> = [];
	public function new(title:String = "") {
		this.title = title;
	}
	public function showDialog(callback:String -> Void):Void {}
}















