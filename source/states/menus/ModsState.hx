package states.menus;

import haxe.Json;
import sys.FileSystem;
import sys.io.File;

import citro.CitroG;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroText; 
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

import data.backend.GameState;
import data.controls.Controls;
import states.MenuState;
import states.online.mods.ModLoader;
import states.online.mods.ModInstaller;

using StringTools;

typedef ModEntry = {
	var folder:String;
	var isZip:Bool;
	var name:String;
	var author:String;
	var version:String;
	var description:String;
	var settingsCount:Int;
}

class ModsState extends GameState
{
	var controls(get, never):Controls;
	inline function get_controls() return Controls.instance;

	var entries:Array<ModEntry> = [];
	var selected:Int = 0;

	var listText:CitroText;
	var detailText:CitroText;
	var statusText:CitroText;

	public function new() super();

	override public function create()
	{
		super.create();

		if (CitroG.sound.currentMusic == null || !CitroG.sound.currentMusic.isPlaying)
			CitroG.sound.playMusic("romfs:/assets/music/menus/menu.cwav", 1.0, true);

		var header = new CitroSprite(0, 0);
		header.makeGraphic(CitroG.WIDTH, 26, 0xFF263449);
		header.bottom = false;
		add(header);

		var title = new CitroText(0, 4, "MOD MANAGER");
		title.alignment = Align.CENTER;
		title.scale.set(0.6, 0.6);
		title.color = 0xFFFFFFFF;
		title.bottom = false;
		add(title);

		detailText = new CitroText(10, 36, "");
		detailText.scale.set(0.45, 0.45);
		detailText.color = 0xFFB7C5D8;
		detailText.bottom = false;
		add(detailText);

		var bg = new CitroSprite(0, 0);
		bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF0300B4);
		bg.bottom = false;
		add(bg);

		var bottomBg = new CitroSprite(0, 0);
		bottomBg.makeGraphic(CitroG.BOTTOM_WIDTH, CitroG.HEIGHT, 0xFF101722);
		bottomBg.bottom = true;
		add(bottomBg);

		listText = new CitroText(8, 8, "");
		listText.scale.set(0.45, 0.45);
		listText.color = 0xFFFFFFFF;
		listText.bottom = true;
		add(listText);

		statusText = new CitroText(8, 210, "A Toggle/Install  Y Uninstall  X Reload  B Back");
		statusText.scale.set(0.35, 0.35);
		statusText.color = 0xFF9EADC2;
		statusText.bottom = true;
		add(statusText);

