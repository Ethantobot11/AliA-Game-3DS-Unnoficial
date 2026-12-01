package states.editors;

import haxe.Json;
import sys.FileSystem;
import sys.io.File;

import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroAnimate;
import citro.object.CitroText; 
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

import data.backend.GameState;
import data.controls.Controls;

using StringTools;

/**
 * Character workspace. Scans romfs characters + sdmc mod characters.
 * Preview uses CitroAnimate (.cea from your python converter).
 * Saves go to sdmc:/Ali-A_Game/characters/ (romfs is read-only).
 * UP/DOWN select | LEFT/RIGHT scale | Y flip | START save | B back.
 */
@:headerInclude("3ds.h")
class CharacterEditorState extends GameState
{
	var controls(get, never):Controls;
	inline function get_controls() return Controls.instance;

	static inline var SD_CHARS:String = "sdmc:/Ali-A_Game/characters";

	var paths:Array<String> = [];
	var selected:Int = 0;
	var character:Dynamic;
	var preview:CitroAnimate;
	var previewScale:Float = 1;
	var previewFlip:Bool = false;

	var listText:CitroText;
	var nameText:CitroText;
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
		header.makeGraphic(CitroG.WIDTH, 22, 0xFF263449);
		header.bottom = false;
		add(header);

		var title = new CitroText(8, 3, "CHARACTER WORKSPACE");
		title.scale.set(0.45, 0.45);
		title.color = 0xFFFFFFFF;
		title.bottom = false;
		add(title);

		nameText = new CitroText(0, 190, "");
		nameText.alignment = Align.CENTER;
		nameText.scale.set(0.45, 0.45);
		nameText.color = 0xFFFFFFFF;
		nameText.bottom = false;
		add(nameText);

		var bottomBg = new CitroSprite(0, 0);
		bottomBg.makeGraphic(CitroG.BOTTOM_WIDTH, CitroG.HEIGHT, 0xFF101722);
		bottomBg.bottom = true;
		add(bottomBg);

		listText = new CitroText(8, 8, "");
		listText.scale.set(0.4, 0.4);
		listText.color = 0xFFFFFFFF;
		listText.bottom = true;
		add(listText);

		status = new CitroText(8, 200, "UD Select  LR Scale  Y Flip  START Save");
		status.scale.set(0.32, 0.32);
		status.color = 0xFF9EADC2;
		status.bottom = true;
		add(status);

