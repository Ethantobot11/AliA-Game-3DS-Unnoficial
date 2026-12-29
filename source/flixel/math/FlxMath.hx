package flixel.math;

class FlxMath {
	public static function lerp(start:Float, end:Float, f:Float):Float {
		return start + (end - start) * f;
	}
}
