package data.objects;

import haxe.Json;
import EReg;
import citro.CitroG;
import citro.object.CitroAnimate;
import citro.object.CitroSprite;
import citro.object.CitroObject.CitroVector2D;
import citro.object.CitroObject.CitroAxes;
import citro.object.CitroObject.CitroAcceleration;
import citro.math.CitroMath;
import data.backend.Paths;

using StringTools;

typedef CharacterFile = {
	var charName:String;
	var anim:Array<AnimArray>;
}

typedef AnimArray = {
	var name:String;
	var image:String;
	var prefix:String;
	var offsets:Array<Int>;
	var loop:Bool;
	var scale:Float;
	var fps:Int;
	var indices:Array<Int>;
}

class Player extends CitroAnimate
{
	public static final DEFAULT_CHARACTER:String = 'Ellawy';

	public var curCharacter:String = DEFAULT_CHARACTER;
	public var animOffsets:Map<String, Array<Dynamic>> = new Map();
	public var animScales:Map<String, Float> = new Map();
	public var animPrefixes:Map<String, String> = new Map();
	public var animLoops:Map<String, Bool> = new Map();
	public var animationsArray:Array<AnimArray> = [];

	public var isPartner:Bool = false;
	public var followTarget:Player = null;
	public var partnerFlipDeadzone:Float = 12;
	public var partnerFollowDistance:Float = 50;
	public var partnerJumpCooldown:Float = 0;
	public var bodyWidth:Float = 0;
	public var bodyHeight:Float = 0;
	public var debugMode:Bool = ClientPrefs.getGameplaySetting("debugMode");
	public var velocity:CitroVector2D = new CitroVector2D();
	public var maxVelocity:CitroVector2D = new CitroVector2D();
	public var prevY:Float = 0;

	public var moveSpeed:Float = 260;
	public var maxMoveSpeed:Float = 260;
	public var boostEnergy:Float = 100;
	public var maxBoostEnergy:Float = 100;
	public var isBoosting:Bool = false;
	public var boostDrainRate:Float = 34;
	public var boostRechargeRate:Float = 22;
	public var boostSpeedMultiplier:Float = 1.65;
	public var moveAcceleration:Float = 1800;
	public var moveFriction:Float = 2200;

	public var jumpSpeed:Float = 560;
	public var gravityForce:Float = 1500;
	public var maxFallSpeed:Float = 1000;

	public var canMove:Bool = true;
	public var grounded:Bool = false;
	public var moveDirection:Int = 0;
	private var lastMovementAnimation:String = "";
	public var isJumping:Bool = false;
	public var hasJumped:Bool = false;

	public var isSpindashing:Bool = false;
	public var spindashCharge:Int = 0;
	private var spindashMaxCharge:Int = 8;

	private var idleTimer:Float = 0;

	public var flipX(get, set):Bool;
	inline function get_flipX():Bool return atlasSprite != null && atlasSprite.flipX;
	inline function set_flipX(v:Bool):Bool { if (atlasSprite != null) atlasSprite.flipX = v; return v; }

	public function new(x:Float, y:Float, character:String = 'Ellawy', ?isPartner:Bool = false)
	{
		super();
		this.x = x;
		this.y = y;
		this.isPartner = isPartner;
		velocity.set(0, 0);
		maxVelocity.set(260, 1000);
		bottom = false;

		if (character == null || character.length == 0) character = DEFAULT_CHARACTER;
		curCharacter = character;
		loadCharacter();

		if (curCharacter.toLowerCase() == 'ellawy')
		{
			moveSpeed = 820; maxMoveSpeed = 820;
			moveAcceleration = 3200; moveFriction = 1050;
			jumpSpeed = 620; maxFallSpeed = 1150;
		}
		else if (curCharacter.toLowerCase() == 'hamedo')
		{
			moveSpeed = 720; maxMoveSpeed = 720;
			moveAcceleration = 2800; moveFriction = 1050;
			jumpSpeed = 620; maxFallSpeed = 1150;
		}
		setupPhysics();
	}

