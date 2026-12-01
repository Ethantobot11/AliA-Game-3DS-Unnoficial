package states.editors;

import sys.FileSystem;
import sys.io.File;

import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroText; 
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import haxe3ds.applet.SWKBD.SWKBDHandler;
import haxe3ds.applet.SWKBD.SWKBDType;
import haxe3ds.applet.SWKBD.SWKBDPasswordMode;
import haxe3ds.applet.SWKBD.SWKBDValidInputHandler;

import data.backend.GameState;
import data.controls.Controls;

using StringTools;

/**
 * Ellawy workspace. Editing uses the 3DS Software Keyboard (multiline, blocking).
 * UP/DOWN files | A open | SELECT next tab | LEFT/RIGHT scroll code |
 * X edit (SWKBD) | Y save | START new script | B back.
 * romfs files are read-only: saving mirrors them to sdmc:/Ali-A_Game/scripts/.
 */
@:headerInclude("3ds.h")
class ScriptEditorState extends GameState
{
	var controls(get, never):Controls;
	inline function get_controls() return Controls.instance;

	static inline var SD_SCRIPTS:String = "sdmc:/Ali-A_Game/scripts";
	static inline var VIEW_LINES:Int = 11;
	static inline var VIEW_COLS:Int = 44;

	var files:Array<String> = [];
	var tabs:Array<String> = [];
	var selectedFile:Int = -1;
	var selectedTab:Int = -1;
	var source:String = "";
	var dirty:Bool = false;
	var scrollLine:Int = 0;
	var buffers:Map<String, String> = new Map();
	var dirtyPaths:Map<String, Bool> = new Map();

	var fileText:CitroText;
	var tabText:CitroText;
	var codeText:CitroText;
	var status:CitroText;

	public function new() super();

	override public function create():Void
	{
		super.create();

		var bg = new CitroSprite(0, 0);
		bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF101722);
		bg.bottom = false;
		add(bg);

		var header = new CitroSprite(0, 0);
		header.makeGraphic(CitroG.WIDTH, 20, 0xFF202D40);
		header.bottom = false;
		add(header);

		tabText = new CitroText(6, 2, "No file open");
		tabText.scale.set(0.38, 0.38);
		tabText.color = 0xFFFFFF00;
		tabText.bottom = false;
		add(tabText);

		codeText = new CitroText(6, 26, "// Select or create an .ellawy file");
		codeText.scale.set(0.36, 0.36);
		codeText.color = 0xFFE5EDF7;
		codeText.bottom = false;
		add(codeText);

		var bottomBg = new CitroSprite(0, 0);
		bottomBg.makeGraphic(CitroG.BOTTOM_WIDTH, CitroG.HEIGHT, 0xFF101722);
		bottomBg.bottom = true;
		add(bottomBg);

		fileText = new CitroText(8, 8, "");
		fileText.scale.set(0.38, 0.38);
		fileText.color = 0xFFFFFFFF;
		fileText.bottom = true;
		add(fileText);

		status = new CitroText(8, 190, "A Open  X Edit  Y Save  SELECT Tab\nSTART New  LR Scroll  B Back");
		status.scale.set(0.3, 0.3);
		status.color = 0xFF9EADC2;
		status.bottom = true;
		add(status);

