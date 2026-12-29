package data.objects;

import citro.CitroG;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.object.CitroText;
import data.backend.Paths;
import data.controls.Controls;

/**
 * Plays a pre-rendered "video" as sprite sheets.
 *  - singleSheet = true  : one t3x grid  (videos/name.t3x)
 *  - singleSheet = false : many t3x grids (videos/name_0.t3x, name_1.t3x, ...)
 *                          each sheet holds cols*rows frames; maxFrames is REQUIRED.
 */
class VideoSprite extends CitroGroup
{
	public var finishCallback:Void->Void = null;
	public var onSkip:Void->Void = null;
	public var loaded(default, null):Bool = false;
	public var canSkip(default, set):Bool = false;
	public var holdingTime:Float = 0;
	public var waiting:Bool = false;

	final _timeToSkip:Float = 1;

	public var screen:CitroSprite;
	private var skipBG:CitroSprite;
	private var skipFill:CitroSprite;
	private var skipLabel:CitroText;
	private var sheetStart:Int = 0;

	private var videoName:String;
	private var singleSheet:Bool;
	private var frameWidth:Float;
	private var frameHeight:Float;
	private var fps:Float;
	private var cols:Int = 0;
	private var totalFrames:Int = 0;
	private var framesPerSheet:Int = 0;
	private var curFrame:Int = 0;
	private var curSheet:Int = 0;
	private var frameAcc:Float = 0;
	private var loop:Bool = false;
	private var paused:Bool = false;
	private var alreadyDestroyed:Bool = false;

	public function new(videoName:String, isWaiting:Bool, canSkip:Bool = false, shouldLoop:Dynamic = false,
			?frameWidth:Float = 100, ?frameHeight:Float = 60, ?fps:Float = 15,
			?maxFrames:Int = 0, ?singleSheet:Bool = true)
	{
		super();
		this.videoName = videoName;
		this.singleSheet = singleSheet;
		waiting = isWaiting;
		loop = shouldLoop == true;
		this.frameWidth = frameWidth;
		this.frameHeight = frameHeight;
		this.fps = fps > 0 ? fps : 15;

		screen = new CitroSprite(0, 0);
		screen.bottom = false;

		var firstPath = singleSheet
			? Paths.getPath('videos/$videoName.t3x')
			: Paths.getPath('videos/${videoName}_0.t3x');
		loaded = screen.loadGraphic(firstPath);

		if (loaded)
		{
			cols = Std.int(screen.sheetWidth / frameWidth);
			var rows:Int = Std.int(screen.sheetHeight / frameHeight);
			framesPerSheet = cols * rows;

			if (singleSheet)
			{
				loaded = screen.loadGraphic(Paths.getPath('videos/$videoName.t3x'));
			}
			else
			{
				loaded = screen.loadGraphic(Paths.getPath('videos/${videoName}_0.t3x'));
				if (!loaded && screen.loadGraphic(Paths.getPath('videos/${videoName}_1.t3x')))
				{
					sheetStart = 1;
					loaded = true;
				}
			}

			if (loaded)
			{
				cols = Std.int(screen.sheetWidth / frameWidth);
				var rows:Int = Std.int(screen.sheetHeight / frameHeight);
				framesPerSheet = cols * rows;
				if (singleSheet)
				{
					totalFrames = framesPerSheet;
					if (maxFrames > 0 && maxFrames < totalFrames) totalFrames = maxFrames;
				}
				else
				{
					if (maxFrames <= 0) { trace('[VideoSprite] multi-sheet needs maxFrames'); loaded = false; }
					else totalFrames = maxFrames;
				}
				if (loaded)
				{
					screen.scale.set(CitroG.WIDTH / frameWidth, CitroG.HEIGHT / frameHeight);
					setFrameIndex(0);
					add(screen);
				}
			}
		}

		if (!loaded)
		{
			trace('[VideoSprite] Failed to load $firstPath');
			screen.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF000000);
			add(screen);
		}

