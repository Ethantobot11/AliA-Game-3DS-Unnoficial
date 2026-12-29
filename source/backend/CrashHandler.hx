package backend;

class CrashHandler {
    public static function init():Void {}
    public static function logException(e:Dynamic, context:String = "Exception"):Void {
        trace("CRASH [" + context + "]: " + Std.string(e));
    }
}























