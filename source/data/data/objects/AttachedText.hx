package data.objects;

import citro.object.CitroText;
import citro.object.CitroObject;

class AttachedText extends CitroText
{
	public var offsetX:Float = 0;
	public var offsetY:Float = 0;
	public var sprTracker:CitroObject;
	public var copyVisible:Bool = true;
	public var copyAlpha:Bool = false;

	public function new(text:String = "", ?offsetX:Float = 0, ?offsetY:Float = 0, ?scale:Float = 1)
	{
		super(0, 0, text);
		this.scale.set(scale, scale);
		this.offsetX = offsetX;
		this.offsetY = offsetY;
	}

	override public function update():Bool
	{
		if (sprTracker != null && !sprTracker.isDestroyed)
		{
			x = sprTracker.x + offsetX;
			y = sprTracker.y + offsetY;
			if (copyVisible) visible = sprTracker.visible;
			if (copyAlpha) alpha = sprTracker.alpha;
		}
		return super.update();
	}
}






















