package citro.backend;

class CitroKeyboardEvent extends CitroEvent {
    public static var KEY_DOWN:String = "keyDown";
    public static var KEY_UP:String = "keyUp";
    public var keyCode:Int = 0;
    public function new(type:String = KEY_DOWN, keyCode:Int = 0) {
        super(type);
        this.keyCode = keyCode;
    }
}

