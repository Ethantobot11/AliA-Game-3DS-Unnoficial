package citro.backend;

class CitroUIWindow {
    public var x:Float = 0;
    public var y:Float = 0;
    public var width:Float = 0;
    public var height:Float = 0;
    public var title:String = "";
    public var visible:Bool = true;
    
    public function new(x:Float = 0, y:Float = 0, w:Float = 0, h:Float = 0, title:String = "") {
        this.x = x;
        this.y = y;
        this.width = w;
        this.height = h;
        this.title = title;
    }
}


