package states;

import citro.backend.CitroTimer;
import citro.CitroG;
import citro.object.CitroObject;
import citro.backend.CitroDirectionFlags;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.backend.CitroColor;
import citro.backend.CitroSpriteUtil;
import citro.object.CitroGroup;

import data.objects.Player;
import states.menus.CharacterState;
import substates.PauseSubState;

#if mobile
import mobile.data.MobileInputManager;
#end

#if DISCORD_ALLOWED
import data.debug.DiscordRPC;
#end

#if ELLAWY_ALLOWED
import data.scripts.GameEllawyScript;
#end

import citro.backend.CitroBIN;

class TestState extends GameState
{
	public var player:Player;
	public var partner:Player;
	
	private var testGround:FlxSprite;
	private var groundSegments:FlxTypedGroup<FlxSprite>;
	private var backgroundLayers:FlxTypedGroup<FlxSprite>;

	public var debugGroup:FlxTypedGroup<CitroText>;
	public static var instance:TestState;

	private var levelStartY:Float = 0;

	#if mobile
	public var manager:MobileInputManager;
	#end

	#if ELLAWY_ALLOWED
	public var ellawyScripts:Array<GameEllawyScript> = [];
	#end

	public function new():Void
	{
		super();
		instance = this;

		#if mobile
		manager = new MobileInputManager();
		#end
	}

	override public function create():Void
	{
		super.create();

		debugGroup = new FlxTypedGroup<CitroText>();
		add(debugGroup);
		CitroG.camera.bgColor = CitroColor.fromRGB(105, 190, 255);
		backgroundLayers = new FlxTypedGroup<FlxSprite>();
		add(backgroundLayers);

		var hillColors:Array<CitroColor> = [
			CitroColor.fromRGB(90, 190, 100),
			CitroColor.fromRGB(55, 160, 80),
			CitroColor.fromRGB(40, 135, 70)
		];
		for (i in 0...18)
		{
			var hill = new FlxSprite(-900 + i * 420, 210 + (i % 3) * 28);
			hill.makeGraphic(840, 420, CitroColor.TRANSPARENT);
			CitroSpriteUtil.drawCircle(hill, 420, 420, 390, hillColors[i % hillColors.length]);
			hill.scrollFactor.set(0.35, 0.55);
			backgroundLayers.add(hill);
		}
		loadBinLevel("AliA-Town/MyLevel");
		if (groundSegments == null || groundSegments.length == 0) {
			levelStartY = CitroG.height - 48;
			groundSegments = new FlxTypedGroup<FlxSprite>();
			add(groundSegments);
			for (i in 0...34) {
				var dirt = new FlxSprite(-2048 + i * 1024, levelStartY);
				dirt.makeGraphic(1024, 48, CitroColor.fromRGB(130, 78, 42));
				dirt.immovable = true;
				dirt.allowCollisions = CitroDirectionFlags.UP;
				groundSegments.add(dirt);
			}
			testGround = groundSegments.members[0];
		}

		var characterName:String = CharacterState.selectedCharacter;
		if (characterName == null || characterName.length == 0) {
			characterName = Player.DEFAULT_CHARACTER;
		}

		var mainChar:String = characterName;
		var partnerChar:String = "";

		if (characterName == "Ellawy+") {
			mainChar = "Ellawy";
			partnerChar = "Hamedo";
		}
		var spawnX:Float = 100;
		var spawnY:Float = levelStartY - 150; 

		player = new Player(spawnX, spawnY, mainChar, false);
		player.updateHitbox();
		player.velocity.set(0, 0);
		player.grounded = false;
		add(player);

		if (partnerChar != "") {
			partner = new Player(spawnX - 50, spawnY, partnerChar, true);
			partner.followTarget = player;
			partner.updateHitbox();
			partner.velocity.set(0, 0);
			partner.grounded = false;
			partner.moveSpeed *= 0.85;
			partner.maxMoveSpeed *= 0.85;
			add(partner);
		}
		CitroG.camera.follow(player, LOCKON, 0.05);
		CitroG.camera.setScrollBounds(0, 10000, 0, CitroG.height);
		CitroG.camera.deadzone = new citro.backend.CitroRectangle(
			(CitroG.width / 2) - 100, 
			(CitroG.height / 2) - 100, 
			200, 
			200
		);
		var debugText = new CitroText(20, 20, CitroG.width, "TEST STATE - BIN LEVEL LOADER", 24);
		debugText.setFormat(null, 24, CitroColor.WHITE, LEFT, OUTLINE, CitroColor.BLACK);
		debugText.scrollFactor.set(0, 0);
		debugGroup.add(debugText);

		CitroG.sound.music.resume();

		#if mobile
		addCustomDPad('EXITE', 'PLAY');
		addCustomDPadCam();
		#end

		#if DISCORD_ALLOWED
		DiscordClient.changePresence('Testing BIN Loader', null);
		#end
		#if ELLAWY_ALLOWED
		for (folder in Mods.directoriesWithFile(Paths.getSharedPath(), 'scripts/')) {
			for (file in Paths.readDirectory(folder)) {
				if (file.toLowerCase().endsWith('.ellawy')) {
					initEllawyScript(folder + file);
				}
			}
		}
		
		var scriptResult = callOnEllawyScripts('onCreate', []);
		if (scriptResult != null && Reflect.hasField(scriptResult, "charLoad")) {
			var charPath:String = Reflect.field(scriptResult, "charLoad");
			var charName:String = charPath.split("/").pop(); 
			remove(player, true);
			player.destroy();
			player = new Player(spawnX, spawnY, charName, false);
			player.updateHitbox();
			player.velocity.set(0, 0);
			player.grounded = false;
			add(player);
			CitroG.camera.follow(player, LOCKON, 0.05);
			addTextToDebug("Loaded custom character via Ellawy: " + charName, CitroColor.GREEN);
		}
		#end
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (player != null && groundSegments != null) {
			CitroG.collide(player, groundSegments);
			player.updateGroundState();
			
			if (partner != null) {
				CitroG.collide(partner, groundSegments);
				partner.updateGroundState();
				partner.updatePartnerAI(elapsed);
			}
		}

		handleInput();
		if (CitroG.keys.justPressed.ESCAPE || CitroG.keys.justPressed.ENTER || CitroG.keys.justPressed.P
			#if mobile
			|| (customDPad != null && customDPad.pauseButton.justPressed)
			#end
		) {
			CitroG.sound.play(Paths.sound('cancel_sound'));
			openPauseMenu();
		}
	}

