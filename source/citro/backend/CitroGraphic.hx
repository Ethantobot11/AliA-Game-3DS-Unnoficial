package citro.backend;

import citro.backend.CitroBitmapData;

class CitroGraphic {
	public var persist:Bool = false;
	public var destroyOnNoUse:Bool = false;
	
	public function new() {}
	
	public static function fromBitmapData(bitmap:CitroBitmapData, ?another:Bool = false, ?file:String = null):CitroGraphic {
		return new CitroGraphic();
	}
}
