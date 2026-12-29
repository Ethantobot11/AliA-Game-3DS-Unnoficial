package citro.backend;

class CitroSound {
    public function new() {}
    public function play():Void {}
    public function stop():Void {}
    public function fromFile(path:String):CitroSound {
        return new CitroSound();
    }
    public function playMusic(path:String, loops:Int = 0, volume:Float = 1.0):Void {}
}

