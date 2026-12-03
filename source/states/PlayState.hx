package states;

import citro.CitroG;
import citro.object.CitroCamera;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.object.CitroText;
import data.backend.GameState;
import data.backend.Paths;
import data.controls.Controls;
import data.objects.Player;
import data.objects.BGSprite;
import states.menus.CharacterState;
import data.backend.StageData;
import data.backend.StageData.LevelBin;
import substates.PauseSubState;

class RemotePlayerGhost extends Player
{
	public var netId:String;
	public var nameTag:CitroText;

	public function new(netId:String, name:String)
	{
		super(0, 0, 'Ellawy', false);
		this.netId = netId;
		nameTag = new CitroText(0, 0, name);
		nameTag.scale.set(0.4, 0.4);
		nameTag.color = 0xFF00FFFF;
		nameTag.bottom = false;
	}

	override public function update():Bool
	{
		var r = super.update();
		if (nameTag != null)
		{
			nameTag.x = x + (width / 2) - (nameTag.width * nameTag.scale.x / 2);
			nameTag.y = y - 14;
		}
		return r;
	}
}

@:headerInclude("3ds.h")
class PlayState extends GameState
{
	public var player:Player;
	public var partner:Player;
	public static var curStage:String = 'ATown';
	public static inline var WORLD_SCALE:Float = 400.0 / 1280.0;
	public static var saveSlot:Int = 0;
	public static var noSave:Bool = true;
	public static var instance:PlayState;

	public var camera:CitroCamera;
	private var backgroundLayers:Array<BGSprite> = [];
	private var groundSegments:CitroGroup;
	private var flashGroup:CitroGroup;
	private var flashValues:Map<CitroSprite, Int> = new Map();
	private var levelData:LevelBin;

	private var elapsedTime:Float = 0;
	private var worldWidth:Float = 1920;
	private var flashCount:Int = 0;
	private var scoreValue:Int = 0;
	public var lives:Int = 3;
	private var paused:Bool = false;
	private var stageCompletionStarted:Bool = false;

	public var timer:CitroText;
	public var score:CitroText;
	public var flash:CitroText;
	public var livesHud:CitroText;
	private var boostBarBack:CitroSprite;
	private var boostBarFill:CitroSprite;
	private var boostLabel:CitroText;

	var controls(get, never):Controls;
	inline function get_controls() return Controls.instance;

	public function new() { super(); instance = this; }

	override public function create()
	{
		super.create();

		levelData = LevelBin.load(curStage);
		if (levelData == null)
		{
			trace('[PlayState] Missing level: $curStage');
			GameState.switchState(new MenuState());
			return;
		}
		worldWidth = levelData.worldWidth > 0 ? levelData.worldWidth : 1920;

		camera = new CitroCamera(false);
		camera.lerp = 0.05;
		camera.zoom = levelData.cameraZoom > 0 ? levelData.cameraZoom / 1000 : WORLD_SCALE;
		add(camera);

		for (bg in levelData.backgrounds)
		{
			var key = bg.image;
			if (key.toLowerCase().endsWith('.png')) key = key.substr(0, key.length - 4);
			var layer = new BGSprite(key, bg.x, bg.y, bg.scrollX / 1000, bg.scrollY / 1000);
			layer.bottom = false;

			if (layer.width > 0)
			{
				var sc:Float = CitroG.WIDTH / layer.width;
				layer.scale.set(sc, sc);
			}
			else
			{
				trace('[PlayState] BG t3x failed to load: ' + key);
			}

			layer.attachCamera(camera);
			camera.add(layer);
			backgroundLayers.push(layer);
		}

		groundSegments = new CitroGroup();
		camera.add(groundSegments);
		var groundY:Float = levelData.groundY;
		var floor = new CitroSprite(0, groundY);
		floor.makeGraphic(64, 24, 0x00000000);
		floor.scale.x = worldWidth / 64;
		floor.bottom = false;
		groundSegments.add(floor);

		var characterName = CharacterState.selectedCharacter != null && CharacterState.selectedCharacter.length > 0
			? CharacterState.selectedCharacter : Player.DEFAULT_CHARACTER;
		var mainChar = characterName == "Ellawy+" ? "Ellawy" : characterName;
		var partnerChar = characterName == "Ellawy+" ? "Hamedo" : "";

		var spawnX:Float = levelData.playerX > 0 ? levelData.playerX : 500;
		player = new Player(spawnX, groundY, mainChar, false);
		player.y = groundY - player.height;
		player.grounded = true;
		camera.add(player);

		if (partnerChar != "")
		{
			partner = new Player(spawnX - 50, groundY, partnerChar, true);
			partner.followTarget = player;
			partner.y = groundY - partner.height;
			partner.grounded = true;
			partner.moveSpeed *= 0.80;
			partner.maxMoveSpeed *= 0.80;
			camera.add(partner);
		}

		camera.follow(player, true);
		flashGroup = new CitroGroup();
		camera.add(flashGroup);
		for (data in levelData.flashes)
		{
			var ring = new CitroSprite(data.x, data.y);
			ring.makeGraphic(12, 12, 0xFFFFD700);
			ring.bottom = false;
			flashValues.set(ring, data.value > 0 ? data.value : 1);
			flashGroup.add(ring);
		}

		score = new CitroText(8, 4, "SCORE  0");
		score.scale.set(0.45, 0.45); score.bottom = true; add(score);

		timer = new CitroText(8, 22, "TIME  0'00\"00");
		timer.scale.set(0.45, 0.45); timer.bottom = true; add(timer);

		flash = new CitroText(8, 40, "RINGS  0");
		flash.scale.set(0.45, 0.45); flash.bottom = true; add(flash);

		livesHud = new CitroText(8, CitroG.HEIGHT - 20, "LIVES  x " + lives);
		livesHud.scale.set(0.45, 0.45); livesHud.bottom = true; add(livesHud);

		var boostX:Float = CitroG.BOTTOM_WIDTH - 120;
		boostBarBack = new CitroSprite(boostX, 60);
		boostBarBack.makeGraphic(110, 12, 0xFF101820);
		boostBarBack.bottom = true; add(boostBarBack);

		boostBarFill = new CitroSprite(boostX + 2, 62);
		boostBarFill.makeGraphic(106, 8, 0xFFFFD52A);
		boostBarFill.bottom = true; add(boostBarFill);

		boostLabel = new CitroText(boostX + 30, 74, "BOOST");
		boostLabel.scale.set(0.4, 0.4); boostLabel.bottom = true; add(boostLabel);

		if (levelData.music != null && levelData.music.length > 0)
			CitroG.sound.playMusic(Paths.music(levelData.music), 1.0, true);

		updateBoostHud();
	}

