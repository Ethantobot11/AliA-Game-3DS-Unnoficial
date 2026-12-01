package states.editors;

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
import data.backend.StageData;
import data.backend.StageData.LevelBin;
import data.controls.Controls;

using StringTools;

/**
 * 3DS Level editor. Top screen = scaled preview canvas, bottom screen = inspector + touch buttons.
 * romfs is READ-ONLY, so levels save to sdmc:/Ali-A_Game/levels/<name>/<name>.ellawy.
 * Controls: D-Pad move object | L+UP/DOWN cycle objects | R+D-Pad world/ground |
 *           X add item | Y add background | SELECT toggle ground | START save | B back.
 */
@:headerInclude("3ds.h")
class LevelEditorState extends GameState
{
	var controls(get, never):Controls;
	inline function get_controls() return Controls.instance;

	static inline var SD_LEVELS:String = "sdmc:/Ali-A_Game/levels";

	var levelName:String;
	var level:LevelBin;
	var selection:Int = 0; // 0 = player, 1..bgLen = backgrounds, rest = flashes

	var preview:CitroGroup;
	var playerMarker:CitroSprite;
	var groundMarker:CitroSprite;
	var backgroundMarkers:Array<CitroSprite> = [];
	var flashMarkers:Array<CitroSprite> = [];

	var inspector:CitroText;
	var status:CitroText;
	var title:CitroText;
	var buttons:Array<{spr:CitroSprite, cb:Void->Void}> = [];

	var canvasX:Float = 8;
	var canvasY:Float = 26;
	var canvasScale:Float = 0.2;

	public function new(?name:String = "NewLevel")
	{
		super();
		levelName = name;
	}

	override public function create():Void
	{
		super.create();
		level = loadLevelData(levelName);
		if (level == null)
		{
			level = new LevelBin();
			level.name = levelName;
			level.stage = levelName;
			level.groundY = 520;
			level.worldWidth = 1920;
			level.playerX = 160;
			level.playerY = 460;
		}
		levelName = level.name;

		var canvasBg = new CitroSprite(0, 0);
		canvasBg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF000000);
		canvasBg.bottom = false;
		add(canvasBg);

		var header = new CitroSprite(0, 0);
		header.makeGraphic(CitroG.WIDTH, 22, 0xFF263449);
		header.bottom = false;
		add(header);

		title = new CitroText(8, 3, "LEVEL / " + levelName);
		title.scale.set(0.45, 0.45);
		title.color = 0xFFFFFFFF;
		title.bottom = false;
		add(title);

		preview = new CitroGroup();
		preview.bottom = false;
		add(preview);

		var bottomBg = new CitroSprite(0, 0);
		bottomBg.makeGraphic(CitroG.BOTTOM_WIDTH, CitroG.HEIGHT, 0xFF101722);
		bottomBg.bottom = true;
		add(bottomBg);

		inspector = new CitroText(8, 6, "");
		inspector.scale.set(0.38, 0.38);
		inspector.color = 0xFF00FFFF;
		inspector.bottom = true;
		add(inspector);

		status = new CitroText(8, 168, "");
		status.scale.set(0.32, 0.32);
		status.color = 0xFF00FF00;
		status.bottom = true;
		add(status);

		addButton(0, "SAVE", saveLevel);
		addButton(1, "ADD BG", addBackground);
		addButton(2, "ADD ITEM", addFlash);
		addButton(3, "DEL", removeSelected);
		addButton(4, "GROUND", toggleGroundLayer);
		addButton(5, "BACK", leaveEditor);

