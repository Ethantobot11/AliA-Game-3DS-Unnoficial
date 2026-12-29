package citro.backend;

class CitroMath {
	public static function lerp(start:Float, end:Float, f:Float):Float {
		return start + (end - start) * f;
	}
	public static function random(min:Int, max:Int):Int {
		return Math.floor(Math.random() * (max - min)) + min;
	}
	public static function clamp(value:Float, min:Float, max:Float):Float {
		if (value < min) return min;
		if (value > max) return max;
		return value;
	}
}















