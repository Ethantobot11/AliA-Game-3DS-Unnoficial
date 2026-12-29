package data.objects;

import citro.CitroG;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.object.CitroAnimate;
import citro.object.CitroCamera;

class BGSprite extends CitroGroup
{
	private var idleAnim:String = null;
	public var scrollX:Float = 1;
	public var scrollY:Float = 1;
	public var baseX:Float = 0;
	public var baseY:Float = 0;
	public var camera:CitroCamera = null;

	private var anim:CitroAnimate = null;
	private var stat:CitroSprite = null;

	public function new(image:String, x:Float = 0, y:Float = 0, ?scrollX:Float = 1, ?scrollY:Float = 1, ?animArray:Array<String> = null, ?loop:Bool = false)
	{
		super();
		baseX = x;
		baseY = y;
		this.scrollX = scrollX;
		this.scrollY = scrollY;

		if (animArray != null && animArray.length > 0)
		{
			anim = new CitroAnimate(Paths.getPath('$image.cea'), animArray[0]);
			anim.looped = loop;
			idleAnim = animArray[0];
			add(anim);
		}
		else if (image != null)
		{
			stat = new CitroSprite();
			if (!stat.loadGraphic(Paths.imagePath(image))) stat.makeGraphic(32, 32, 0xFFFF00FF);
			add(stat);
		}
	}

	public function attachCamera(cam:CitroCamera):Void camera = cam;

	override public function update():Bool
	{
		if (camera != null)
		{
			x = baseX + camera.viewX * (1 - scrollX);
			y = baseY + camera.viewY * (1 - scrollY);
		}
		else { x = baseX; y = baseY; }

		if (anim != null) { anim.x = x; anim.y = y; }
		if (stat != null) { stat.x = x; stat.y = y; }
		return super.update();
	}

	public function dance(?forceplay:Bool = false):Void
	{
		if (anim != null && idleAnim != null) anim.play(idleAnim);
	}
}