	public static function sanitizeJson(raw:String):String
	{
		if (raw == null || raw.length == 0) return "";
		if (raw.length >= 3 && raw.charCodeAt(0) == 0xEF && raw.charCodeAt(1) == 0xBB && raw.charCodeAt(2) == 0xBF)
			raw = raw.substr(3);
		else if (raw.length >= 2 && raw.charCodeAt(0) == 0xFF && raw.charCodeAt(1) == 0xFE)
			raw = raw.substr(2);
		else if (raw.length > 0 && (raw.charCodeAt(0) == 0xFEFF || raw.charCodeAt(0) == 0xFFFE))
			raw = raw.substr(1);
		var buf = new StringBuf();
		for (i in 0...raw.length)
		{
			var c = raw.charCodeAt(i);
			if (c == 9 || c == 10 || c == 13) { buf.addChar(c); continue; }
			if (c == 0 || c == 65533 || c == 0xFFFE) continue;
			if (c >= 32) buf.addChar(c);
		}
		raw = buf.toString();
		raw = new EReg('"([^"]*?)\\s+"(\\s*[:,}\\]])', "g").replace(raw, '"$1"$2');
		raw = new EReg('"\\s+([^"]*?)"(\\s*:)', "g").replace(raw, '"$1"$2');
		var first = raw.indexOf("{");
		var last = raw.lastIndexOf("}");
		if (first >= 0 && last > first) raw = raw.substr(first, last - first + 1);

		return raw;
	}

	static function stripTrailingDigits(s:String):String
	{
		if (s == null) return "";
		var i = s.length - 1;
		while (i >= 0 && s.charCodeAt(i) >= '0'.code && s.charCodeAt(i) <= '9'.code) i--;
		return s.substr(0, i + 1);
	}

	public function hasAnim(name:String):Bool
	{
		if (animations.exists(name) || frames.exists('$name-0')) return true;
		for (key in frames.keys()) if (key.startsWith('$name-')) return true;
		return false;
	}

	private function loadCharacter():Void
	{
		var jsonKey:String = 'characters/$curCharacter/$curCharacter.json';
		var jsonText:String = Paths.getTextFromFile(jsonKey, false);
		if (jsonText == null)
		{
			var lower:String = curCharacter.toLowerCase();
			jsonText = Paths.getTextFromFile('characters/$lower/$lower.json', false);
		}
		if (jsonText != null)
		{
			try loadCharacterFile(Json.parse(sanitizeJson(jsonText)))
			catch (e:Dynamic) trace('[Player] Could not parse "$curCharacter": $e');
		}
		else trace('[Player] Character JSON not found: $curCharacter');

		if (hasAnim('idle')) { playAnim('idle'); lastMovementAnimation = 'idle'; }
		else if (animationsArray.length > 0 && hasAnim(animationsArray[0].name))
		{
			playAnim(animationsArray[0].name);
			lastMovementAnimation = animationsArray[0].name;
		}
	}

	public function loadCharacterFile(json:CharacterFile):Void
	{
		if (json == null) return;
		animationsArray = json.anim != null ? json.anim : [];

		var firstImage:String = null;
		var firstAnim:String = "";
		for (anim in animationsArray)
		{
			if (anim == null || anim.name == null || anim.name.length == 0) continue;
			var imageName:String = anim.image != null && anim.image.length > 0 ? anim.image : curCharacter;
			var prefix:String = stripTrailingDigits(
				anim.prefix != null && anim.prefix.length > 0 ? anim.prefix : anim.name);
			var s:Float = anim.scale > 0 ? anim.scale : 1;

			animScales.set(anim.name, s);
			animPrefixes.set(anim.name, prefix);
			animLoops.set(anim.name, anim.loop);

			if (anim.offsets != null && anim.offsets.length >= 2) addOffset(anim.name, anim.offsets[0], anim.offsets[1]);
			else addOffset(anim.name, 0, 0);

			if (firstImage == null) { firstImage = imageName; firstAnim = prefix; }
			if (anim.indices != null && anim.indices.length > 0)
				addAnim(prefix, anim.indices);
		}

		if (firstImage != null)
		{
			var ceaPath = Paths.getPath('characters/$curCharacter/$firstImage.cea');
			reloadCEA(ceaPath, firstAnim);
			framerate = 24;
		}
	}

	public function setupPhysics():Void
	{
		maxVelocity.set(maxMoveSpeed, maxFallSpeed);
	}