	private function handleInput():Void
	{
		if (player == null) return;

		var leftPressed:Bool = CitroG.keys.pressed.LEFT || CitroG.keys.pressed.A;
		var rightPressed:Bool = CitroG.keys.pressed.RIGHT || CitroG.keys.pressed.D;
		var jumpPressed:Bool = CitroG.keys.justPressed.SPACE || CitroG.keys.justPressed.Z;
		var upPressed:Bool = CitroG.keys.pressed.UP || CitroG.keys.pressed.W;
		var downPressed:Bool = CitroG.keys.pressed.DOWN || CitroG.keys.pressed.S;

		#if mobile
		if (customDPad != null) {
			leftPressed = leftPressed || customDPad.buttonLeft.pressed;
			rightPressed = rightPressed || customDPad.buttonRight.pressed;
			upPressed = upPressed || customDPad.buttonUp.pressed;
			downPressed = downPressed || customDPad.buttonDown.pressed;
			jumpPressed = jumpPressed || customDPad.jumpButton.justPressed || customDPad.jumpButton.pressed;
		}
		#end

		var direction:Float = 0;
		if (leftPressed) direction -= 1;
		if (rightPressed) direction += 1;

		player.moveCharacter(direction, jumpPressed, upPressed, downPressed);
	}

	#if ELLAWY_ALLOWED
	public function initEllawyScript(file:String):Void {
		try {
			var sourceCode:String = sys.FileSystem.exists(file) ? sys.io.File.getContent(file) : Paths.getTextFromFile(file);
			if (sourceCode == null) return;
			var script = new data.scripts.GameEllawyScript(file, sourceCode);
			script.set("PlayState", TestState);
			script.set("FlxG", citro.CitroG);
			script.set("Paths", Paths);
			script.set("Mods", Mods);
			ellawyScripts.push(script);
			script.call("onCreate", []);
		} catch (e:Dynamic) {}
	}

	public function callOnEllawyScripts(funcToCall:String, args:Array<Dynamic> = null):Dynamic {
		var returnVal:Dynamic = null;
		if (args == null) args = [];
		for (script in ellawyScripts) {
			if (script != null) {
				var result = script.call(funcToCall, args);
				if (result != null) returnVal = result;
			}
		}
		return returnVal;
	}
	
