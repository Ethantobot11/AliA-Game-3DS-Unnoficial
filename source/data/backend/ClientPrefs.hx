package data.backend;

import citro.CitroG;
import citro.backend.CitroKey;
import citro.backend.CitroGamepadInputID;
import mobile.data.MobileInputID;

import states.TitleState;

#if mobile
import mobile.data.debug.Vibration;
#end

@:structInit class SaveVariables {
	public var controlsColor:String = 'Yellow';
	public var controlsSize:Int = 1;
	public var controlsAlpha:Float = CitroG.onMobile ? 0.6 : 0;
	public var vibration:Bool = true;

	public var antialiasing:Bool = false;
	public var debugSecret:Bool = false;
	public var timeType:String = "0'00''00";

	#if android
	public var storageType:String = 'EXTERNAL_DATA';
	#end

	public var hitboxPos:Bool = true;
	public var dynamicColors:Bool = true;

	public var extraButtons:String = 'NONE';
	public var autoPause:Bool = true;
	public var screensaver:Bool = false;
	public var wideScreen:Bool = false;

	#if android
	public var pauseButton:Bool = true;
	#end

	public var hitboxType:String = "Gradient";

	public var vsync:Bool = false;
	public var downscroll:Bool = false;
	public var gameOverVibration:Bool = false;

	public var gameplaySettings:Map<String, Dynamic> = [
		'timeLimit' => true,
		'debugMode' => false,
		'infiniteLife' => false,
		'infinitePower' => false,
	];
	public var safeFrames:Float = 10;
	public var showFPS:Bool = false;
	public var flashing:Bool = true;
	public var shaders:Bool = true;
	public var cacheOnGPU:Bool = #if !switch false #else true #end;
	public var framerate:Int = 60;
	public var checkForUpdates:Bool = true;
	public var themes:String = 'Normal';

	public var discordRPC:Bool = true;
	public var loadingScreen:Bool = true;
}

class ClientPrefs {
	public static var data:SaveVariables = {};
	public static var defaultData:SaveVariables = {};

	public static var keyBinds:Map<String, Array<CitroKey>> = [
		'game_up' => [W, UP],
		'game_left' => [A, LEFT],
		'game_down' => [S, DOWN],
		'game_right' => [D, RIGHT],

		'ui_up' => [W, UP],
		'ui_left' => [A, LEFT],
		'ui_down' => [S, DOWN],
		'ui_right' => [D, RIGHT],

		'accept' => [Z, SPACE, ENTER],
		'back' => [X, ESCAPE],
		'pause' => [ENTER, ESCAPE],

		'volume_mute' => [ZERO],
		'volume_down' => [MINUS],
		'volume_up' => [PLUS],

		'fullscreen' => [F11]
	];
	public static var gamepadBinds:Map<String, Array<CitroGamepadInputID>> = [
		'game_up' => [DPAD_UP, Y],
		'game_left' => [DPAD_LEFT, X],
		'game_down' => [DPAD_DOWN, A],
		'game_right' => [DPAD_RIGHT, B],

		'ui_up' => [DPAD_UP, LEFT_STICK_DIGITAL_UP],
		'ui_left' => [DPAD_LEFT, LEFT_STICK_DIGITAL_LEFT],
		'ui_down' => [DPAD_DOWN, LEFT_STICK_DIGITAL_DOWN],
		'ui_right' => [DPAD_RIGHT, LEFT_STICK_DIGITAL_RIGHT],

		'accept' => [A, START],
		'back' => [B],
		'pause' => [START],
	];

	#if mobile
	public static var mobileBinds:Map<String, Array<MobileInputID>> = [
		'game_up' => [W, UP],
		'game_left' => [A, LEFT],
		'game_down' => [S, DOWN],
		'game_right' => [D, RIGHT],

		'ui_up' => [W, UP],
		'ui_left' => [A, LEFT],
		'ui_down' => [S, DOWN],
		'ui_right' => [D, RIGHT],

		'accept' => [JUMP, A],
		'jump' => [JUMP, Z],
		'power' => [POWER, C],
		'back' => [BACK_M, B],
		'pause' => [PAUSE, P],
	];
	public static var defaultMobileBinds:Map<String, Array<MobileInputID>> = null;
	#end

	public static var defaultKeys:Map<String, Array<CitroKey>> = null;
	public static var defaultButtons:Map<String, Array<CitroGamepadInputID>> = null;

	public static function resetKeys(controller:Null<Bool> = null)
	{
		if (controller != true)
			for (key in keyBinds.keys())
				if (defaultKeys.exists(key))
					keyBinds.set(key, defaultKeys.get(key).copy());

		if (controller != false)
			for (button in gamepadBinds.keys())
				if (defaultButtons.exists(button))
					gamepadBinds.set(button, defaultButtons.get(button).copy());

		#if mobile
		if (controller == null)
			for (bind in mobileBinds.keys())
				if (defaultMobileBinds.exists(bind))
					mobileBinds.set(bind, defaultMobileBinds.get(bind).copy());
		#end
	}