		scanCharacters();
		refreshList();
		if (paths.length > 0) loadCharacter(0);
		else status.text = "No character definition files found.";
	}

	function scanCharacters():Void
	{
		paths = [];
		scanDirectory("romfs:/assets/characters");
		scanDirectory(SD_CHARS);
		var modsRoot = "sdmc:/Ali-A_Game/mods";
		if (FileSystem.exists(modsRoot))
			for (mod in FileSystem.readDirectory(modsRoot))
			{
				var folder = modsRoot + "/" + mod + "/characters";
				if (FileSystem.exists(folder) && FileSystem.isDirectory(folder)) scanDirectory(folder);
			}
		paths.sort(Reflect.compare);
	}

	function scanDirectory(folder:String):Void
	{
		if (!FileSystem.exists(folder)) return;
		try
			for (entry in FileSystem.readDirectory(folder))
			{
				var full = folder + "/" + entry;
				if (FileSystem.isDirectory(full)) scanDirectory(full);
				else if (entry.toLowerCase().endsWith(".json") && !paths.contains(full)) paths.push(full);
			}
		catch (e:Dynamic) {}
	}

	function pathToName(path:String):String
	{
		var parts = path.split("/");
		return parts.length > 0 ? parts[parts.length - 1] : path;
	}

	function refreshList():Void
	{
		if (paths.length == 0) { listText.text = "No characters found."; return; }
		var lines:Array<String> = [];
		var start:Int = Std.int(Math.max(0, Math.min(selected - 11, paths.length - 12)));
		for (i in start...Std.int(Math.min(paths.length, start + 12)))
		{
			var name = haxe.io.Path.withoutExtension(pathToName(paths[i]));
			if (name.length > 30) name = name.substr(0, 30);
			lines.push((i == selected ? "> " : "  ") + name);
		}
		listText.text = lines.join("\n");
	}

	function loadCharacter(index:Int):Void
	{
		if (paths.length == 0) return;
		selected = (index + paths.length) % paths.length;
		try
		{
			character = Json.parse(File.getContent(paths[selected]));
			previewScale = 1;
			previewFlip = false;
			buildPreview();
			var characterName = Reflect.field(character, "charName");
			nameText.text = characterName == null ? pathToName(paths[selected]) : Std.string(characterName);
			refreshList();
			status.text = "Loaded " + pathToName(paths[selected]);
		}
		catch (e:Dynamic)
		{
			status.text = "Could not load character: " + Std.string(e);
			character = null;
		}
	}

	function buildPreview():Void
	{
		if (preview != null) { preview.destroy(); preview = null; }
		if (character == null) return;

		var anims:Array<Dynamic> = cast Reflect.field(character, "anim");
		if (anims != null && anims.length > 0)
		{
			var data = anims[0];
			var image = Std.string(Reflect.field(data, "image"));
			var prefix = Std.string(Reflect.field(data, "prefix"));
			var folder = haxe.io.Path.directory(paths[selected]);
			var ceaPath = folder + "/" + image + ".cea";
			preview = new CitroAnimate(ceaPath, prefix);
			var scaleValue:Dynamic = Reflect.field(data, "scale");
			var baseScale = scaleValue == null ? 1.0 : Std.parseFloat(Std.string(scaleValue));
			preview.scale.set(baseScale * previewScale, baseScale * previewScale);
			if (preview.atlasSprite != null) preview.atlasSprite.flipX = previewFlip;
		}
		else
		{
			preview = new CitroAnimate();
		}
		preview.bottom = false;
		preview.x = CitroG.WIDTH * 0.5 - preview.width * preview.scale.x * 0.5;
		preview.y = 110 - preview.height * preview.scale.y * 0.5;
		add(preview);
	}

	function adjustScale(amount:Float):Void
	{
		previewScale = Math.max(0.2, Math.min(3, previewScale + amount));
		buildPreview();
		status.text = "Preview scale: " + Std.int(previewScale * 100) + "%";
	}

	function saveCharacter():Void
	{
		if (character == null || paths.length == 0) { status.text = "No character loaded."; return; }
		try
		{
			var anims:Array<Dynamic> = cast Reflect.field(character, "anim");
			if (anims == null || anims.length == 0) { status.text = "No animation entry to store scale."; return; }
			var currentScale = Reflect.field(anims[0], "scale");
			var baseScale = currentScale == null ? 1.0 : Std.parseFloat(Std.string(currentScale));
			Reflect.setField(anims[0], "scale", baseScale * previewScale);

			if (!FileSystem.exists(SD_CHARS)) FileSystem.createDirectory(SD_CHARS);
			var outPath = SD_CHARS + "/" + pathToName(paths[selected]);
			File.saveContent(outPath, Json.stringify(character, null, "\t"));
			previewScale = 1;
			buildPreview();
			status.text = "Saved to " + outPath;
		}
		catch (e:Dynamic) status.text = "Save failed: " + Std.string(e);
	}

	override public function update(delta:Int):Void
	{
		super.update(delta);
		if (paths.length > 0)
		{
			if (controls.GAME_UP_P) loadCharacter(selected - 1);
			else if (controls.GAME_DOWN_P) loadCharacter(selected + 1);
		}
		if (controls.GAME_LEFT_P) adjustScale(-0.05);
		else if (controls.GAME_RIGHT_P) adjustScale(0.05);
		if (HID.keyPressed(HIDKey.Y)) { previewFlip = !previewFlip; buildPreview(); }
		if (HID.keyPressed(HIDKey.START)) saveCharacter();
		if (controls.BACK) GameState.switchState(new EditorState());
	}
}