		rebuildPreview();
		refreshUI();
	}

	function addButton(slot:Int, label:String, cb:Void->Void):Void
	{
		var w:Float = 52;
		var x:Float = 2 + slot * (w + 1);
		var spr = new CitroSprite(x, 196);
		spr.makeGraphic(w, 36, 0xFF30445B);
		spr.bottom = true;
		add(spr);
		var txt = new CitroText(x + 4, 206, label);
		txt.scale.set(0.3, 0.3);
		txt.color = 0xFFFFFFFF;
		txt.bottom = true;
		add(txt);
		buttons.push({spr: spr, cb: cb});
	}

	function totalObjects():Int return 1 + level.backgrounds.length + level.flashes.length;
	function selKind():Int return selection == 0 ? 0 : (selection <= level.backgrounds.length ? 1 : 2);
	function selIndex():Int return selKind() == 1 ? selection - 1 : selKind() == 2 ? selection - 1 - level.backgrounds.length : 0;

	function cycleSelection(dir:Int):Void
	{
		selection = (selection + dir + totalObjects()) % totalObjects();
		refreshUI();
	}

	function addBackground():Void
	{
		level.backgrounds.push({image: "levels/" + levelName + "/background", x: 0, y: level.groundY, scrollX: 1000, scrollY: 1000, scaleX: 1000, scaleY: 1000, isGround: false, isMultiple: false, multipleCount: 0});
		selection = level.backgrounds.length;
		rebuildPreview();
		refreshUI();
		status.text = "Background layer added.";
	}

	function addFlash():Void
	{
		level.flashes.push({x: level.playerX + 96, y: level.playerY, value: 1});
		selection = 1 + level.backgrounds.length + level.flashes.length - 1;
		rebuildPreview();
		refreshUI();
		status.text = "Collectible added.";
	}

	function removeSelected():Void
	{
		if (selKind() == 1 && level.backgrounds.length > 0) level.backgrounds.splice(selIndex(), 1);
		else if (selKind() == 2 && level.flashes.length > 0) level.flashes.splice(selIndex(), 1);
		else { status.text = "Player spawn cannot be removed."; return; }
		selection = Std.int(Math.max(0, Math.min(selection, totalObjects() - 1)));
		rebuildPreview();
		refreshUI();
	}

	function toggleGroundLayer():Void
	{
		if (selKind() != 1) { status.text = "Select a background layer first."; return; }
		var layer = level.backgrounds[selIndex()];
		layer.isGround = !layer.isGround;
		if (layer.isGround)
			for (i in 0...level.backgrounds.length) if (i != selIndex()) level.backgrounds[i].isGround = false;
		refreshUI();
	}

	function adjust(dx:Int, dy:Int):Void
	{
		switch (selKind())
		{
			case 0:
				level.playerX += dx;
				if (level.playerY < 0) level.playerY = level.groundY - 24;
				level.playerY += dy;
			case 1:
				if (selIndex() < level.backgrounds.length) { level.backgrounds[selIndex()].x += dx; level.backgrounds[selIndex()].y += dy; }
			case 2:
				if (selIndex() < level.flashes.length) { level.flashes[selIndex()].x += dx; level.flashes[selIndex()].y += dy; }
		}
		refreshUI();
	}

	function refreshUI():Void
	{
		if (level == null) return;
		title.text = "LEVEL / " + level.name;
		canvasScale = 384.0 / Math.max(640, level.worldWidth);

		var kind = selKind();
		var idx = selIndex();
		var typeName = kind == 0 ? "Player Spawn" : kind == 1 ? "BG Layer " + idx : "Flash Item " + idx;
		var px:Int = kind == 0 ? level.playerX : kind == 1 && idx < level.backgrounds.length ? level.backgrounds[idx].x : kind == 2 && idx < level.flashes.length ? level.flashes[idx].x : 0;
		var py:Int = kind == 0 ? (level.playerY >= 0 ? level.playerY : level.groundY - 24) : kind == 1 && idx < level.backgrounds.length ? level.backgrounds[idx].y : kind == 2 && idx < level.flashes.length ? level.flashes[idx].y : 0;

		var out = "Sel: " + typeName + "  X:" + px + " Y:" + py + "\n";
		out += "Objects: 1 player / " + level.backgrounds.length + " bg / " + level.flashes.length + " items\n";
		if (kind == 1 && idx < level.backgrounds.length)
			out += "Scale: " + (level.backgrounds[idx].scaleX / 1000) + "  Ground: " + (level.backgrounds[idx].isGround ? "ON" : "OFF") + "\n";
		out += "World: " + level.worldWidth + "  GroundY: " + level.groundY + "\n";
		out += "Zoom: " + (level.cameraZoom / 1000) + "  DZ: " + level.cameraDeadzoneWidth + "x" + level.cameraDeadzoneHeight + "\n";
		out += "Music: " + (level.music == "" ? "(none)" : level.music) + "\n";
		out += "Pad:move L+UD:select R+Pad:world\nX:item Y:bg SELECT:ground START:save";
		inspector.text = out;
		updatePreview();
	}

	function rebuildPreview():Void
	{
		if (preview == null || level == null) return;
		for (m in preview.members) if (m != null) m.destroy();
		preview.members.splice(0, preview.members.length);
		backgroundMarkers = [];
		flashMarkers = [];
		groundMarker = null;

		if (level.backgrounds.length == 0)
		{
			groundMarker = new CitroSprite();
			groundMarker.makeGraphic(64, 4, 0xFF777777);
			groundMarker.bottom = false;
			preview.add(groundMarker);
		}

		for (bg in level.backgrounds)
		{
			var layer = new CitroSprite();
			var imageKey = bg.image;
			if (imageKey.toLowerCase().endsWith(".png")) imageKey = imageKey.substr(0, imageKey.length - 4);
			if (!layer.loadGraphic("romfs:/assets/images/" + imageKey + ".t3x"))
				layer.makeGraphic(36, 24, 0xFF704050);
			layer.bottom = false;
			preview.add(layer);
			backgroundMarkers.push(layer);
		}

		playerMarker = new CitroSprite();
		playerMarker.makeGraphic(6, 9, 0xFF55CCFF);
		playerMarker.bottom = false;
		preview.add(playerMarker);

		for (flash in level.flashes)
		{
			var marker = new CitroSprite();
			marker.makeGraphic(4, 4, 0xFFFFD700);
			marker.bottom = false;
			preview.add(marker);
			flashMarkers.push(marker);
		}
		updatePreview();
	}

	function updatePreview():Void
	{
		if (level == null) return;
		if (groundMarker != null)
		{
			groundMarker.x = canvasX;
			groundMarker.y = canvasY + level.groundY * canvasScale;
			groundMarker.scale.x = Math.min(384, level.worldWidth * canvasScale) / 64;
		}
		for (i in 0...backgroundMarkers.length)
		{
			if (i >= level.backgrounds.length) break;
			var bg = level.backgrounds[i];
			var marker = backgroundMarkers[i];
			marker.x = canvasX + bg.x * canvasScale;
			marker.y = canvasY + bg.y * canvasScale;
			marker.scale.set(canvasScale * bg.scaleX / 1000, canvasScale * bg.scaleY / 1000);
			marker.alpha = selKind() == 1 && selIndex() == i ? 0.95 : 0.45;
		}
		if (playerMarker != null)
		{
			playerMarker.x = canvasX + level.playerX * canvasScale;
			playerMarker.y = canvasY + (level.playerY >= 0 ? level.playerY : level.groundY - 24) * canvasScale;
			playerMarker.color = selKind() == 0 ? 0xFFFFFFFF : 0xFF55CCFF;
		}
		for (i in 0...flashMarkers.length)
		{
			if (i >= level.flashes.length) break;
			var flash = level.flashes[i];
			var marker = flashMarkers[i];
			marker.x = canvasX + flash.x * canvasScale;
			marker.y = canvasY + flash.y * canvasScale;
			marker.color = selKind() == 2 && selIndex() == i ? 0xFFFFFFFF : 0xFFFFD700;
		}
	}

	function quoteEllawy(value:String):String return Json.stringify(value == null ? "" : value);

	function buildEllawySource():String
	{
		var out = new StringBuf();
		out.add("local level = {\n");
		out.add("  name: " + quoteEllawy(level.name) + ",\n");
		out.add("  stage: " + quoteEllawy(level.stage) + ",\n");
		out.add("  worldWidth: " + level.worldWidth + ",\n");
		out.add("  groundY: " + level.groundY + ",\n");
		out.add("  music: " + quoteEllawy(level.music) + ",\n");
		out.add("  cameraZoom: " + level.cameraZoom + ",\n");
		out.add("  cameraDeadzoneWidth: " + level.cameraDeadzoneWidth + ",\n");
		out.add("  cameraDeadzoneHeight: " + level.cameraDeadzoneHeight + ",\n");
		out.add("  nextStage: " + quoteEllawy(level.nextStage) + ",\n");
		out.add("  player: { x: " + level.playerX + ", y: " + level.playerY + " },\n");
		out.add("  backgrounds: [\n");
		for (i in 0...level.backgrounds.length)
		{
			var item = level.backgrounds[i];
			out.add("    { image: " + quoteEllawy(item.image) + ", x: " + item.x + ", y: " + item.y + ", scrollX: " + item.scrollX + ", scrollY: " + item.scrollY + ", scaleX: " + item.scaleX + ", scaleY: " + item.scaleY + ", isGround: " + (item.isGround ? "true" : "false") + ", isMultiple: " + (item.isMultiple ? "true" : "false") + ", multipleCount: " + item.multipleCount + " }");
			out.add(i + 1 < level.backgrounds.length ? ",\n" : "\n");
		}
		out.add("  ],\n  items: [\n");
		for (i in 0...level.flashes.length)
		{
			var item = level.flashes[i];
			out.add("    { x: " + item.x + ", y: " + item.y + ", value: " + item.value + " }");
			out.add(i + 1 < level.flashes.length ? ",\n" : "\n");
		}
		out.add("  ]\n}\n");
		return out.toString();
	}

	function sdLevelPath():String return SD_LEVELS + "/" + levelName + "/" + levelName + ".ellawy";

	function loadLevelData(name:String):LevelBin
	{
		var sdPath = SD_LEVELS + "/" + name + "/" + name + ".ellawy";
		if (FileSystem.exists(sdPath))
		{
			var loaded = StageData.parseEllawyLevel(name, File.getContent(sdPath));
			if (loaded != null) return loaded;
		}
		return LevelBin.load(name);
	}

	function saveLevel():Void
	{
		try
		{
			var dir = SD_LEVELS + "/" + levelName;
			if (!FileSystem.exists(dir)) ensureDirectory(dir);
			File.saveContent(sdLevelPath(), buildEllawySource());
			status.text = "Saved: " + sdLevelPath();
		}
		catch (e:Dynamic) status.text = "Save failed: " + Std.string(e);
	}

	function ensureDirectory(path:String):Void
	{
		if (path == null || path.length == 0 || FileSystem.exists(path)) return;
		var parent = haxe.io.Path.directory(path);
		if (parent != null && parent.length > 0 && parent != path) ensureDirectory(parent);
		try FileSystem.createDirectory(path) catch (e:Dynamic) {}
	}

	function leaveEditor():Void GameState.switchState(new EditorState());

	override public function update(delta:Int):Void
	{
		super.update(delta);

		var lHeld = HID.keyHeld(HIDKey.L);
		var rHeld = HID.keyHeld(HIDKey.R);

		if (lHeld)
		{
			if (controls.GAME_UP_P) cycleSelection(-1);
			if (controls.GAME_DOWN_P) cycleSelection(1);
		}
		else if (rHeld)
		{
			if (controls.GAME_LEFT_P) { level.worldWidth = Std.int(Math.max(640, level.worldWidth - 320)); refreshUI(); }
			if (controls.GAME_RIGHT_P) { level.worldWidth += 320; refreshUI(); }
			if (controls.GAME_UP_P) { level.groundY = Std.int(Math.max(0, level.groundY - 16)); refreshUI(); }
			if (controls.GAME_DOWN_P) { level.groundY += 16; refreshUI(); }
		}
		else
		{
			if (controls.GAME_LEFT_P) adjust(-16, 0);
			if (controls.GAME_RIGHT_P) adjust(16, 0);
			if (controls.GAME_UP_P) adjust(0, -16);
			if (controls.GAME_DOWN_P) adjust(0, 16);
		}

		if (HID.keyPressed(HIDKey.X)) addFlash();
		if (HID.keyPressed(HIDKey.Y)) addBackground();
		if (HID.keyPressed(HIDKey.SELECT)) toggleGroundLayer();
		if (HID.keyPressed(HIDKey.START)) saveLevel();

		if (HID.keyPressed(HIDKey.TOUCH))
			for (button in buttons)
				if (CitroG.isTouching(button.spr)) { button.cb(); return; }

		if (controls.BACK) leaveEditor();
	}
}