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
 * Animation workspace. UP/DOWN animation | LEFT/RIGHT fps | L+UP/DOWN character file |
 * X add anim | Y toggle loop | SELECT remove anim | START save (sdmc) | B back.
 */
@:headerInclude("3ds.h")
class AnimationEditorState extends GameState
{
	var controls(get, never):Controls;
	inline function get_controls() return Controls.instance;

	static inline var SD_CHARS:String = "sdmc:/Ali-A_Game/characters";

	var paths:Array<String> = [];
	var selectedFile:Int = 0;
	var selectedAnimation:Int = 0;
	var characterData:Dynamic;
	var animations:Array<Dynamic> = [];
	var preview:CitroAnimate;
	var fps:Int = 24;
	var loop:Bool = true;

	var listText:CitroText;
	var details:CitroText;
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

		var title = new CitroText(8, 3, "ANIMATION WORKSPACE");
		title.scale.set(0.45, 0.45);
		title.color = 0xFFFFFFFF;
		title.bottom = false;
		add(title);

		details = new CitroText(8, 176, "");
		details.scale.set(0.35, 0.35);
		details.color = 0xFFFFFFFF;
		details.bottom = false;
		add(details);

		var bottomBg = new CitroSprite(0, 0);
		bottomBg.makeGraphic(CitroG.BOTTOM_WIDTH, CitroG.HEIGHT, 0xFF101722);
		bottomBg.bottom = true;
		add(bottomBg);

		listText = new CitroText(8, 8, "");
		listText.scale.set(0.4, 0.4);
		listText.color = 0xFFFFFFFF;
		listText.bottom = true;
		add(listText);

		status = new CitroText(8, 196, "UD Anim LR Fps L+UD File X Add Y Loop\nSELECT Del START Save B Back");
		status.scale.set(0.3, 0.3);
		status.color = 0xFF9EADC2;
		status.bottom = true;
		add(status);

