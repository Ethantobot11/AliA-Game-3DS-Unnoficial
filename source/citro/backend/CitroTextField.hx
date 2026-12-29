package citro.backend;

class CitroCitroTextField {
    public var text:String = "";
    public var textFormat:CitroTextFormat;
    
    public function new() {
    }
    
    public function setTextFormat(format:CitroTextFormat):Void {
        this.textFormat = format;
    }
}