	public static function clearInvalidKeys(key:String)
	{
		var keyBind:Array<CitroKey> = keyBinds.get(key);
		var gamepadBind:Array<CitroGamepadInputID> = gamepadBinds.get(key);
		#if mobile
		var mobileBind:Array<MobileInputID> = mobileBinds.get(key);
		#end
		while (keyBind != null && keyBind.contains(NONE)) keyBind.remove(NONE);
		while (gamepadBind != null && gamepadBind.contains(NONE)) gamepadBind.remove(NONE);
		#if mobile
		while (mobileBind != null && mobileBind.contains(NONE)) mobileBind.remove(NONE);
		#end
	}

	public static function loadDefaultKeys()
	{
		defaultKeys = keyBinds.copy();
		defaultButtons = gamepadBinds.copy();
		#if mobile
		defaultMobileBinds = mobileBinds.copy();
		#end
	}

	public static function saveSettings()
	{
		for (key in Reflect.fields(data))
			Reflect.setField(CitroG.save.data, key, Reflect.field(data, key));

		#if ACHIEVEMENTS_ALLOWED
		Achievements.save();
		#end
		CitroG.save.flush();

		var save:CitroSave = new CitroSave();
		save.bind('controls_v3', CoolUtil.getSavePath());
		save.data.keyboard = keyBinds;
		save.data.gamepad = gamepadBinds;
		#if mobile
		save.data.mobile = mobileBinds;
		#end
		save.flush();
	}

	public static function loadPrefs()
	{
		#if ACHIEVEMENTS_ALLOWED
		Achievements.load();
		#end

		for (key in Reflect.fields(data))
			if (key != 'gameplaySettings' && Reflect.hasField(CitroG.save.data, key))
				Reflect.setField(data, key, Reflect.field(CitroG.save.data, key));

		if (Main.fpsVar != null)
			Main.fpsVar.visible = data.showFPS;

		#if (!html5 && !switch)
		CitroG.autoPause = ClientPrefs.data.autoPause;

		if (CitroG.save.data.framerate == null)
		{
			final refreshRate:Int = CitroG.stage.application.window.displayMode.refreshRate;
			data.framerate = Std.int(CitroMath.bound(refreshRate, 60, 240));
		}
		#end

		CitroG.drawFramerate = data.framerate;
		CitroG.updateFramerate = data.framerate;

		if (CitroG.save.data.gameplaySettings != null)
		{
			var savedMap:Map<String, Dynamic> = CitroG.save.data.gameplaySettings;
			for (name => value in savedMap)
				data.gameplaySettings.set(name, value);
		}

		if (CitroG.save.data.volume != null)
			CitroG.sound.volume = CitroG.save.data.volume;
		if (CitroG.save.data.mute != null)
			CitroG.sound.muted = CitroG.save.data.mute;

		#if mobile
		Vibration.enabled = data.vibration;
		#end

		#if DISCORD_ALLOWED
		DiscordClient.check();
		#end

		var save:CitroSave = new CitroSave();
		save.bind('controls_v3', CoolUtil.getSavePath());
		if (save != null)
		{
			if (save.data.keyboard != null)
			{
				var loadedControls:Map<String, Array<CitroKey>> = save.data.keyboard;
				for (control => keys in loadedControls)
					if (keyBinds.exists(control)) keyBinds.set(control, keys);
			}
			if (save.data.gamepad != null)
			{
				var loadedControls:Map<String, Array<CitroGamepadInputID>> = save.data.gamepad;
				for (control => keys in loadedControls)
					if (gamepadBinds.exists(control)) gamepadBinds.set(control, keys);
			}
			#if mobile
			if (save.data.mobile != null)
			{
				var loadedControls:Map<String, Array<MobileInputID>> = save.data.mobile;
				for (control => keys in loadedControls)
					if (mobileBinds.exists(control)) mobileBinds.set(control, keys);
			}
			#end
			reloadVolumeKeys();
		}
	}

	inline public static function getGameplaySetting(name:String, defaultValue:Dynamic = null, ?customDefaultValue:Bool = false):Dynamic
	{
		if (!customDefaultValue) defaultValue = defaultData.gameplaySettings.get(name);
		return data.gameplaySettings.exists(name) ? data.gameplaySettings.get(name) : defaultValue;
	}

	public static function reloadVolumeKeys()
	{
		var muteKeys:Array<CitroKey> = keyBinds.get('volume_mute');
		var downKeys:Array<CitroKey> = keyBinds.get('volume_down');
		var upKeys:Array<CitroKey> = keyBinds.get('volume_up');

		TitleState.muteKeys = muteKeys != null ? muteKeys.copy() : [];
		TitleState.volumeDownKeys = downKeys != null ? downKeys.copy() : [];
		TitleState.volumeUpKeys = upKeys != null ? upKeys.copy() : [];

		toggleVolumeKeys(true);
	}

	public static function toggleVolumeKeys(?turnOn:Bool = true)
	{
		final emptyArray = [];
		CitroG.sound.muteKeys = (#if mobile !Controls.instance.mobileC && #end turnOn) ? TitleState.muteKeys : emptyArray;
		CitroG.sound.volumeDownKeys = (#if mobile !Controls.instance.mobileC && #end turnOn) ? TitleState.volumeDownKeys : emptyArray;
		CitroG.sound.volumeUpKeys = (#if mobile !Controls.instance.mobileC && #end turnOn) ? TitleState.volumeUpKeys : emptyArray;
	}
}
























