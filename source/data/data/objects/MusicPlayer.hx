package data.objects;

import citro.CitroG;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroText; 
import data.controls.Controls;

/**
 * Freeplay-style music player for CitroSoundSystem.
 * cwav exposes no seek/pitch/length, so: A pause/resume, Y restart,
 * LEFT/RIGHT change track, B exit. Elapsed time is tracked locally.
 */
class MusicPlayer extends CitroGroup
{
	public var songs:Array<String>;
	public var curSelected:Int = 0;
	public var playingMusic:Bool = false;
	public var curTime:Float = 0;
	public var onExit:Void->Void = null;

	var controls(get, never):Controls;
	inline function get_controls() return Controls.instance;

	var songBG:CitroSprite;
	var songTxt:CitroText;
	var timeTxt:CitroText;
	var paused:Bool = false;

	public function new(songs:Array<String>, ?onExit:Void->Void)
	{
		super();
		this.songs = songs != null ? songs : [];
		this.onExit = onExit;

		songBG = new CitroSprite(0, 0);
		songBG.makeGraphic(CitroG.WIDTH, 46, 0xCC000000);
		songBG.bottom = false;
		add(songBG);

		songTxt = new CitroText(0, 5, "");
		songTxt.alignment = Align.CENTER;
		songTxt.scale.set(0.5, 0.5);
		songTxt.color = 0xFFFFFFFF;
		songTxt.bottom = false;
		add(songTxt);

		timeTxt = new CitroText(0, 26, "");
		timeTxt.alignment = Align.CENTER;
		timeTxt.scale.set(0.4, 0.4);
		timeTxt.color = 0xFF9EADC2;
		timeTxt.bottom = false;
		add(timeTxt);

		switchPlayMusic();
	}

	public function switchPlayMusic():Void
	{
		visible = playingMusic;
		for (m in members) m.visible = playingMusic;
		if (playingMusic) startSong();
		else CitroG.sound.stopMusic();
	}

	function startSong():Void
	{
		if (songs.length == 0) return;
		curTime = 0;
		paused = false;
		CitroG.sound.playMusic(Paths.music(songs[curSelected]), 1.0, true);
	}

	public function pauseOrResume(resume:Bool = false):Void
	{
		var music = CitroG.sound.currentMusic;
		if (music == null) return;
		if (resume) { music.resume(); paused = false; }
		else { music.pause(); paused = true; }
	}

	override public function update():Bool
	{
		if (!playingMusic) return super.update();

		if (!paused) curTime += CitroG.deltaTime / 1000.0;
		songTxt.text = 'PLAYING: ' + (songs.length > 0 ? songs[curSelected] : '---') + (paused ? ' (PAUSED)' : '');
		timeTxt.text = formatTime(curTime) + '   A Pause  Y Restart  LR Track  B Exit';

		if (controls.ACCEPT) pauseOrResume(paused);
		if (controls.UI_LEFT_P) { curSelected = (curSelected - 1 + songs.length) % songs.length; startSong(); }
		if (controls.UI_RIGHT_P) { curSelected = (curSelected + 1) % songs.length; startSong(); }
		if (haxe3ds.services.HID.keyPressed(haxe3ds.services.HID.HIDKey.Y)) startSong();
		if (controls.BACK)
		{
			playingMusic = false;
			switchPlayMusic();
			if (onExit != null) onExit();
		}

		return super.update();
	}

	static function formatTime(seconds:Float):String
	{
		var s:Int = Std.int(seconds);
		var m:Int = Std.int(s / 60);
		s = s % 60;
		return m + ':' + (s < 10 ? '0$s' : '' + s);
	}
}






















