package data.objects;

import citro.object.CitroAnimate;
import citro.object.CitroObject;

class CheckboxThingie extends CitroAnimate
{
	public var sprTracker:CitroObject;
	public var daValue(default, set):Bool = false;
	public var copyAlpha:Bool = true;
	public var offsetX:Float = 0;
	public var offsetY:Float = 0;

	private var drawOffX:Float = 0;
	private var drawOffY:Float = 0;

	public function new(x:Float = 0, y:Float = 0, ?checked:Bool = false)
	{
		super();
		this.x = x;
		this.y = y;
		reloadCEA(Paths.getPath('checkboxanim.cea'), checked ? 'checkbox anim' : 'checkbox anim reverse');
		looped = false;
		daValue = checked;
	}

	private function playState(name:String):Bool return play(name);

	private function set_daValue(check:Bool):Bool
	{
		if (check)
		{
			if (curAnim != 'checkbox finish' && curAnim != 'checkbox anim')
			{
				playState('checkbox anim');
				drawOffX = 34; drawOffY = 25;
			}
		}
		else if (curAnim != 'checkbox' && curAnim != 'checkbox anim reverse')
		{
			playState('checkbox anim reverse');
			drawOffX = 25; drawOffY = 28;
		}
		return daValue = check;
	}

	override public function update():Bool
	{
		if (sprTracker != null && !sprTracker.isDestroyed)
		{
			x = sprTracker.x - 130 + offsetX;
			y = sprTracker.y + 30 + offsetY;
			if (copyAlpha) alpha = sprTracker.alpha;
		}

		if (finished)
		{
			switch (curAnim)
			{
				case 'checkbox anim':
					playState('checkbox finish');
					drawOffX = 3; drawOffY = 12;
				case 'checkbox anim reverse':
					playState('checkbox');
					drawOffX = 0; drawOffY = 2;
			}
		}

		var rx:Float = x, ry:Float = y;
		x -= drawOffX; y -= drawOffY;
		var result:Bool = super.update();
		x = rx; y = ry;
		return result;
	}
}






















