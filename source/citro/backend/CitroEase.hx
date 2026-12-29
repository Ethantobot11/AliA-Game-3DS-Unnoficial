package citro.backend;

class CitroEase {
	public static var linear:Dynamic -> Float = function(v:Float) return v;
	public static var quadIn:Dynamic -> Float = function(v:Float) return v * v;
	public static var quadOut:Dynamic -> Float = function(v:Float) return 1 - (1 - v) * (1 - v);
	public static var quadInOut:Dynamic -> Float = function(v:Float) return v < 0.5 ? 2 * v * v : 1 - Math.pow(-2 * v + 2, 2) / 2;
}