		scan();
		if (paths.length > 0) loadCharacter(0);
		else status.text = "No character definition files found.";
	}

	function scan():Void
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

	function loadCharacter(index:Int):Void
	{
		if (paths.length == 0) return;
		selectedFile = (index + paths.length) % paths.length;
		try
		{
			characterData = Json.parse(File.getContent(paths[selectedFile]));
			var raw:Dynamic = Reflect.field(characterData, "anim");
			animations = raw == null ? [] : cast raw;
			selectedAnimation = 0;
			refreshAnimations();
			status.text = "Loaded " + paths[selectedFile].split("/").pop();
		}
		catch (e:Dynamic) status.text = "Load failed: " + Std.string(e);
	}

	function addAnimation():Void
	{
		if (characterData == null) return;
		var image = animations.length > 0 ? fieldString(animations[0], "image", "character") : "character";
		var name = "newAnimation" + animations.length;
		animations.push({name: name, image: image, prefix: name, offsets: [0, 0], loop: true, scale: 1, fps: 24, indices: []});
		selectedAnimation = animations.length - 1;
		refreshAnimations();
		status.text = "Created " + name;
	}

	function removeAnimation():Void
	{
		if (selectedAnimation < 0 || selectedAnimation >= animations.length) return;
		var removed = fieldString(animations[selectedAnimation], "name", "animation");
		animations.splice(selectedAnimation, 1);
		selectedAnimation = Std.int(Math.max(0, Math.min(selectedAnimation, animations.length - 1)));
		refreshAnimations();
		status.text = "Removed " + removed + ". START to keep.";
	}

	function refreshAnimations():Void
	{
		if (animations.length == 0)
		{
			listText.text = "No animations.\nPress X to add one.";
			details.text = "";
			if (preview != null) { preview.destroy(); preview = null; }
			return;
		}
		var lines:Array<String> = [];
		var start:Int = Std.int(Math.max(0, Math.min(selectedAnimation - 10, animations.length - 11)));
		for (i in start...Std.int(Math.min(animations.length, start + 11)))
		{
			var name = fieldString(animations[i], "name", "Animation " + i);
			if (name.length > 28) name = name.substr(0, 28);
			lines.push((i == selectedAnimation ? "> " : "  ") + name);
		}
		listText.text = lines.join("\n");
		refreshPreview();
	}

	function refreshPreview():Void
	{
		if (preview != null) { preview.destroy(); preview = null; }
		if (selectedAnimation < 0 || selectedAnimation >= animations.length) return;

		var data = animations[selectedAnimation];
		var image = fieldString(data, "image", "");
		var prefix = fieldString(data, "prefix", "");
		var folder = haxe.io.Path.directory(paths[selectedFile]);
		var ceaPath = folder + "/" + image + ".cea";

		fps = fieldInt(data, "fps", 24);
		loop = fieldBool(data, "loop", true);

		preview = new CitroAnimate(ceaPath, prefix);
		preview.framerate = fps;
		preview.looped = loop;
		var scaleValue = fieldFloat(data, "scale", 1);
		preview.scale.set(scaleValue, scaleValue);
		preview.bottom = false;
		preview.x = CitroG.WIDTH * 0.5 - preview.width * scaleValue * 0.5;
		preview.y = 96 - preview.height * scaleValue * 0.5;
		add(preview);

		details.text = "Name: " + fieldString(data, "name", "") + "  Atlas: " + image
			+ "\nPrefix: " + prefix + "  FPS: " + fps + "  Loop: " + (loop ? "ON" : "OFF")
			+ "\nOffset: " + arrayValue(data, "offsets", 0) + "," + arrayValue(data, "offsets", 1) + "  Scale: " + scaleValue;
	}

	function fieldString(data:Dynamic, key:String, fallback:String):String
	{
		var value = Reflect.field(data, key);
		return value == null ? fallback : Std.string(value);
	}

	function fieldInt(data:Dynamic, key:String, fallback:Int):Int
	{
		var value = Reflect.field(data, key);
		return value == null ? fallback : Std.int(Std.parseFloat(Std.string(value)));
	}

	function fieldFloat(data:Dynamic, key:String, fallback:Float):Float
	{
		var value = Reflect.field(data, key);
		return value == null ? fallback : Std.parseFloat(Std.string(value));
	}

	function fieldBool(data:Dynamic, key:String, fallback:Bool):Bool
	{
		var value = Reflect.field(data, key);
		return value == null ? fallback : value == true || Std.string(value) == "true";
	}

	function arrayValue(data:Dynamic, key:String, index:Int):String
	{
		var value:Dynamic = Reflect.field(data, key);
		return value != null && (cast value:Array<Dynamic>).length > index ? Std.string((cast value:Array<Dynamic>)[index]) : "0";
	}

	function changeFPS(amount:Int):Void
	{
		if (animations.length == 0) return;
		fps = Std.int(Math.max(1, Math.min(120, fps + amount)));
		Reflect.setField(animations[selectedAnimation], "fps", fps);
		refreshPreview();
	}

	function toggleLoop():Void
	{
		if (animations.length == 0) return;
		loop = !loop;
		Reflect.setField(animations[selectedAnimation], "loop", loop);
		refreshPreview();
	}

	function save():Void
	{
		if (characterData == null || paths.length == 0) return;
		try
		{
			Reflect.setField(characterData, "anim", animations);
			if (!FileSystem.exists(SD_CHARS)) FileSystem.createDirectory(SD_CHARS);
			var outPath = SD_CHARS + "/" + paths[selectedFile].split("/").pop();
			File.saveContent(outPath, Json.stringify(characterData, null, "\t"));
			status.text = "Saved: " + outPath;
		}
		catch (e:Dynamic) status.text = "Save failed: " + Std.string(e);
	}

	override public function update(delta:Int):Void
	{
		super.update(delta);

		if (HID.keyHeld(HIDKey.L))
		{
			if (controls.GAME_UP_P) loadCharacter(selectedFile - 1);
			if (controls.GAME_DOWN_P) loadCharacter(selectedFile + 1);
		}
		else
		{
			if (controls.GAME_UP_P && animations.length > 0)
			{
				selectedAnimation = (selectedAnimation - 1 + animations.length) % animations.length;
				refreshAnimations();
			}
			if (controls.GAME_DOWN_P && animations.length > 0)
			{
				selectedAnimation = (selectedAnimation + 1) % animations.length;
				refreshAnimations();
			}
		}

		if (controls.GAME_LEFT_P) changeFPS(-1);
		else if (controls.GAME_RIGHT_P) changeFPS(1);
		if (HID.keyPressed(HIDKey.X)) addAnimation();
		if (HID.keyPressed(HIDKey.Y)) toggleLoop();
		if (HID.keyPressed(HIDKey.SELECT)) removeAnimation();
		if (HID.keyPressed(HIDKey.START)) save();
		if (controls.BACK) GameState.switchState(new EditorState());
	}
}