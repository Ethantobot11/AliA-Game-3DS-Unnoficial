package citro.backend;

class CairoBitmapData {
    public var width:Int = 0;
    public var height:Int = 0;
    public var image:Dynamic = null;
    public function new(?width:Int, ?height:Int) {
        if (width != null) this.width = width;
        if (height != null) this.height = height;
    }
    public function lock():Void {}
    public function unlock():Void {}
    public function getPixel32(x:Int, y:Int):Int {
        return 0;
    }
    public function dispose():Void {}
    public function disposeImage():Void {}
    public static function fromFile(path:String):CairoBitmapData {
        return new CairoBitmapData();
    }
    public static function fromTexture(texture:CairoRectangleTexture):CairoBitmapData {
        return new CairoBitmapData();
    }
}