	override public function update(delta:Int)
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
			elapsedTime += delta / 1000.0;
			updateTimeHud();
			clampPlayerToWorld();
			handleInput(delta);

			for (floor in groundSegments.members)
			{
				if (floor == null || !floor.exists) continue;
				var f:CitroSprite = cast floor;
				player.snapToFloorTop(f);
				if (partner != null) partner.snapToFloorTop(f);
			}
			player.updateGroundState();
			if (partner != null) partner.updateGroundState();

			for (item in flashGroup.members)
			{
				if (item == null || !item.exists) continue;
				var ring:CitroSprite = cast item;
				if (CitroG.overlaps(player, ring))
				{
					var value:Int = flashValues.exists(ring) ? flashValues.get(ring) : 1;
					flashCount += value;
					scoreValue += value * 100;
					ring.exists = false;
					ring.visible = false;
					updateFlashHud();
					updateScoreHud();
				}
			}

			if (!stageCompletionStarted && player.x >= worldWidth - player.width - 8)
				completeCurrentAct();
		}

		updateBoostHud();

		if (!paused && controls.PAUSE)
		{
			CitroG.sound.play(Paths.sound('cancel_sound'));
			openPauseMenu();
		}
	}

	private function handleInput(delta:Int)
	{
		var left = controls.GAME_LEFT;
		var right = controls.GAME_RIGHT;
		var jump = controls.justPressed('jump');
		var power = controls.pressed('power');
		var up = controls.GAME_UP;
		var down = controls.GAME_DOWN;

		var direction:Float = 0;
		if (left) direction -= 1;
		if (right) direction += 1;

		player.moveCharacter(direction, jump, up, down, power);
		if (partner != null) partner.updatePartnerAI(delta / 1000.0);
	}

	private function clampPlayerToWorld():Void
	{
		var rightLimit:Float = Math.max(0, worldWidth - player.width);
		if (player.x < 0) { player.x = 0; if (player.velocity.x < 0) player.velocity.x = 0; }
		else if (player.x > rightLimit) { player.x = rightLimit; if (player.velocity.x > 0) player.velocity.x = 0; }
	}

	private function completeCurrentAct():Void
	{
		stageCompletionStarted = true;
		if (StageData.currentAct == 1)
		{
			StageData.currentAct = 2;
			StageData.loadDirectory(curStage, 2);
			GameState.switchState(new PlayState());
			return;
		}
		var nextName = levelData.nextStage != null ? levelData.nextStage : "";
		if (nextName.length == 0) nextName = StageData.getNextStageName(curStage);
		if (nextName.length > 0)
		{
			curStage = nextName;
			StageData.currentAct = 1;
			StageData.loadDirectory(curStage, 1);
			GameState.switchState(new PlayState());
		}
	}

	private function updateFlashHud() { if (flash != null) flash.text = 'RINGS  $flashCount'; }
	private function updateScoreHud() { if (score != null) score.text = 'SCORE  $scoreValue'; }

	private function updateTimeHud()
	{
		if (timer == null) return;
		var total:Int = Std.int(elapsedTime * 100);
		var minutes:Int = Std.int(total / 6000);
		var seconds:Int = Std.int((total % 6000) / 100);
		var centi:Int = total % 100;
		var secText = seconds < 10 ? '0$seconds' : Std.string(seconds);
		var centiText = centi < 10 ? '0$centi' : Std.string(centi);
		timer.text = 'TIME  $minutes\'$secText"$centiText';
	}

	private function updateBoostHud()
	{
		if (player == null || boostBarFill == null) return;
		var amount:Float = Math.max(0, Math.min(1, player.boostEnergy / player.maxBoostEnergy));
		boostBarFill.scale.x = amount;
		boostBarFill.alpha = amount > 0.25 ? 1.0 : 0.65;
		if (boostLabel != null) boostLabel.text = player.isBoosting ? "BOOST!" : "BOOST";
	}

	public function openPauseMenu():Void
	{
		if (paused) return;
		paused = true;
		if (CitroG.sound.currentMusic != null) CitroG.sound.currentMusic.pause();
		CitroG.substate = new PauseSubState();
		CitroG.substate.create();
	}

	override public function destroy()
	{
		backgroundLayers = [];
		flashValues.clear();
		player = null;
		partner = null;
		super.destroy();
	}
}