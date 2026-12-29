package data.backend;

#if ACHIEVEMENTS_ALLOWED
import haxe.Exception;
import haxe.Json;
import sys.FileSystem;
import sys.io.File;

import citro.CitroG;
import citro.backend.CitroTimer;
import citro.object.CitroObject;
import citro.object.CitroSprite;
import citro.object.CitroText;
import haxe3ds.OS;

using StringTools;

typedef Achievement =
{
	var name:String;
	var description:String;
	@:optional var hidden:Bool;
	@:optional var maxScore:Float;
	@:optional var maxDecimals:Int;
	@:optional var mod:String;
	@:optional var ID:Int;
}

class Achievements
{
	public static function init():Void
	{
		createAchievement('1000_flash', {name: "100 FLASH !!!", description: "Collect 100 Flash in the level."});
		createAchievement('secret_road', {name: "Different Road?", description: "Find secret road on Neon Level.", hidden: true});
		createAchievement('best_gamer', {name: "YOU PEAK !!!", description: "Beat the level lower than 15 seconds."});
		createAchievement('bad_gamer', {name: "You suck", description: "What will I say..."});
		createAchievement('complete_super', {name: "Getting Super", description: "Collect 7 Diamonds."});
		createAchievement('hamedo', {name: "Hello my Bro", description: "Unlock Hamedo on ATown Level."});
		createAchievement('zezo', {name: "ZEZO AZEZO", description: "Unlock Zezo on Nature Level."});
		createAchievement('m_shaban', {name: "Mohamed Sha'bula", description: "Unlock Shaban on Mountain Level."});
		createAchievement('win_boss', {name: "Take that, Lio!", description: "Beat Lio on his Boss Fight."});
		createAchievement('cool_guy', {name: "Oh yeah, Baby", description: "Dancing while fall from Space into Earth."});
		createAchievement('urgent', {name: "Wait for ME!!!", description: "Running while your Partner late."});
		createAchievement('debugger', {name: "Debugger", description: "Unlock debug mode.", hidden: true});
		_originalLength = _sortID + 1;
	}

	public static var achievements:Map<String, Achievement> = new Map();
	public static var variables:Map<String, Float> = [];
	public static var achievementsUnlocked:Array<String> = [];
	private static var _firstLoad:Bool = true;

	public static function get(name:String):Achievement return achievements.get(name);
	public static function exists(name:String):Bool return achievements.exists(name);

	public static function load():Void
	{
		if (!_firstLoad) return;
		if (_originalLength < 0) init();

		var savedUnlocked:Array<String> = cast CitroG.save.data.achievementsUnlocked;
		if (savedUnlocked != null) achievementsUnlocked = savedUnlocked;

		var savedVars:Dynamic = CitroG.save.data.achievementsVariables;
		if (savedVars != null)
			for (key in Reflect.fields(savedVars))
				variables.set(key, Std.parseFloat(Std.string(Reflect.field(savedVars, key))));

		_firstLoad = false;
	}

	public static function save():Void
	{
		CitroG.save.data.achievementsUnlocked = achievementsUnlocked;
		CitroG.save.data.achievementsVariables = ClientPrefs.mapToObject(cast variables);
	}

	public static function getScore(name:String):Float return _scoreFunc(name, 0);
	public static function setScore(name:String, value:Float, saveIfNotUnlocked:Bool = true):Float return _scoreFunc(name, 1, value, saveIfNotUnlocked);
	public static function addScore(name:String, value:Float = 1, saveIfNotUnlocked:Bool = true):Float return _scoreFunc(name, 2, value, saveIfNotUnlocked);
	static function _scoreFunc(name:String, mode:Int = 0, addOrSet:Float = 1, saveIfNotUnlocked:Bool = true):Float
	{
		if (!variables.exists(name)) variables.set(name, 0);

		if (achievements.exists(name))
		{
			var achievement:Achievement = achievements.get(name);
			if (achievement.maxScore < 1) throw new Exception('Achievement has score disabled or is incorrectly configured: $name');
			if (achievementsUnlocked.contains(name)) return achievement.maxScore;

			var val = addOrSet;
			switch (mode)
			{
				case 0: return variables.get(name);
				case 2: val += variables.get(name);
			}

			if (val >= achievement.maxScore)
			{
				unlock(name);
				val = achievement.maxScore;
			}
			variables.set(name, val);

			save();
			if (saveIfNotUnlocked || val >= achievement.maxScore) CitroG.save.flush();
			return val;
		}
		return -1;
	}

	static var _lastUnlock:Int = -999;

