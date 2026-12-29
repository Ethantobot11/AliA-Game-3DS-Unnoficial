package data.debug;

/**
 * 3DS compatibility shim. Discord Rich Presence does not exist on Nintendo 3DS;
 * every method is a safe no-op so existing call sites keep compiling.
 */
class DiscordClient
{
	public static var isInitialized:Bool = false;
	public static var clientID(default, set):String = "1541971598008000613";

	public static function check():Void {}
	public static function prepare():Void {}
	public static function shutdown():Void { isInitialized = false; }
	public static function initialize():Void {}
	public static function changePresence(?details:String = 'In the Menus', ?state:Null<String>, ?smallImageKey:String, ?hasStartTimestamp:Bool, ?endTimestamp:Float):Void {}
	public static function updatePresence():Void {}
	public static function resetClientID():Void clientID = "1541971598008000613";

	static function set_clientID(newID:String):String return clientID = newID;

	#if MODS_ALLOWED
	public static function loadModRPC():Void {}
	#end
}






















