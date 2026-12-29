package flixel.tweens;

class FlxTween {
	public static function tween(obj:Dynamic, vars:Dynamic, duration:Float, ease:Dynamic = null):FlxTween {
		return new FlxTween();
	}
	public function start():Void {}
	public function stop():Void {}
}
