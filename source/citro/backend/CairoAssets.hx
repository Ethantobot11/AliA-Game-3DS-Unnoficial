package citro.backend;

import haxe.io.Path;

class CairoAssets {
	public static var libraries:Map<String, Dynamic> = new Map();
	public static var list:Array<String> = [];

	public static function exists(path:String, ?type:CairoAssetType):Bool {
		return false;
	}

	public static function getBitmapData(path:String):CairoBitmapData {
		return new CairoBitmapData();
	}

	public static function getSound(path:String):CairoSound {
		return new CairoSound(path);
	}
}
