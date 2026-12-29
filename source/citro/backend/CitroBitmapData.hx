package citro.backend;

class CitroBitmapData {
    public var width:Int = 0;
    public var height:Int = 0;
    public function lock():Void {}
    public function unlock():Void {}
    public function getPixel32(x:Int, y:Int):Int {
        return 0;
    }
    public static function fromFile(path:String):CitroBitmapData {
        return new CitroBitmapData();
    }
}
