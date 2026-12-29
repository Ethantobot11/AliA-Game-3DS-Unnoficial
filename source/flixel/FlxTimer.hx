package flixel;

class FlxTimer {
	public var time:Float = 0;
	public var delay:Float = 0;
	public var callback:Dynamic -> Void;
	public var startDelay:Float = 0;
	public var count:Int = 0;
	public var looping:Bool = false;
	public function new(delay:Float = 0, callback:Dynamic -> Void = null, startDelay:Float = 0) {
		this.delay = delay;
		this.callback = callback;
		this.startDelay = startDelay;
	}
	public function start():Void {}
	public function stop():Void {}
	public function destroy():Void {}
}
