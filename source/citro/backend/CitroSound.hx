package citro.backend;

class CitroSound {
    public var path:String = "";
    public var isPlaying:Bool = false;
    public var looped:Bool = false;
    public var volume:Float = 1.0;
    
    public function new() {}
    public function newPath(path:String):CitroSound {
        this.path = path;
        return this;
    }
    public function play():Void {
        isPlaying = true;
    }
    public function stop():Void {
        isPlaying = false;
    }
    public function update():Void {}
    public static function fromFile(path:String):CitroSound {
        return new CitroSound().newPath(path);
    }
    public function playMusic(path:String, loops:Int = 0, volume:Float = 1.0):Void {
        this.path = path;
        this.looped = loops > 0;
        this.volume = volume;
        isPlaying = true;
    }
}
