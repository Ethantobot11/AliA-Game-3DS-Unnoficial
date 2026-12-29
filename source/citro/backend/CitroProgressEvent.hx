package citro.backend;

class CitroProgressEvent extends CitroEvent {
    public static var PROGRESS:String = "progress";
    public var bytesLoaded:Int = 0;
    public var bytesTotal:Int = 0;
    public function new(type:String = PROGRESS, bytesLoaded:Int = 0, bytesTotal:Int = 0) {
        super(type);
        this.bytesLoaded = bytesLoaded;
        this.bytesTotal = bytesTotal;
    }
}

