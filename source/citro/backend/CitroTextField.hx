package citro.backend;

class CitroTextField {
    public var text:String = "";
    public var textFormat:CitroTextFormat;
    
    public function new() {
    }
    
    public function setTextFormat(format:CitroTextFormat):Void {
        this.textFormat = format;
    }
}