	public function moveCharacter(direction:Float, jumpPressed:Bool, upPressed:Bool, downPressed:Bool, powerPressed:Bool):Void
	{
		var elapsed:Float = CitroG.deltaTime / 1000.0;

		if (!canMove)
		{
			isBoosting = false;
			boostEnergy = Math.min(maxBoostEnergy, boostEnergy + boostRechargeRate * elapsed);
			stopHorizontalMovement();
			updateMovementAnimation(upPressed, downPressed, jumpPressed, powerPressed);
			return;
		}

		if (direction != 0 || jumpPressed || upPressed || downPressed || powerPressed) idleTimer = 0;
		direction = CitroMath.clamp(direction, -1, 1);
		if (direction < 0) { moveDirection = -1; flipX = true; }
		else if (direction > 0) { moveDirection = 1; flipX = false; }

		isBoosting = powerPressed && direction != 0 && boostEnergy > 0;
		if (isBoosting) boostEnergy = Math.max(0, boostEnergy - boostDrainRate * elapsed);
		else boostEnergy = Math.min(maxBoostEnergy, boostEnergy + boostRechargeRate * elapsed);

		var targetMoveSpeed:Float = isBoosting ? maxMoveSpeed * boostSpeedMultiplier : moveSpeed;
		maxVelocity.x = targetMoveSpeed;

		var isOnGround:Bool = grounded;
		if (isOnGround && Math.abs(velocity.x) <= 20)
		{
			if (downPressed && jumpPressed) { isSpindashing = true; velocity.x = 0; }
			else if (isSpindashing && jumpPressed) { if (spindashCharge < spindashMaxCharge) spindashCharge++; }
			else if (!downPressed && isSpindashing)
			{
				isSpindashing = false;
				var launchSpeed = 900 + spindashCharge * 100;
				var launchDir = moveDirection != 0 ? moveDirection : (flipX ? -1 : 1);
				velocity.x = launchDir * launchSpeed;
				spindashCharge = 0;
			}
			else { isSpindashing = false; spindashCharge = 0; }
		}
		else { isSpindashing = false; spindashCharge = 0; }

		if (jumpPressed && isOnGround && !isSpindashing)
		{
			velocity.y = -jumpSpeed;
			grounded = false;
			isJumping = true;
			hasJumped = true;
		}

		if (!isSpindashing)
		{
			if (direction != 0)
			{
				var blend:Float = 1 - Math.exp(-moveAcceleration * elapsed / Math.max(targetMoveSpeed, 1));
				velocity.x = CitroMath.lerp(velocity.x, direction * targetMoveSpeed, blend);
			}
			else stopHorizontalMovement();
		}

		updateMovementAnimation(upPressed, downPressed, jumpPressed, powerPressed);
	}

	private function stopHorizontalMovement():Void
	{
		var elapsed:Float = CitroG.deltaTime / 1000.0;
		if (Math.abs(velocity.x) < 10) { velocity.x = 0; return; }
		if (velocity.x > 0) { velocity.x -= moveFriction * elapsed; if (velocity.x < 0) velocity.x = 0; }
		else { velocity.x += moveFriction * elapsed; if (velocity.x > 0) velocity.x = 0; }
	}

	public function updateMovementAnimation(upPressed:Bool, downPressed:Bool, jumpPressed:Bool, powerPressed:Bool):Void
	{
		var isOnGround:Bool = grounded;

		if (isSpindashing || (isOnGround && Math.abs(velocity.x) > moveSpeed))
		{ playMovementAnimation('spinning', 'idle'); return; }

		if (!isOnGround)
		{
			if (isJumping || hasJumped) playMovementAnimation('spinning', 'jump');
			else playMovementAnimation('fall', 'idle');
			return;
		}

		if (Math.abs(velocity.x) <= 10)
		{
			if (upPressed) { playMovementAnimation('up', 'idle'); return; }
			if (downPressed) { playMovementAnimation('down', 'idle'); return; }
			if (powerPressed) playMovementAnimation('power', 'running');
		}

		if (Math.abs(velocity.x) > moveSpeed * 0.75 && (hasAnim('running') || hasAnim('run')))
		{ playMovementAnimation('running', 'run'); return; }

		if (Math.abs(velocity.x) > 10) { playMovementAnimation('walking', 'walk'); return; }
		playMovementAnimation('idle', 'waiting');
	}

	private function playMovementAnimation(preferred:String, fallback:String):Void
	{
		var name:String = hasAnim(preferred) ? preferred : fallback;
		if (!hasAnim(name) || lastMovementAnimation == name) return;
		playAnim(name);
		lastMovementAnimation = name;
	}

	public function updateGroundState():Void
	{
		if (grounded) { isJumping = false; hasJumped = false; }
	}