		scanFiles();
		refreshFiles();
		refreshCode();
	}

	function scanFiles():Void
	{
		files = [];
		scanDirectory("romfs:/assets/scripts");
		scanDirectory(SD_SCRIPTS);
		var modsRoot = "sdmc:/Ali-A_Game/mods";
		if (FileSystem.exists(modsRoot))
			for (mod in FileSystem.readDirectory(modsRoot))
			{
				var scripts = modsRoot + "/" + mod + "/scripts";
				if (FileSystem.exists(scripts) && FileSystem.isDirectory(scripts)) scanDirectory(scripts);
			}
		files.sort(Reflect.compare);
	}

	function scanDirectory(dir:String):Void
	{
		if (!FileSystem.exists(dir)) return;
		try
			for (entry in FileSystem.readDirectory(dir))
			{
				var path = dir + "/" + entry;
				if (FileSystem.isDirectory(path)) scanDirectory(path);
				else if (entry.toLowerCase().endsWith(".ellawy") && !files.contains(path)) files.push(path);
			}
		catch (e:Dynamic) trace("[ScriptEditor] " + e);
	}

	function refreshFiles():Void
	{
		var lines:Array<String> = [selectedFile == -1 ? "> + NEW SCRIPT" : "  + NEW SCRIPT"];
		var start:Int = Std.int(Math.max(0, Math.min(selectedFile - 9, files.length - 10)));
		if (start < 0) start = 0;
		for (i in start...Std.int(Math.min(files.length, start + 10)))
		{
			var name = files[i].split("/").pop();
			if (name.length > 30) name = name.substr(0, 30);
			lines.push((i == selectedFile ? "> " : "  ") + name);
		}
		fileText.text = lines.join("\n");
	}

	function refreshCode():Void
	{
		if (selectedTab < 0 || selectedTab >= tabs.length)
		{
			codeText.text = "// Select or create an .ellawy file";
			tabText.text = "No file open";
			return;
		}
		var tabNames:Array<String> = [];
		for (i in 0...tabs.length)
		{
			var label = tabs[i].split("/").pop();
			if (dirtyPaths.exists(tabs[i]) && dirtyPaths.get(tabs[i])) label += "*";
			tabNames.push(i == selectedTab ? "[" + label + "]" : label);
		}
		var tabLine = tabNames.join(" | ");
		tabText.text = tabLine.length > 52 ? tabLine.substr(0, 52) : tabLine;

		var allLines = source.length == 0 ? ["// Start writing Ellawy here"] : source.split("\n");
		var shown:Array<String> = [];
		var end:Int = Std.int(Math.min(allLines.length, scrollLine + VIEW_LINES));
		for (i in scrollLine...end)
		{
			var line = allLines[i];
			if (line.length > VIEW_COLS) line = line.substr(0, VIEW_COLS);
			shown.push(line);
		}
		codeText.text = shown.join("\n") + (dirty ? "|" : "");
	}

	function openFile(path:String):Void
	{
		if (!path.toLowerCase().endsWith(".ellawy")) return;
		try
		{
			if (!tabs.contains(path)) tabs.push(path);
			if (selectedTab >= 0 && selectedTab < tabs.length)
			{
				buffers.set(tabs[selectedTab], source);
				dirtyPaths.set(tabs[selectedTab], dirty);
			}
			selectedTab = tabs.indexOf(path);
			source = buffers.exists(path) ? buffers.get(path) : File.getContent(path);
			dirty = dirtyPaths.exists(path) && dirtyPaths.get(path);
			scrollLine = 0;
			refreshCode();
			status.text = "Opened " + path.split("/").pop();
		}
		catch (e:Dynamic) status.text = "Open failed: " + Std.string(e);
	}

	function editSource():Void
	{
		if (selectedTab < 0) { status.text = "Open a file first."; return; }
		var kbd = new SWKBDHandler(SWKBDType.QWERTY, 1, 4096);
		kbd.multiline = true;
		kbd.predictiveInput = false;
		kbd.initialText = source;
		kbd.hintText = "Ellawy source code";

		var result:String = kbd.display(); // Blocking OS keyboard
		if (result != source)
		{
			source = result;
			dirty = true;
			buffers.set(tabs[selectedTab], source);
			dirtyPaths.set(tabs[selectedTab], true);
		}
		refreshCode();
	}

	function saveFile():Void
	{
		if (selectedTab < 0 || selectedTab >= tabs.length) return;
		var path = tabs[selectedTab];
		try
		{
			if (path.startsWith("romfs:"))
			{
				// romfs is read-only: mirror to SD and retarget the tab.
				if (!FileSystem.exists(SD_SCRIPTS)) ensureDirectory(SD_SCRIPTS);
				var newPath = SD_SCRIPTS + "/" + path.split("/").pop();
				File.saveContent(newPath, source);
				buffers.remove(path);
				dirtyPaths.remove(path);
				tabs[selectedTab] = newPath;
				buffers.set(newPath, source);
				dirtyPaths.set(newPath, false);
				if (!files.contains(newPath)) files.push(newPath);
				status.text = "romfs read-only. Saved mirror: " + newPath;
			}
			else
			{
				File.saveContent(path, source);
				status.text = "Saved " + path.split("/").pop();
			}
			dirty = false;
			dirtyPaths.set(tabs[selectedTab], false);
			buffers.set(tabs[selectedTab], source);
			refreshCode();
		}
		catch (e:Dynamic) status.text = "Save failed: " + Std.string(e);
	}

	function createScript():Void
	{
		try
		{
			if (!FileSystem.exists(SD_SCRIPTS)) ensureDirectory(SD_SCRIPTS);
			var path = SD_SCRIPTS + "/new_script.ellawy";
			var i = 1;
			while (FileSystem.exists(path)) { path = SD_SCRIPTS + "/new_script_" + i + ".ellawy"; i++; }
			File.saveContent(path, "// Ellawy mod script\n\nfunction onGame()\n{\n}\nend\n");
			scanFiles();
			selectedFile = files.indexOf(path);
			refreshFiles();
			openFile(path);
		}
		catch (e:Dynamic) status.text = "Create failed: " + Std.string(e);
	}

	function switchTab():Void
	{
		if (tabs.length < 2 || selectedTab < 0) return;
		buffers.set(tabs[selectedTab], source);
		dirtyPaths.set(tabs[selectedTab], dirty);
		selectedTab = (selectedTab + 1) % tabs.length;
		var path = tabs[selectedTab];
		source = buffers.exists(path) ? buffers.get(path) : "";
		dirty = dirtyPaths.exists(path) && dirtyPaths.get(path);
		scrollLine = 0;
		refreshCode();
	}

	function ensureDirectory(path:String):Void
	{
		if (path == null || path.length == 0 || FileSystem.exists(path)) return;
		var parent = haxe.io.Path.directory(path);
		if (parent != null && parent.length > 0 && parent != path) ensureDirectory(parent);
		try FileSystem.createDirectory(path) catch (e:Dynamic) {}
	}

	override public function update(delta:Int):Void
	{
		super.update(delta);

		if (controls.GAME_UP_P)
		{
			selectedFile--;
			if (selectedFile < -1) selectedFile = files.length - 1;
			refreshFiles();
		}
		if (controls.GAME_DOWN_P)
		{
			selectedFile++;
			if (selectedFile >= files.length) selectedFile = -1;
			refreshFiles();
		}
		if (controls.ACCEPT)
		{
			if (selectedFile < 0) createScript();
			else if (files.length > 0) openFile(files[selectedFile]);
		}

		if (controls.GAME_LEFT_P && scrollLine > 0) { scrollLine--; refreshCode(); }
		if (controls.GAME_RIGHT_P)
		{
			var maxScroll = Std.int(Math.max(0, source.split("\n").length - VIEW_LINES));
			if (scrollLine < maxScroll) { scrollLine++; refreshCode(); }
		}

		if (HID.keyPressed(HIDKey.X)) editSource();
		if (HID.keyPressed(HIDKey.Y)) saveFile();
		if (HID.keyPressed(HIDKey.SELECT)) switchTab();
		if (HID.keyPressed(HIDKey.START)) createScript();

		if (controls.BACK) GameState.switchState(new EditorState());
	}
}