package data.backend;

import citro.CitroSave;
import cpp.UInt32;
import haxe3ds.services.HID.HIDKey;
import citro.CitroG;

@:structInit class SaveVariables
{
	public var controlsColor:String = 'Yellow';
	public var controlsSize:Int = 1;
	public var controlsAlpha:Float = 0;
	public var vibration:Bool = false;

	public var antialiasing:Bool = false;
	public var debugSecret:Bool = false;
	public var timeType:String = "0'00''00";

	public var hitboxPos:Bool = true;
	public var dynamicColors:Bool = true;

	public var extraButtons:String = 'NONE';
	public var autoPause:Bool = true;
	public var screensaver:Bool = false;
	public var wideScreen:Bool = false;
	public var hitboxType:String = "Gradient";

	public var vsync:Bool = true;
	public var downscroll:Bool = false;
	public var gameOverVibration:Bool = false;

	public var gameplaySettings:Map<String, Dynamic> = [
		'timeLimit' => true,
		'debugMode' => false,
		'infiniteLife' => false,
		'infinitePower' => false,
	];
	public var safeFrames:Float = 10;
	public var showFPS:Bool = true;
	public var flashing:Bool = true;
	public var customFPSFont:Bool = true;
	public var shaders:Bool = true;
	public var cacheOnGPU:Bool = true;
	public var framerate:Int = 60;
	public var checkForUpdates:Bool = true;
	public var themes:String = 'Normal';

	public var discordRPC:Bool = false;
	public var loadingScreen:Bool = true;
}

/**
 * Pure Citro preferences. Binds are HID key masks; saves go through CitroSave
 * (sdmc:/Ali-A_Game/savedata/global/save.json). Volume is the hardware slider,
 * so volume keybinds no longer exist (kept as no-ops for compatibility).
 */
@:headerInclude("3ds.h")
class ClientPrefs
{
	public static var data:SaveVariables = {};
	public static var defaultData:SaveVariables = {};

	public static var keyBinds:Map<String, Array<UInt32>> = [
		'game_up' => [HIDKey.UP],
		'game_left' => [HIDKey.LEFT],
		'game_down' => [HIDKey.DOWN],
		'game_right' => [HIDKey.RIGHT],

		'ui_up' => [HIDKey.UP],
		'ui_left' => [HIDKey.LEFT],
		'ui_down' => [HIDKey.DOWN],
		'ui_right' => [HIDKey.RIGHT],

		'accept' => [HIDKey.A],
		'back' => [HIDKey.B],
		'pause' => [HIDKey.START, HIDKey.SELECT],
		'jump' => [HIDKey.A, HIDKey.B],
		'power' => [HIDKey.X, HIDKey.R]
	];

	public static var defaultKeys:Map<String, Array<UInt32>> = null;

	static function copyBinds(src:Map<String, Array<UInt32>>):Map<String, Array<UInt32>>
	{
		var out = new Map<String, Array<UInt32>>();
		for (k in src.keys()) out.set(k, src.get(k).copy());
		return out;
	}

	public static function loadDefaultKeys():Void defaultKeys = copyBinds(keyBinds);

	public static function resetKeys(?controller:Null<Bool> = null):Void
	{
		if (defaultKeys != null) keyBinds = copyBinds(defaultKeys);
	}

	public static function clearInvalidKeys(key:String):Void
	{
		var bind = keyBinds.get(key);
		while (bind != null && bind.contains(0)) bind.remove(0);
	}

	public static function mapToObject(map:Map<String, Dynamic>):Dynamic
	{
		var obj:Dynamic = {};
		for (k in map.keys()) Reflect.setField(obj, k, map.get(k));
		return obj;
	}

	public static function objectToMap(obj:Dynamic, ?into:Map<String, Dynamic>):Map<String, Dynamic>
	{
		var map = into != null ? into : new Map<String, Dynamic>();
		if (obj != null)
			for (k in Reflect.fields(obj)) map.set(k, Reflect.field(obj, k));
		return map;
	}

	public static function saveSettings():Void
	{
		var prefs:Dynamic = {};
		for (key in Reflect.fields(data))
			if (key != 'gameplaySettings') Reflect.setField(prefs, key, Reflect.field(data, key));
		Reflect.setField(prefs, 'gameplaySettings', mapToObject(data.gameplaySettings));

		CitroG.save.data.prefs = prefs;
		CitroG.save.data.keyBinds = mapToObject(cast keyBinds);
		CitroG.save.data.volume = CitroG.sound.volume;
		CitroG.save.data.mute = CitroG.sound.muted;

		#if ACHIEVEMENTS_ALLOWED
		Achievements.save();
		#end

		CitroG.save.flush();
	}

	public static function loadPrefs():Void
	{
		#if ACHIEVEMENTS_ALLOWED
		Achievements.load();
		#end

		var prefs:Dynamic = CitroG.save.data.prefs;
		if (prefs != null)
		{
			for (key in Reflect.fields(data))
				if (key != 'gameplaySettings' && Reflect.hasField(prefs, key))
					Reflect.setField(data, key, Reflect.field(prefs, key));

			var savedSettings:Dynamic = Reflect.field(prefs, 'gameplaySettings');
			if (savedSettings != null)
				for (k in Reflect.fields(savedSettings))
					data.gameplaySettings.set(k, Reflect.field(savedSettings, k));
		}

		CitroG.targetFps = data.framerate > 0 ? data.framerate : 60;
		if (Main.fpsVar != null) Main.fpsVar.visible = data.showFPS;

		if (CitroG.save.data.volume != null) CitroG.sound.volume = CitroG.save.data.volume;
		if (CitroG.save.data.mute != null) CitroG.sound.muted = CitroG.save.data.mute;

		var savedBinds:Dynamic = CitroG.save.data.keyBinds;
		if (savedBinds != null)
		{
			for (action in Reflect.fields(savedBinds))
			{
				if (!keyBinds.exists(action)) continue;
				var raw:Array<Dynamic> = cast Reflect.field(savedBinds, action);
				if (raw == null) continue;
				var keys:Array<UInt32> = [];
				for (v in raw) keys.push(Std.int(v));
				keyBinds.set(action, keys);
			}
		}
	}

	inline public static function getGameplaySetting(name:String, defaultValue:Dynamic = null, ?customDefaultValue:Bool = false):Dynamic
	{
		if (!customDefaultValue) defaultValue = defaultData.gameplaySettings.get(name);
		return data.gameplaySettings.exists(name) ? data.gameplaySettings.get(name) : defaultValue;
	}
	public static function reloadVolumeKeys():Void {}
	public static function toggleVolumeKeys(?turnOn:Bool = true):Void {}
}























