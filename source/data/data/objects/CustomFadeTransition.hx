package data.objects;

import citro.CitroG;
import citro.state.CitroSubState;
import citro.object.CitroSprite;

class CustomFadeTransition extends CitroSubState
{
	public static var finishCallback:Void->Void;

	var isTransIn:Bool = false;
	var duration:Float;
	var blackTop:CitroSprite;
	var blackBottom:CitroSprite;
	var progress:Float = 0;

	public function new(duration:Float, isTransIn:Bool)
	{
		this.duration = duration;
		this.isTransIn = isTransIn;
		super(0x00000000);
	}

	override public function create():Void
	{
		super.create();

		blackTop = new CitroSprite(0, 0);
		blackTop.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF000000);
		blackTop.bottom = false;
		add(blackTop);

		blackBottom = new CitroSprite(0, 0);
		blackBottom.makeGraphic(CitroG.BOTTOM_WIDTH, CitroG.HEIGHT, 0xFF000000);
		blackBottom.bottom = true;
		add(blackBottom);

		progress = 0;
		apply();
	}

	private function apply():Void
	{
		var h:Float = CitroG.HEIGHT;
		blackTop.y = isTransIn ? h * progress : -h + h * progress;
		blackBottom.y = blackTop.y;
	}

	override public function update(delta:Int):Void
	{
		super.update(delta);
		progress += (delta / 1000.0) / Math.max(duration, 0.001);
		apply();

		if (progress >= 1)
		{
			var cb = finishCallback;
			finishCallback = null;
			close();
			if (cb != null) cb();
		}
	}
}






