	public function addTextToDebug(text:String, color:CitroColor):Void {
		if (debugGroup == null) return;
		var newText:CitroText = debugGroup.recycle(CitroText, function() {
			var txt = new CitroText(10, 0, 0, "", 12);
			txt.setFormat(null, 12, CitroColor.WHITE, LEFT, OUTLINE, CitroColor.BLACK);
			txt.scrollFactor.set(0, 0);
			return txt;
		});
		newText.text = text;
		newText.color = color;
		newText.setPosition(10, 50 + (debugGroup.length * 14));
		debugGroup.add(newText);
		citro.backend.CitroTimer.wait(6, function() { if (newText != null) newText.kill(); });
	}
	#end

	private function loadBinLevel(levelPath:String):Void
	{
		#if sys
		var fileName = levelPath + ".bin";
		var targetPath:String = null;

		#if MODS_ALLOWED
		if (Mods.currentModDirectory != null && Mods.currentModDirectory.length > 0) {
			var modPath = Paths.mods(Mods.currentModDirectory + '/levels/' + fileName);
			if (sys.FileSystem.exists(modPath)) targetPath = modPath;
		}
		if (targetPath == null) {
			for (mod in Mods.getGlobalMods()) {
				var modPath = Paths.mods(mod + '/levels/' + fileName);
				if (sys.FileSystem.exists(modPath)) {
					targetPath = modPath;
					break;
		}
			}
		}
		#end
		
		if (targetPath == null) {
			var basePath = 'levels/' + fileName;
			if (sys.FileSystem.exists(basePath)) targetPath = basePath;
		}

		if (targetPath == null) {
			trace("Level not found: " + levelPath);
			return;
		}

		try {
			var binValue = BIN.read(targetPath);
			var obj = binValue.asObject();
			if (obj == null) return;

			var cols = obj.get("cols").asInt(40);
			var rows = obj.get("rows").asInt(24);
			var tileSize = obj.get("tileSize").asInt(32);
			var tilesArray = obj.get("tiles").asArray();
			if (tilesArray == null) return;

			if (groundSegments != null) {
				remove(groundSegments, true);
				groundSegments.destroy();
			}
			groundSegments = new FlxTypedGroup<FlxSprite>();
			add(groundSegments);
			levelStartY = CitroG.height - (rows * tileSize) - 48; 
			if (levelStartY < 0) levelStartY = 0;

			for (y in 0...rows) {
				var rowBin = tilesArray.get(y).asArray();
				if (rowBin == null) continue;

				for (x in 0...cols) {
					var tileValue = rowBin.get(x).asInt(0);
					if (tileValue > 0) {
						var tile = new FlxSprite(x * tileSize, levelStartY + (y * tileSize));
						
						var color = switch(tileValue) {
							case 1: CitroColor.fromRGB(130, 78, 42);
							case 2: CitroColor.fromRGB(70, 180, 65);
							case 3: CitroColor.CYAN;
							case 4: CitroColor.ORANGE;
							case 5: CitroColor.MAGENTA;
							default: CitroColor.WHITE;
						}
						
						tile.makeGraphic(tileSize, tileSize, color);
						if (tileValue == 2) {
							tile.immovable = true;
							tile.allowCollisions = CitroDirectionFlags.UP;
						} else {
							tile.immovable = false;
							tile.allowCollisions = CitroDirectionFlags.NONE;
						}
						
						groundSegments.add(tile);
					}
				}
			}
			
			if (groundSegments.length > 0) {
				testGround = groundSegments.members[0];
			}
			
			trace("Successfully loaded BIN level from: " + targetPath);
		} catch (e:Dynamic) {
			trace("Failed to load BIN level: " + e);
		}
		#else
		trace("BIN loading is only supported on PC/Mobile (sys targets).");
		#end
	}

	public function openPauseMenu():Void {
		CitroG.sound.music.pause();
		openSubState(new PauseSubState());
		#if mobile
		removeCustomDPad();
		#end
	}

	override public function closeSubState():Void {
		CitroG.sound.music.resume();
		super.closeSubState();
		#if mobile
		addCustomDPad('EXITE', 'PLAY');
		addCustomDPadCam();
		#end
	}

	override public function destroy():Void {
		if (groundSegments != null) {
			remove(groundSegments, true);
			groundSegments.destroy();
			groundSegments = null;
		}
		if (player != null) {
			player.destroy();
			player = null;
		}
		if (partner != null) {
			partner.destroy();
			partner = null;
		}
		super.destroy();
	}
}












