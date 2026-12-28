package backend;

import haxe.Json;
import haxe.Reflect;
import sys.FileSystem;
import sys.io.File;

using StringTools;

class ModManager {
	public var name:String;
	public var path:String;
	public var description:String;
	public var enabled:Bool = true;
	public var external:Bool = false;

	public static var mods:Array<ModManager> = [];

	public function new() {}

	public static function activePaths():Array<String> {
		var out:Array<String> = [];
		for (m in mods) {
			if (m.enabled) out.push(m.path);
		}
		return out;
	}

	public static function loadMods(modDir:String):Void {
		mods = [];
		if (!FileSystem.exists(modDir)) return;
		for (folder in FileSystem.readDirectory(modDir)) {
			var modPath = modDir + folder + "/";
			if (!FileSystem.exists(modPath) || !FileSystem.isDirectory(modPath)) continue;
			var mod = new ModManager();
			mod.name = folder;
			mod.path = modPath;
			mod.enabled = true;
			mod.external = true;
			mod.description = "External mod";
			var metaPath = modPath + "mod.json";
			if (FileSystem.exists(metaPath)) {
				try {
					var meta:Dynamic = Json.parse(File.getContent(metaPath));
					if (Reflect.hasField(meta, "name")) mod.name = cast meta.name;
					if (Reflect.hasField(meta, "description")) mod.description = cast meta.description;
					if (Reflect.hasField(meta, "enabled")) mod.enabled = cast meta.enabled;
				} catch(_) {}
			}
			mods.push(mod);
		}
	}
}
