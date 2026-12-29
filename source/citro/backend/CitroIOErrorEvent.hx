package citro.backend;

class CitroIOErrorEvent extends CitroEvent {
	public static var IO_ERROR:String = "ioError";
	public function new(type:String = IO_ERROR) {
		super(type);
	}
}














