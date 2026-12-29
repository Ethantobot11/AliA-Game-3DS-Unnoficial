package states;

import citro.object.CitroText;
import citro.CitroG;
import citro.backend.CitroKey;
import citro.backend.CitroTransitionableState;
import citro.backend.CitroAtlasFrames;
import citro.backend.CitroFrame;
import citro.object.CitroGroup;
import citro.backend.CitroGamepad;
import haxe.Json;

import citro.backend.CitroBackdrop;
import citro.backend.CitroGridOverlay;

import citro.backend.CitroAssets;
import citro.backend.CitroAssets as CitroAssets;
import citro.backend.CitroBitmap;
import citro.backend.CitroBitmapData;

import states.MenuState;

#if VIDEOS_ALLOWED
import citro.backend.CitroVideoSprite;
import hxvlc.impl.Instance;
#end

class lTitleState extends GameState
{
    public static var muteKeys:Array<CitroKey> = [CitroKey.ZERO];
	public static var volumeDownKeys:Array<CitroKey> = [CitroKey.NUMPADMINUS, CitroKey.MINUS];
	public static var volumeUpKeys:Array<CitroKey> = [CitroKey.NUMPADPLUS, CitroKey.PLUS];
    public var initialized:Bool = false;
	// public var startIntro:Bool = false;

	#if VIDEOS_ALLOWED
    var videoSprite:CitroVideoSprite;
	#end

    override public function create()
	{
		Paths.clearStoredMemory();
		ClientPrefs.loadPrefs();

        var title = new CitroText(0, 0, 0, "Ali Alafandy Game", 24);
        title.screenCenter(X);
        title.y = 140;
        add(title);

		var press = new CitroText(0, 0, 0, "", 12);
		press.screenCenter(X);
        press.y = 200;
        add(press);

		#if mobile
		press.text = "Touch On Screen";
		#else
        press.text = "Press Any Button";
		#end

        CitroG.sound.play(Paths.music('themes/start_nice'));

        new CitroTimer().start(1, function(tmr:CitroTimer)
        {
            startVideo('alafandy_intro');
            trace('starting video...');
        });
    }

    override public function update(elapsed:Float) {
        super.update(elapsed);
        
		#if VIDEOS_ALLOWED
        if (videoSprite != null)
        {
            if (CitroG.keys.justPressed.SPACE)
                videoSprite.togglePaused();
        }
		#end

        if (CitroG.keys.justPressed.ANY || CitroG.mouse.justPressed) {
			CitroG.sound.play(Paths.sound('confirm_sound'));
            GameState.switchState(new MenuState());
        }
    }

    public function startVideo(name:String)
    {
		#if VIDEOS_ALLOWED
        var filepath:String = Paths.video(name);
        var fileExists:Bool = false;
        #if sys
        fileExists = sys.FileSystem.exists(filepath);
        #end
        if (!fileExists) {
            fileExists = CitroAssets.exists(filepath);
        }

        if (!fileExists) {
            CitroG.log.warn('Couldnt find video file: ' + filepath);
            return;
        }

        videoSprite = new CitroVideoSprite(0, 0);
        videoSprite.bitmap.onEndReached.add(function():Void
        {
            if (videoSprite != null)
            {
                remove(videoSprite);
                videoSprite.destroy();
                videoSprite = null;
            }
            initialized = true;
        });
        videoSprite.bitmap.onFormatSetup.add(function():Void
        {
            if (videoSprite.bitmap != null && videoSprite.bitmap.bitmapData != null)
            {
                final scale:Float = Math.min(CitroG.width / videoSprite.bitmap.bitmapData.width, CitroG.height / videoSprite.bitmap.bitmapData.height);

                videoSprite.setGraphicSize(videoSprite.bitmap.bitmapData.width * scale, videoSprite.bitmap.bitmapData.height * scale);
                videoSprite.updateHitbox();
                videoSprite.screenCenter();
            }
        });
        add(videoSprite);
        videoSprite.load(filepath);
		#end
    }
}
























