package data.backend;

import haxe.Json;
import sys.FileSystem;
import sys.io.File;

using StringTools;

typedef ModsList = {
	enabled:Array<String>,
	disabled:Array<String>,
	all:Array<String>
};

class Mods
{
	static public var currentModDirectory:String = '';
	public static var ignoreModFolders:Array<String> = [
		'characters', 'display', 'fonts', 'levels', 'music', 'mobile', 'scripts', 'videos'
	];

	private static var globalMods:Array<String> = [];
	public static function init():Void
	{
		ensureDirectory(Paths.mods());
	}

	inline public static function getModsListPath():String return Paths.SD_ROOT + 'modsList.txt';

	inline public static function getGlobalMods():Array<String> return globalMods;

	inline public static function pushGlobalMods():Array<String>
	{
		globalMods = [];
		for (mod in parseList().enabled)
		{
			var pack:Dynamic = getPack(mod);
			if (pack != null && pack.runsGlobally == true) globalMods.push(mod);
		}
		return globalMods;
	}

	/**
	 * Returns mod folders in the order defined by modsList.txt.
	 * Auto-creates the mods directory if missing.
	 */
	inline public static function getModDirectories():Array<String>
	{
		init();
		var list:Array<String> = [];
		var modsFolder:String = Paths.mods();
		var savedList = parseList();
		for (mod in savedList.all)
		{
			var path = modsFolder + mod;
			if (FileSystem.exists(path) && FileSystem.isDirectory(path) && !list.contains(mod))
				list.push(mod);
		}

		if (FileSystem.exists(modsFolder))
		{
			for (folder in FileSystem.readDirectory(modsFolder))
			{
				var path = modsFolder + folder;
				if (FileSystem.isDirectory(path) && !ignoreModFolders.contains(folder.toLowerCase()) && !list.contains(folder))
					list.push(folder);
			}
		}
		return list;
	}

	static function ensureDirectory(path:String):Void
	{
		if (path == null || path.length == 0 || FileSystem.exists(path)) return;
		var parent = haxe.io.Path.directory(path);
		if (parent != null && parent.length > 0 && parent != path) ensureDirectory(parent);
		try FileSystem.createDirectory(path) catch (e:Dynamic) {}
	}

	inline public static function mergeAllTextsNamed(path:String, defaultDirectory:String = null, allowDuplicates:Bool = false):Array<String>
	{
		if (defaultDirectory == null) defaultDirectory = Paths.ROMFS_ROOT;
		defaultDirectory = defaultDirectory.trim();
		if (!defaultDirectory.endsWith('/')) defaultDirectory += '/';

		var mergedList:Array<String> = [];
		var paths:Array<String> = directoriesWithFile(defaultDirectory, path);

		var defaultPath:String = defaultDirectory + path;
		if (paths.contains(defaultPath))
		{
			paths.remove(defaultPath);
			paths.insert(0, defaultPath);
		}

		for (file in paths)
			for (value in CoolUtil.coolTextFile(file))
				if ((allowDuplicates || !mergedList.contains(value)) && value.length > 0)
					mergedList.push(value);
		return mergedList;
	}

	inline public static function directoriesWithFile(path:String, fileToFind:String, mods:Bool = true):Array<String>
	{
		var foldersToCheck:Array<String> = [];
		var base = Paths.findFile(path + fileToFind);
		if (base != null) foldersToCheck.push(base);

		if (mods)
		{
			for (mod in getGlobalMods())
			{
				var folder = Paths.findFile(Paths.mods(mod + '/' + fileToFind));
				if (folder != null && !foldersToCheck.contains(folder)) foldersToCheck.push(folder);
			}
			var folder = Paths.findFile(Paths.mods(fileToFind));
			if (folder != null && !foldersToCheck.contains(folder)) foldersToCheck.push(folder);

			if (currentModDirectory != null && currentModDirectory.length > 0)
			{
				var folder = Paths.findFile(Paths.mods(currentModDirectory + '/' + fileToFind));
				if (folder != null && !foldersToCheck.contains(folder)) foldersToCheck.push(folder);
			}
		}
		return foldersToCheck;
	}

	public static function getPack(?folder:String = null):Dynamic
	{
		if (folder == null) folder = currentModDirectory;
		var path = Paths.mods(folder + '/mod.json');
		if (FileSystem.exists(path))
		{
			try
			{
				var rawJson:String = File.getContent(path);
				if (rawJson != null && rawJson.length > 0) return Json.parse(rawJson);
			}
			catch (e:Dynamic) trace(e);
		}
		return null;
	}

	public static var updatedOnState:Bool = false;

	inline public static function parseList():ModsList
	{
		if (!updatedOnState) updateModList();
		var list:ModsList = {enabled: [], disabled: [], all: []};
		try
		{
			var listPath = getModsListPath();
			if (FileSystem.exists(listPath))
			{
				for (mod in CoolUtil.coolTextFile(listPath))
				{
					if (mod.trim().length < 1) continue;
					var dat = mod.split("|");
					list.all.push(dat[0]);
					if (dat.length > 1 && dat[1] == "1") list.enabled.push(dat[0]);
					else list.disabled.push(dat[0]);
				}
			}
		}
		catch (e:Dynamic) trace(e);
		return list;
	}

	private static function updateModList():Void
	{
		init();
		var list:Array<Array<Dynamic>> = [];
		var added:Array<String> = [];
		var listPath = getModsListPath();

		try
		{
			if (FileSystem.exists(listPath))
			{
				for (mod in CoolUtil.coolTextFile(listPath))
				{
					var dat:Array<String> = mod.split("|");
					var folder:String = dat[0];
					if (folder.trim().length > 0 && FileSystem.isDirectory(Paths.mods(folder)) && !added.contains(folder))
					{
						added.push(folder);
						list.push([folder, dat.length > 1 && dat[1] == "1"]);
					}
				}
			}
		}
		catch (e:Dynamic) trace(e);
		var modsFolder = Paths.mods();
		if (FileSystem.exists(modsFolder))
		{
			for (folder in FileSystem.readDirectory(modsFolder))
			{
				if (folder.trim().length > 0 && FileSystem.isDirectory(modsFolder + folder) && !added.contains(folder) && !ignoreModFolders.contains(folder.toLowerCase()))
				{
					added.push(folder);
					list.push([folder, true]);
				}
			}
		}

		var fileStr:String = '';
		for (values in list)
		{
			if (fileStr.length > 0) fileStr += '\n';
			fileStr += values[0] + '|' + (values[1] == true ? '1' : '0');
		}

		try File.saveContent(listPath, fileStr) catch (e:Dynamic) trace('[Mods] Could not write modsList: $e');

		Paths.invalidateFileCache();
		updatedOnState = true;
	}

	public static function loadTopMod():Void
	{
		init();
		currentModDirectory = '';
		var list:Array<String> = parseList().enabled;
		if (list != null && list.length > 0 && list[0] != null) currentModDirectory = list[0];
		Paths.invalidateFileCache();
	}
}






















