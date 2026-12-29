package data.objects;

import citro.CitroG;
import citro.object.CitroSprite;
import citro.math.CitroMath;

class MenuItem extends CitroSprite
{
	public var targetY:Float = 0;

	public function new(x:Float, y:Float, weekName:String = '')
	{
		super(x, y);
		if (!loadGraphic(Paths.imagePath('storymenu/' + weekName)))
			makeGraphic(120, 30, 0xFF30445B);
	}

	public var isFlashing(default, set):Bool = false;
	private var _flashingElapsed:Float = 0;
	final _flashColor:Int = 0xFF33FFFF;
	final flashes_ps:Int = 6;

	public function set_isFlashing(value:Bool = true):Bool
	{
		isFlashing = value;
		_flashingElapsed = 0;
		color = isFlashing ? _flashColor : 0xFFFFFFFF;
		return isFlashing;
	}

	override public function update():Bool
	{
		var elapsed:Float = CitroG.deltaTime / 1000.0;
		// Scaled for the 240px screen (original FNF math was for 720p).
		y = CitroMath.lerp((targetY * 60) + 120, y, Math.exp(-elapsed * 10.2));

		if (isFlashing)
		{
			_flashingElapsed += elapsed;
			var fps:Int = CitroG.targetFps > 0 ? CitroG.targetFps : 60;
			color = (Math.floor(_flashingElapsed * fps * flashes_ps) % 2 == 0) ? _flashColor : 0xFFFFFFFF;
		}
		return super.update();
	}
}






















