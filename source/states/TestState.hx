package states;

import bin.BIN;
import sys.FileSystem;

import citro.CitroG;
import citro.object.CitroCamera;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.object.CitroText;
import data.backend.GameState;
import data.backend.Paths;
import data.controls.Controls;
import data.objects.Player;
import states.menus.CharacterState;
import substates.PauseSubState;

@:headerInclude("3ds.h")
class TestState extends GameState
{
	public static var instance:TestState;

	public var player:Player;
	public var partner:Player;
	public var camera:CitroCamera;

	private var solids:CitroGroup;
	private var decor:CitroGroup;
	private var hills:Array<CitroSprite> = [];
	private var hillBaseX:Array<Float> = [];
	private var hillBaseY:Array<Float> = [];

	private var levelStartY:Float = 0;
	private var worldWidth:Float = 10000;
	private var paused:Bool = false;
	private var debugText:CitroText;

	var controls(get, never):Controls;
	inline function get_controls() return Controls.instance;

	public function new()
	{
		super();
		instance = this;
	}

	override public function create():Void
	{
		super.create();

		camera = new CitroCamera(false);
		camera.lerp = 0.05;
		add(camera);
		var sky = new CitroSprite(0, 0);
		sky.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF69BEFF);
		sky.bottom = false;
		hills.push(sky);
		hillBaseX.push(0);
		hillBaseY.push(0);
		camera.add(sky);
		var hillColors:Array<Int> = [0xFF5ABE64, 0xFF37A050, 0xFF288746];
		for (i in 0...18)
		{
			var hill = new CitroSprite();
			hill.makeGraphic(300, 160, hillColors[i % 3]);
			hill.bottom = false;
			hills.push(hill);
			hillBaseX.push(-900 + i * 420);
			hillBaseY.push(120 + (i % 3) * 20);
			camera.add(hill);
		}

		solids = new CitroGroup();
		decor = new CitroGroup();
		camera.add(decor);
		camera.add(solids);

		loadBinLevel("AliA-Town/MyLevel");

		if (solids.length == 0)
		{
			levelStartY = CitroG.HEIGHT - 48;
			worldWidth = 10000;
			var dirt = new CitroSprite(0, levelStartY);
			dirt.makeGraphic(64, 48, 0xFF824E2A);
			dirt.scale.x = worldWidth / 64;
			dirt.bottom = false;
			solids.add(dirt);
		}

		var characterName:String = CharacterState.selectedCharacter;
		if (characterName == null || characterName.length == 0) characterName = Player.DEFAULT_CHARACTER;
		var mainChar = characterName == "Ellawy+" ? "Ellawy" : characterName;
		var partnerChar = characterName == "Ellawy+" ? "Hamedo" : "";

		var spawnX:Float = 100;
		var spawnY:Float = levelStartY - 150;

		player = new Player(spawnX, spawnY, mainChar, false);
		player.grounded = false;
		camera.add(player);

		if (partnerChar != "")
		{
			partner = new Player(spawnX - 50, spawnY, partnerChar, true);
			partner.followTarget = player;
			partner.grounded = false;
			partner.moveSpeed *= 0.85;
			partner.maxMoveSpeed *= 0.85;
			camera.add(partner);
		}

		camera.follow(player, true);

		debugText = new CitroText(10, 8, "TEST STATE - BIN LEVEL LOADER");
		debugText.scale.set(0.45, 0.45);
		debugText.color = 0xFFFFFFFF;
		debugText.bottom = false;
		add(debugText);

		if (CitroG.sound.currentMusic != null) CitroG.sound.currentMusic.resume();
	}

	private function loadBinLevel(levelPath:String):Void
	{
		var targetPath:String = Paths.getPath('levels/$levelPath.bin');
		if (!FileSystem.exists(targetPath))
		{
			trace('[TestState] Level not found: $levelPath');
			return;
		}

		try
		{
			var obj = BIN.read(targetPath).asObject();
			if (obj == null) return;

			var cols:Int = obj.get("cols").asInt(40);
			var rows:Int = obj.get("rows").asInt(24);
			var tileSize:Int = obj.get("tileSize").asInt(32);
			var tilesArray = obj.get("tiles").asArray();
			if (tilesArray == null) return;

			levelStartY = CitroG.HEIGHT - (rows * tileSize) - 48;
			if (levelStartY < 0) levelStartY = 0;
			worldWidth = cols * tileSize;

			for (y in 0...rows)
			{
				var rowBin = tilesArray.get(y).asArray();
				if (rowBin == null) continue;
				for (x in 0...cols)
				{
					var tileValue:Int = rowBin.get(x).asInt(0);
					if (tileValue <= 0) continue;

					var color:Int = switch (tileValue)
					{
						case 1: 0xFF824E2A;
						case 2: 0xFF46B441;
						case 3: 0xFF00FFFF;
						case 4: 0xFFFFA500;
						case 5: 0xFFFF00FF;
						default: 0xFFFFFFFF;
					}

					var tile = new CitroSprite(x * tileSize, levelStartY + y * tileSize);
					tile.makeGraphic(tileSize, tileSize, color);
					tile.bottom = false;
					if (tileValue == 2) solids.add(tile);
					else decor.add(tile);
				}
			}
			trace('[TestState] Loaded BIN level: $targetPath');
		}
		catch (e:Dynamic) trace('[TestState] Failed to load BIN level: $e');
	}

	override public function update(delta:Int):Void
	{
		super.update(delta);

		if (paused && CitroG.substate == null)
		{
			paused = false;
			if (CitroG.sound.currentMusic != null) CitroG.sound.currentMusic.resume();
		}

		if (player == null) return;

		if (!paused)
		{
			handleInput(delta);
			clampPlayerToWorld();

			for (tile in solids.members)
			{
				if (tile == null || !tile.exists) continue;
				var t:CitroSprite = cast tile;
				player.snapToFloorTop(t);
				if (partner != null) partner.snapToFloorTop(t);
			}
			player.updateGroundState();
			if (partner != null) partner.updateGroundState();
			for (i in 0...hills.length)
			{
				var fx:Float = i == 0 ? 0 : 0.35;
				var fy:Float = i == 0 ? 0 : 0.55;
				hills[i].x = hillBaseX[i] + camera.viewX * (1 - fx);
				hills[i].y = hillBaseY[i] + camera.viewY * (1 - fy);
			}
		}

		if (!paused && controls.PAUSE)
		{
			CitroG.sound.play(Paths.sound('cancel_sound'));
			openPauseMenu();
		}
	}

	private function handleInput(delta:Int):Void
	{
		var direction:Float = 0;
		if (controls.GAME_LEFT) direction -= 1;
		if (controls.GAME_RIGHT) direction += 1;

		player.moveCharacter(direction, controls.justPressed('jump'), controls.GAME_UP, controls.GAME_DOWN, controls.pressed('power'));
		if (partner != null) partner.updatePartnerAI(delta / 1000.0);
	}

	private function clampPlayerToWorld():Void
	{
		var rightLimit:Float = Math.max(0, worldWidth - player.width);
		if (player.x < 0) { player.x = 0; if (player.velocity.x < 0) player.velocity.x = 0; }
		else if (player.x > rightLimit) { player.x = rightLimit; if (player.velocity.x > 0) player.velocity.x = 0; }
	}

	public function openPauseMenu():Void
	{
		if (paused) return;
		paused = true;
		if (CitroG.sound.currentMusic != null) CitroG.sound.currentMusic.pause();
		openSubstate(new PauseSubState());
	}

	override public function destroy():Void
	{
		hills = [];
		player = null;
		partner = null;
		super.destroy();
	}
}