	public static function unlock(name:String, autoStartPopup:Bool = true):String
	{
		if (!achievements.exists(name))
		{
			trace('Achievement "$name" does not exist!');
			throw new Exception('Achievement "$name" does not exist!');
		}
		if (isUnlocked(name)) return null;

		trace('Completed achievement "$name"');
		achievementsUnlocked.push(name);

		var time:Int = OS.time.toInt();
		if (Math.abs(time - _lastUnlock) >= 100)
		{
			CitroG.sound.play(Paths.sound('confirmMenu'), 0.5);
			_lastUnlock = time;
		}

		save();
		CitroG.save.flush();

		if (autoStartPopup) startPopup(name);
		return name;
	}

	inline public static function isUnlocked(name:String):Bool return achievementsUnlocked.contains(name);

	private static var _popups:Array<AchievementPopup> = [];

	public static var showingPopups(get, never):Bool;
	public static function get_showingPopups():Bool return _popups.length > 0;

	public static function startPopup(achieve:String, endFunc:Void->Void = null):Void
	{
		for (popup in _popups)
		{
			if (popup == null || popup.isDestroyed) continue;
			popup.intendedY += 34;
			popup.y = popup.intendedY;
		}
		var newPop = new AchievementPopup(achieve, 6 + _popups.length * 34, endFunc);
		_popups.push(newPop);
	}

	static var _sortID:Int = 0;
	static var _originalLength:Int = -1;

	public static function createAchievement(name:String, data:Achievement, ?mod:String = null):Void
	{
		data.ID = _sortID;
		data.mod = mod;
		achievements.set(name, data);
		_sortID++;
	}

	#if MODS_ALLOWED
	public static function reloadList():Void
	{
		if ((_sortID + 1) > _originalLength)
			for (key in achievements.keys())
				if (achievements.get(key).mod != null) achievements.remove(key);

		_sortID = _originalLength - 1;

		var modLoaded:String = Mods.currentModDirectory;
		Mods.currentModDirectory = null;
		loadAchievementJson(Paths.mods('data/achievements.json'));
		for (mod in Mods.parseList().enabled)
		{
			Mods.currentModDirectory = mod;
			loadAchievementJson(Paths.mods('$mod/data/achievements.json'));
		}
		Mods.currentModDirectory = modLoaded;
	}

	inline static function loadAchievementJson(path:String, addMods:Bool = true):Array<Dynamic>
	{
		var retVal:Array<Dynamic> = null;
		if (FileSystem.exists(path))
		{
			try
			{
				var rawJson:String = File.getContent(path).trim();
				if (rawJson != null && rawJson.length > 0) retVal = Json.parse(rawJson);

				if (addMods && retVal != null)
				{
					for (i in 0...retVal.length)
					{
						var achieve:Dynamic = retVal[i];
						if (achieve == null) { trace('[Achievements] Achievement #${i + 1} is invalid.'); continue; }

						var key:String = achieve.save;
						if (key == null || key.trim().length < 1) { trace('[Achievements] Missing valid "save" value.'); continue; }
						key = key.trim();
						if (achievements.exists(key)) continue;

						createAchievement(key, achieve, Mods.currentModDirectory);
					}
				}
			}
			catch (e:Dynamic) trace('[Achievements] Error loading achievements.json: $e');
		}
		return retVal;
	}
	#end
}

class AchievementPopup extends CitroObject
{
	public var intendedY:Float;
	var bg:CitroSprite;
	var label:CitroText;
	var endFunc:Void->Void;

	public function new(achieve:String, y:Float, ?endFunc:Void->Void)
	{
		super();
		intendedY = y;
		this.endFunc = endFunc;
		this.y = y;
		bottom = false;

		var data:Achievement = Achievements.get(achieve);
		var title = data != null ? data.name : achieve;

		bg = new CitroSprite(40, y);
		bg.makeGraphic(320, 30, 0xE6203648);
		bg.bottom = false;

		label = new CitroText(48, y + 8, "Achievement: " + title);
		label.scale.set(0.4, 0.4);
		label.color = 0xFFFFFF00;
		label.bottom = false;

		if (CitroG.state != null)
		{
			CitroG.state.add(bg);
			CitroG.state.add(label);
			CitroG.state.add(this);
		}

		CitroTimer.start(3.0, function() destroy(), 1);
	}

	override public function destroy():Void
	{
		if (isDestroyed) return;
		if (bg != null) { bg.destroy(); bg = null; }
		if (label != null) { label.destroy(); label = null; }
		@:privateAccess Achievements._popups.remove(this);
		if (endFunc != null) { var f = endFunc; endFunc = null; f(); }
		super.destroy();
	}
}
#end






















