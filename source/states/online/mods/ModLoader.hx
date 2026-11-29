package states.online.mods;

import sys.FileSystem;
import citro.CitroG;
import states.online.mods.ModInstaller.ModMeta;

using StringTools;

class ModLoader
{
	public static var loadedMods:Array<ModMeta> = [];
	public static var disabledMods:Array<String> = [];
	private static var disabledLoaded:Bool = false;

	public static function loadAllMods():Void
	{
		loadDisabled();
		loadedMods = [];
		var modsDir = ModInstaller.getModsDirectory();
		if (!FileSystem.exists(modsDir)) return;

		for (item in FileSystem.readDirectory(modsDir))
		{
			var fullPath = modsDir + "/" + item;
			if (FileSystem.isDirectory(fullPath) && !item.startsWith(".") && !isModDisabled(item))
			{
				var meta = ModInstaller.readMeta(item);
				if (meta != null) loadedMods.push(meta);
			}
		}
	}

	static function loadDisabled():Void
	{
		if (disabledLoaded) return;
		disabledLoaded = true;
		var saved:Array<String> = cast CitroG.save.data.disabledMods;
		if (saved != null) disabledMods = saved.copy();
	}

	static function persistDisabled():Void
	{
		CitroG.save.data.disabledMods = disabledMods;
		CitroG.save.flush();
	}

	public static function enable(mod:String):Void
	{
		loadDisabled();
		if (disabledMods.contains(mod)) disabledMods.remove(mod);
		persistDisabled();
		loadAllMods();
	}

	public static function disable(mod:String):Void
	{
		loadDisabled();
		if (!disabledMods.contains(mod)) disabledMods.push(mod);
		persistDisabled();
		loadAllMods();
	}

	public static function isModEnabled(mod:String):Bool { loadDisabled(); return !disabledMods.contains(mod); }
	public static function isModDisabled(mod:String):Bool { loadDisabled(); return disabledMods.contains(mod); }

	public static function loadZipMods():Void
	{
		var modsDir = ModInstaller.getModsDirectory();
		if (!FileSystem.exists(modsDir)) return;

		for (item in FileSystem.readDirectory(modsDir))
		{
			var fullPath = modsDir + "/" + item;
			if (!FileSystem.isDirectory(fullPath) && item.toLowerCase().endsWith(".zip"))
			{
				switch (ModInstaller.install(fullPath, true))
				{
					case Success(meta): trace("Auto-installed ZIP mod: " + meta.name);
					case AlreadyInstalled(meta): trace("ZIP mod already installed: " + meta.name);
					case InvalidZip(reason): trace("Invalid ZIP: " + reason);
					case MissingMeta: trace("ZIP mod skipped (missing mod.json): " + item);
					case Failed(reason): trace("Failed to install ZIP mod: " + reason);
				}
			}
		}
	}

	public static function getLoadedMods():Array<ModMeta> return loadedMods;
}