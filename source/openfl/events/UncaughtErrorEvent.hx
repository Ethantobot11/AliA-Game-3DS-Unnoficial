package openfl.events;

class UncaughtErrorEvent {
	public static var UNCAUGHT_ERROR:String = "uncaughtError";
	public function new(type:String, bubbles:Bool = false, cancelable:Bool = false) {}
}

class ErrorEvent {
	public static var ERROR:String = "error";
	public function new(type:String, bubbles:Bool = false, cancelable:Bool = false) {}
}
