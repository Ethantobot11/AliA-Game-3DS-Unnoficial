package citro.backend;

class CitroUITabMenu {
    public var x:Float = 0;
    public var y:Float = 0;
    public var width:Float = 0;
    public var height:Float = 0;
    public var tabs:Array<String> = [];
    public var selectedTab:Int = 0;
    
    public function new(x:Float = 0, y:Float = 0, w:Float = 0, h:Float = 0) {
        this.x = x;
        this.y = y;
        this.width = w;
        this.height = h;
    }
}