		scanMods();
		refresh();
	}

	function scanMods():Void
	{
		entries = [];
		var modsDir = ModInstaller.getModsDirectory();
		if (!FileSystem.exists(modsDir)) return;

		for (item in FileSystem.readDirectory(modsDir))
		{
			var fullPath = modsDir + "/" + item;
			if (item.startsWith(".")) continue;

			if (!FileSystem.isDirectory(fullPath))
			{
				if (item.toLowerCase().endsWith(".zip"))
					entries.push({folder: item, isZip: true, name: item, author: "", version: "", description: "ZIP archive - press A to install", settingsCount: 0});
				continue;
			}

			var metaPath = fullPath + "/mod.json";
			if (!FileSystem.exists(metaPath)) continue;

			var rawMeta:Dynamic = null;
			try rawMeta = Json.parse(File.getContent(metaPath))
			catch (e:Dynamic) { trace('[ModsState] Invalid mod.json in ' + item + ': ' + Std.string(e)); continue; }

			var meta:Dynamic = Reflect.hasField(rawMeta, "metaData") ? Reflect.field(rawMeta, "metaData") : rawMeta;
			if (meta == null) continue;

			var settingsCount:Int = 0;
			var settingsPath = fullPath + "/settings.json";
			if (FileSystem.exists(settingsPath))
			{
				try
				{
					var settingsRoot:Dynamic = Json.parse(File.getContent(settingsPath));
					var rawSettings:Dynamic = Reflect.field(settingsRoot, "setTings");
					if (Std.isOfType(rawSettings, Array)) settingsCount = (cast rawSettings:Array<Dynamic>).length;
				}
				catch (e:Dynamic) trace('[ModsState] Invalid settings.json in ' + item);
			}

			entries.push({
				folder: item,
				isZip: false,
				name: readString(meta, "name", item),
				author: readString(meta, "author", "Unknown author"),
				version: readString(meta, "modVersion", readString(meta, "version", "1.0.0")),
				description: readString(meta, "description", ""),
				settingsCount: settingsCount
			});
		}
		if (selected >= entries.length) selected = Std.int(Math.max(0, entries.length - 1));
	}

	function refresh():Void
	{
		if (entries.length == 0)
		{
			listText.text = "No mods found.\n\nPut mod folders or .zip files in:\n" + ModInstaller.MODS_DIR;
			detailText.text = "";
			return;
		}

		var lines:Array<String> = [];
		var start:Int = Std.int(Math.max(0, Math.min(selected - 10, entries.length - 11)));
		for (i in start...Std.int(Math.min(entries.length, start + 11)))
		{
			var e = entries[i];
			var mark = i == selected ? "> " : "  ";
			var state = e.isZip ? "[ZIP]" : (ModLoader.isModEnabled(e.folder) ? "[ON] " : "[OFF]");
			var name = e.name.length > 24 ? e.name.substr(0, 24) : e.name;
			lines.push(mark + state + " " + name);
		}
		listText.text = lines.join("\n");

		var e = entries[selected];
		var details = e.name + "\nBy: " + e.author + "  v" + e.version;
		if (e.description.length > 0) details += "\n" + e.description;
		if (e.settingsCount > 0) details += "\n" + e.settingsCount + " settings";
		details += "\n\nStatus: " + (e.isZip ? "Not installed" : (ModLoader.isModEnabled(e.folder) ? "Enabled" : "Disabled"));
		detailText.text = details;
	}

	function activateSelected():Void
	{
		if (entries.length == 0) return;
		var e = entries[selected];
		CitroG.sound.play("romfs:/assets/music/sounds/confirm_sound.cwav");

		if (e.isZip)
		{
			var result = ModInstaller.install(ModInstaller.getModsDirectory() + "/" + e.folder, true);
			switch (result)
			{
				case Success(meta): statusText.text = "Installed: " + meta.name;
				case AlreadyInstalled(meta): statusText.text = "Already installed: " + meta.name;
				case InvalidZip(reason): statusText.text = "Invalid ZIP: " + reason;
				case MissingMeta: statusText.text = "Missing mod.json in ZIP.";
				case Failed(reason): statusText.text = "Install failed: " + reason;
			}
			ModLoader.loadAllMods();
			scanMods();
		}
		else
		{
			if (ModLoader.isModEnabled(e.folder)) ModLoader.disable(e.folder);
			else ModLoader.enable(e.folder);
			statusText.text = e.name + (ModLoader.isModEnabled(e.folder) ? " enabled" : " disabled");
		}
		refresh();
	}

	override public function update(delta:Int)
	{
		super.update(delta);

		if (entries.length > 0)
		{
			if (controls.UI_UP_P)
			{
				selected--;
				if (selected < 0) selected = entries.length - 1;
				CitroG.sound.play("romfs:/assets/music/sounds/scroll_sound.cwav");
				refresh();
			}
			if (controls.UI_DOWN_P)
			{
				selected++;
				if (selected >= entries.length) selected = 0;
				CitroG.sound.play("romfs:/assets/music/sounds/scroll_sound.cwav");
				refresh();
			}
			if (controls.ACCEPT) activateSelected();

			if (HID.keyPressed(HIDKey.Y) && !entries[selected].isZip)
			{
				var folder = entries[selected].folder;
				if (ModInstaller.uninstall(folder))
				{
					statusText.text = "Uninstalled: " + folder;
					ModLoader.loadAllMods();
					scanMods();
					refresh();
				}
			}
		}

		if (HID.keyPressed(HIDKey.X))
		{
			ModLoader.loadZipMods();
			ModLoader.loadAllMods();
			scanMods();
			refresh();
			statusText.text = "Mod list reloaded.";
		}

		if (controls.BACK)
		{
			CitroG.sound.play("romfs:/assets/music/sounds/cancel_sound.cwav");
			GameState.switchState(new MenuState());
		}
	}

	static function readString(source:Dynamic, field:String, fallback:String):String
	{
		if (source != null && Reflect.hasField(source, field))
		{
			var value = Reflect.field(source, field);
			if (value != null && Std.string(value).length > 0) return Std.string(value);
		}
		return fallback;
	}
}

class ModPack extends CitroGroup
{
	public var folder:String = 'unknownMod';
	public var icon:CitroSprite;
	public var text:CitroText;
	public var name:String = 'Unknown Mod';
	public var author:String = 'Unknown User';
	public var desc:String = 'No description provided.';
	public var pack:Dynamic = null;
	public var mustRestart:Bool = false;
	public var settings:Array<Dynamic> = null;

	public function new(folder:String)
	{
		super();
		this.folder = folder;
	}
}