package states;

import citro.CitroG;
import citro.backend.CitroTimer;
import citro.object.CitroObject;
import citro.object.CitroSprite;
import citro.object.CitroText;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import data.backend.GameState;
import data.backend.Paths;
import data.backend.ClientPrefs;
import data.objects.VideoSprite;

typedef Fade = { obj:CitroObject, from:Float, to:Float, t:Float, dur:Float, ?done:Void->Void };

@:headerInclude("3ds.h")
class TitleState extends GameState
{
	public static var initialized:Bool = false;

	private var introStarted:Bool = false;
	private var titleReady:Bool = false;
	private var transitioning:Bool = false;

	private var fontPath:String = "romfs:/assets/fonts/alafandy.bcfnt";
	private var fontLoaded:Bool = false;

	public var videoCutscene:VideoSprite = null;
	private var person:CitroText;
	private var present:CitroText;
	private var title:CitroText;
	private var press:CitroText;
	private var fades:Array<Fade> = [];

	override public function create():Void
	{
		super.create();
		Paths.clearStoredMemory();
		ClientPrefs.loadPrefs();

		var bg = new CitroSprite(0, 0);
		bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF000000);
		bg.bottom = false;
		add(bg);

		var testText = new CitroText(0, 0, "");
		fontLoaded = testText.loadFont(fontPath);
		testText.destroy();
		if (!fontLoaded)
			trace('[TitleState] WARNING: Custom font failed to load, using system font');

		if (initialized)
			startTitleScreen();
		else
		{
			CitroTimer.start(0.25, function()
			{
				startVideo("alafandy_intro");
				if (videoCutscene != null)
					CitroG.sound.playMusic(Paths.getPath('videos/alafandy_intro.cwav'), 1.0, false);
			}, 1);
		}
	}

	private function hasInput():Bool
	{
		return HID.keyPressed(HIDKey.A) || HID.keyPressed(HIDKey.B)
			|| HID.keyPressed(HIDKey.START) || HID.keyPressed(HIDKey.TOUCH);
	}

	public function startVideo(name:String, canSkip:Bool = true, loop:Bool = false):Void
	{
		if (introStarted || titleReady || videoCutscene != null) return;
		//videoCutscene = new VideoSprite(name, false, true, false, 400, 240, 15, 80, true);
		videoCutscene = new VideoSprite(name, false, true, false, 100, 60, 15, 80, true);
		if (!videoCutscene.loaded)
		{
			//videoCutscene = new VideoSprite(name, false, true, false, 400, 240, 15, 80, false);
			videoCutscene.destroy();
			videoCutscene = null;
			startIntro();
			return;
		}
		videoCutscene.finishCallback = onVideoEnd;
		videoCutscene.onSkip = onVideoEnd;
		add(videoCutscene);
	}

	private function onVideoEnd():Void
    {
        videoCutscene = null;
        CitroG.sound.stopMusic();
        startIntro();
    }

	private function fadeIn(obj:CitroObject, dur:Float, ?done:Void->Void):Void
	{
		if (obj == null || obj.isDestroyed) return;
		obj.alpha = 0;
		fades.push({obj: obj, from: 0, to: 1, t: 0, dur: dur, done: done});
	}

	private function fadeOut(obj:CitroObject, dur:Float, ?done:Void->Void):Void
	{
		if (obj == null || obj.isDestroyed) return;
		fades.push({obj: obj, from: obj.alpha, to: 0, t: 0, dur: dur, done: done});
	}

	public function startIntro():Void
	{
		if (introStarted || titleReady) return;
		introStarted = true;

		person = new CitroText(0, 86, "Ali Alafandy");
		person.alignment = Align.CENTER;
		person.scale.set(0.8, 0.8);
		person.color = 0xFF4080FF;
		if (fontLoaded) person.loadFont(fontPath);
		person.bottom = false;
		add(person);
		fadeIn(person, 0.75);

		present = new CitroText(0, 122, "PRESENTS");
		present.alignment = Align.CENTER;
		present.scale.set(0.5, 0.5);
		present.color = 0xFFFFFFFF;
		if (fontLoaded) present.loadFont(fontPath);
		present.bottom = false;
		add(present);
		fadeIn(present, 0.75);

		CitroTimer.start(1.55, function()
		{
			fadeOut(person, 0.45);
			fadeOut(present, 0.45, function() if (!titleReady) startTitleScreen());
		}, 1);
	}

	private function startTitleScreen():Void
	{
		if (titleReady) return;
		initialized = true;
		introStarted = true;
		titleReady = true;

		CitroG.sound.stopMusic();

		if (person != null) { person.destroy(); person = null; }
		if (present != null) { present.destroy(); present = null; }

		title = new CitroText(0, 80, "Ali Alafandy Game");
		title.alignment = Align.CENTER;
		title.scale.set(0.85, 0.85);
		title.color = 0xFFFFFFFF;
		if (fontLoaded) title.loadFont(fontPath);
		title.bottom = false;
		add(title);
		fadeIn(title, 0.85);

		press = new CitroText(0, 140, "PRESS A OR TOUCH TO START");
		press.alignment = Align.CENTER;
		press.scale.set(0.45, 0.45);
		press.color = 0xFFFFFFFF;
		if (fontLoaded) press.loadFont(fontPath);
		press.bottom = false;
		add(press);
		CitroTimer.start(0.25, function() if (press != null) fadeIn(press, 0.65), 1);

		CitroG.sound.play(Paths.music("themes/start_nice"), 1.0, false);
		Paths.clearUnusedMemory();
	}

	override public function update(delta:Int):Void
	{
		super.update(delta);
		var dt:Float = delta / 1000.0;

		if (HID.keyPressed(HIDKey.L) && HID.keyPressed(HIDKey.R))
		{
			CitroG.sound.play(Paths.sound("confirm_sound"));
			GameState.switchState(new ShaderState());
		}

		var i:Int = fades.length - 1;
		while (i >= 0)
		{
			var f = fades[i];
			f.t += dt;
			var k:Float = Math.min(1, f.t / f.dur);
			if (f.obj != null && !f.obj.isDestroyed)
				f.obj.alpha = f.from + (f.to - f.from) * (1 - (1 - k) * (1 - k));
			if (k >= 1)
			{
				fades.splice(i, 1);
				if (f.done != null) f.done();
			}
			i--;
		}

		if (titleReady && !transitioning && hasInput())
		{
			transitioning = true;
			CitroG.sound.play(Paths.sound("confirm_sound"));
			CitroTimer.start(0.35, function() GameState.switchState(new MenuState()), 1);
		}
	}

	override public function destroy():Void
	{
		fades = [];
		if (videoCutscene != null) { videoCutscene.destroy(); videoCutscene = null; }
		super.destroy();
	}
}