	public static inline var DS_SCALE_DIV:Float = 4.0;

	public function playAnim(AnimName:String, Force:Bool = false, Reversed:Bool = false, Frame:Int = 0):Void
	{
		var target:String = AnimName;
		if (!hasAnim(target) && animPrefixes.exists(AnimName)) target = animPrefixes.get(AnimName);
		if (!play(target)) return;
		looped = animLoops.exists(AnimName) ? animLoops.get(AnimName) : true;

		if (animScales.exists(AnimName))
		{
			var s:Float = animScales.get(AnimName) / DS_SCALE_DIV;
			scale.set(s, s);
		}
		if (bodyWidth <= 0 || bodyHeight <= 0) { bodyWidth = width; bodyHeight = height; }
	}

	public function addOffset(name:String, x:Float = 0, y:Float = 0):Void animOffsets.set(name, [x, y]);

	override public function update():Bool
	{
		var elapsed:Float = CitroG.deltaTime / 1000.0;
		prevY = y;
		velocity.y += gravityForce * elapsed;
		if (velocity.y > maxFallSpeed) velocity.y = maxFallSpeed;
		if (velocity.x > maxVelocity.x) velocity.x = maxVelocity.x;
		if (velocity.x < -maxVelocity.x) velocity.x = -maxVelocity.x;
		x += velocity.x * elapsed;
		y += velocity.y * elapsed;

		if (Math.abs(velocity.x) <= 10 && grounded) idleTimer += elapsed;
		else idleTimer = 0;
		var offX:Float = 0, offY:Float = 0;
		if (animOffsets.exists(curAnim))
		{
			offX = animOffsets.get(curAnim)[0];
			offY = animOffsets.get(curAnim)[1];
		}
		var rx:Float = x, ry:Float = y;
		x -= offX; y -= offY;
		var result:Bool = super.update();
		x = rx; y = ry;
		if (bodyWidth > 0 && bodyHeight > 0) { width = bodyWidth; height = bodyHeight; }
		return result;
	}

	public function snapToFloorTop(floor:CitroSprite):Void
	{
		if (floor == null || !floor.exists || velocity.y < 0) return;
		var fw:Float = floor.width * floor.scale.x;
		if (x + width <= floor.x || x >= floor.x + fw) return;

		var top:Float = floor.y;
		var feet:Float = y + height;
		var prevFeet:Float = prevY + height;
		if (feet > top && prevFeet <= top + 2)
		{
			y = top - height;
			velocity.y = 0;
			grounded = true;
		}
	}

	public function updatePartnerAI(elapsed:Float):Void
	{
		if (followTarget == null) return;
		if (partnerJumpCooldown > 0) partnerJumpCooldown -= elapsed;

		var myCenterX:Float = x + width * 0.5;
		var targetCenterX:Float = followTarget.x + followTarget.width * 0.5;
		var sideDiff:Float = targetCenterX - myCenterX;
		if (sideDiff < -partnerFlipDeadzone) flipX = true;
		else if (sideDiff > partnerFlipDeadzone) flipX = false;

		var idealX:Float = followTarget.x + partnerFollowDistance * (followTarget.flipX ? -1 : 1);
		var diffX:Float = idealX - x;
		var heightDiff:Float = y - followTarget.y;
		var targetInAir:Bool = followTarget.hasJumped && !followTarget.grounded;

		if (grounded && partnerJumpCooldown <= 0 && targetInAir
			&& Math.abs(sideDiff) < 220 && heightDiff > -40 && heightDiff < 170)
		{
			velocity.y = -jumpSpeed * 0.95;
			grounded = false;
			isJumping = true;
			hasJumped = true;
			partnerJumpCooldown = 0.35;
		}

		if (Math.abs(diffX) > 30)
		{
			var dir:Int = diffX > 0 ? 1 : -1;
			moveDirection = dir;
			var blend:Float = 1 - Math.exp(-moveAcceleration * elapsed / Math.max(moveSpeed, 1));
			velocity.x = CitroMath.lerp(velocity.x, dir * moveSpeed * 0.9, blend);
		}
		else
		{
			if (velocity.x > 0) { velocity.x -= moveFriction * elapsed; if (velocity.x < 0) velocity.x = 0; }
			else if (velocity.x < 0) { velocity.x += moveFriction * elapsed; if (velocity.x > 0) velocity.x = 0; }
		}

		updateMovementAnimation(false, false, false, false);
	}
}






















