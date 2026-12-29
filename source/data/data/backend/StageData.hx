package data.backend;

import sys.io.File;
import sys.FileSystem;
import citro.backend.CitroBIN;
import citro.backend.CitroBINValue;
import citro.backend.CitroBINObject;
import data.scripts.GameEllawyScript;

typedef LevelBackgroundData = {
	var image:String;
	var x:Int;
	var y:Int;
	var scrollX:Int;
	var scrollY:Int;
	var scaleX:Int;
	var scaleY:Int;
	var isGround:Bool;
	var isMultiple:Bool;
	var multipleCount:Int;
}

typedef LevelFlashData = {
	var x:Int;
	var y:Int;
	var value:Int;
}

class LevelBin
{
	public function new() {}

	public var name:String = "NewLevel";
	public var stage:String = "";
	public var groundY:Int = 520;
	public var worldWidth:Int = 1920;
	public var music:String = "";
	public var playerX:Int = 500;
	public var playerY:Int = -1;
	public var cameraZoom:Int = 1000;
	public var cameraDeadzoneWidth:Int = 200;
	public var cameraDeadzoneHeight:Int = 200;
	public var nextStage:String = "";
	public var backgrounds:Array<LevelBackgroundData> = [];
	public var flashes:Array<LevelFlashData> = [];

	public static function load(stage:String):LevelBin {
		var hasEllawyFile = StageData.hasEllawyLevelFile(stage);
		var scriptLevel = StageData.loadEllawyLevel(stage);
		if (scriptLevel != null) { StageData.loadedFromEllawy = true; return scriptLevel; }
		
		StageData.loadedFromEllawy = false;
		if (hasEllawyFile) { trace("[LevelBin] Ellawy level exists but could not be parsed: " + stage); return null; }
		
		var relative = "romfs:/assets/levels/" + stage + "/" + stage + ".bin";
		var result = new LevelBin();
		result.name = stage;
		result.stage = stage;
		
		try {
			if (!FileSystem.exists(relative)) return null;
			var bytes = File.getBytes(relative);
			var parsed = BIN.parse(bytes);
			if (parsed == null || !parsed.isObject()) throw "Unsupported stage BIN format";
			
			var root = parsed.asObject();
			result.worldWidth = root.get("worldWidth").asInt(result.worldWidth);
			result.groundY = root.get("groundY").asInt(result.groundY);
			result.music = root.get("music").asString("");
			result.nextStage = root.get("nextStage").asString("");
			
			var player = root.get("player").asObject();
			if (player != null) {
				result.playerX = player.get("x").asInt(result.playerX);
				result.playerY = player.get("y").asInt(result.playerY);
			}
			return result;
		} catch (e:Dynamic) {
			trace("[LevelBin] Failed to parse " + relative + ": " + Std.string(e));
			return null;
		}
	}
}

class StageData
{
	public static var currentAct:Int = 1;
	public static var loadedFromEllawy:Bool = false;

	public static function loadDirectory(stageName:String, act:Int = 1):Void {
		currentAct = act;
	}

	public static function hasEllawyLevelFile(stage:String):Bool {
		var path = "romfs:/assets/levels/" + stage + "/" + stage + ".ellawy";
		return FileSystem.exists(path);
	}

	public static function loadEllawyLevel(stage:String):LevelBin {
		var path = "romfs:/assets/levels/" + stage + "/" + stage + ".ellawy";
		var source:String = null;
		try {
			if (FileSystem.exists(path)) source = File.getContent(path);
			if (source == null) return null;
			return parseEllawyLevel(stage, source);
		} catch (e:Dynamic) {
			trace("[StageData] Ellawy level error: " + Std.string(e));
		}
		return null;
	}

	public static function parseEllawyLevel(stage:String, source:String):LevelBin {
		try {
			var script = new GameEllawyScript("levels/" + stage + "/" + stage + ".ellawy", source);
			var raw:Dynamic = script.get("level");
			if (raw == null) raw = script.call("onLoadLevel");
			if (raw == null) throw "Define local level = {...} in the Ellawy file.";
			
			var result = new LevelBin();
			result.name = Std.string(Reflect.field(raw, "name") != null ? Reflect.field(raw, "name") : stage);
			result.worldWidth = Std.int(Reflect.field(raw, "worldWidth") != null ? Reflect.field(raw, "worldWidth") : 1920);
			result.groundY = Std.int(Reflect.field(raw, "groundY") != null ? Reflect.field(raw, "groundY") : 520);
			result.music = Std.string(Reflect.field(raw, "music") != null ? Reflect.field(raw, "music") : "");
			
			var player = Reflect.field(raw, "player");
			if (player != null) {
				result.playerX = Std.int(Reflect.field(player, "x") != null ? Reflect.field(player, "x") : 160);
				result.playerY = Std.int(Reflect.field(player, "y") != null ? Reflect.field(player, "y") : -1);
		 }
			return result;
		} catch (e:Dynamic) {
			trace("[StageData] Could not parse Ellawy level: " + Std.string(e));
		}
		return null;
	}

	public static function getNextStageName(stageName:String):String
	{
		var order = ["ATown", "Neon", "Nature", "Wet", "Water", "Desert", "Mountain", "Fire", "Air", "Space", "Doom", "Flash", "Special", "Test"];
		var index = order.indexOf(stageName);
		if (index < 0 || index + 1 >= order.length) return "";
		return order[index + 1];
	}
}






















