package openfl.utils;

class Assets {
	public static function getSound(path:String):Dynamic {
		return null;
	}
	public static function getText(path:String):String {
		return "";
	}
	public static function getBitmapData(path:String):Dynamic {
		return null;
	}
	public static function exists(path:String):Bool {
		return false;
	}
	public static function loadBitmapData(path:String, onLoad:Dynamic -> Void):Void {
		if (onLoad != null) onLoad(null);
	}
}