		if (canSkip) this.canSkip = true;
	}

	private function setFrameIndex(index:Int):Void
	{
		curFrame = index;

		if (!singleSheet)
		{
			var sheet = Std.int(index / framesPerSheet);
			if (sheet != curSheet)
			{
				var p = Paths.getPath('videos/${videoName}_$sheet.t3x');
				if (!screen.loadGraphic(p))
				{
					trace('[VideoSprite] Missing sheet: $p — ending video');
					finishVideo();
					return;
				}
				curSheet = sheet;
			}
		}

		var local:Int = singleSheet ? index : (index % framesPerSheet);
		var col:Int = local % cols;
		var row:Int = Std.int(local / cols);
		screen.setSourceRect(col * frameWidth, row * frameHeight, frameWidth, frameHeight);
	}

	function set_canSkip(newValue:Bool):Bool
	{
		canSkip = newValue;
		if (canSkip && skipBG == null)
		{
			skipBG = new CitroSprite(CitroG.WIDTH - 78, CitroG.HEIGHT - 22);
			skipBG.makeGraphic(64, 10, 0xFF202630);
			skipBG.bottom = false;
			add(skipBG);

			skipFill = new CitroSprite(CitroG.WIDTH - 76, CitroG.HEIGHT - 20);
			skipFill.makeGraphic(60, 6, 0xFFFFFFFF);
			skipFill.scale.x = 0;
			skipFill.bottom = false;
			add(skipFill);

			skipLabel = new CitroText(CitroG.WIDTH - 78, CitroG.HEIGHT - 36, "HOLD A");
			skipLabel.scale.set(0.3, 0.3);
			skipLabel.color = 0xFFFFFFFF;
			skipLabel.bottom = false;
			add(skipLabel);
		}
		return canSkip;
	}

	override public function update():Bool
	{
		if (alreadyDestroyed) return false;
		var elapsed:Float = CitroG.deltaTime / 1000.0;

		if (loaded && !paused)
		{
			frameAcc += elapsed;
			var step:Float = 1.0 / fps;
			while (frameAcc >= step)
			{
				frameAcc -= step;
				var next:Int = curFrame + 1;
				if (next >= totalFrames)
				{
					if (loop) next = 0;
					else { finishVideo(); return false; }
				}
				setFrameIndex(next);
			}
		}

		if (canSkip && Controls.instance != null)
		{
			if (Controls.instance.pressed('accept'))
				holdingTime = Math.max(0, Math.min(_timeToSkip, holdingTime + elapsed));
			else if (holdingTime > 0)
				holdingTime = Math.max(0, holdingTime - elapsed * 3);

			if (skipFill != null)
			{
				skipFill.scale.x = holdingTime / _timeToSkip;
				skipFill.alpha = 0.3 + 0.7 * (holdingTime / _timeToSkip);
			}

			if (holdingTime >= _timeToSkip)
			{
				trace('[VideoSprite] Skipped');
				if (onSkip != null) onSkip();
				finishCallback = null;
				destroy();
				return false;
			}
		}

		return super.update();
	}

	function finishVideo():Void
	{
		if (alreadyDestroyed) return;
		var cb = finishCallback;
		finishCallback = null;
		destroy();
		if (cb != null) cb();
	}

	public function play():Void paused = false;
	public function resume():Void paused = false;
	public function pause():Void paused = true;

	override public function destroy():Void
	{
		if (alreadyDestroyed) return;
		alreadyDestroyed = true;
		finishCallback = null;
		onSkip = null;
		if (screen != null) { screen.destroy(); screen = null; }
		if (skipBG != null) { skipBG.destroy(); skipBG = null; }
		if (skipFill != null) { skipFill.destroy(); skipFill = null; }
		if (skipLabel != null) { skipLabel.destroy(); skipLabel = null; }
		super.destroy();
	}
}






















