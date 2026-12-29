package citro.backend;

class CitroUISlider {
    public var x:Float = 0;
    public var y:Float = 0;
    public var width:Float = 0;
    public var height:Float = 0;
    public var value:Float = 0;
    public var min:Float = 0;
    public var max:Float = 1;
    
    public function new(x:Float = 0, y:Float = 0, w:Float = 0, h:Float = 0, value:Float = 0) {
        this.x = x;
        this.y = y;
        this.width = w;
        this.height = h;
        this.value = value;
    }
}


