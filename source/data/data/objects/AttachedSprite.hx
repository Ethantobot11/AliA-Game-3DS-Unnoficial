package data.objects;

import citro.CitroG;
import citro.object.CitroGroup;
import citro.object.CitroObject;
import citro.object.CitroSprite;
import citro.object.CitroAnimate;
import data.backend.Paths;

class AttachedSprite extends CitroGroup
{
	public var sprTracker:CitroObject;
	public var xAdd:Float = 0;
	public var yAdd:Float = 0;
	public var angleAdd:Float = 0;
	public var alphaMult:Float = 1;

	public var copyAngle:Bool = true;
	public var copyAlpha:Bool = true;
	public var copyVisible:Bool = false;
	public var sprite:CitroSprite = null;
	public var anim:CitroAnimate = null;

	private var inner:CitroObject = null;

	public function new(?file:String = null, ?anim:String = null, ?library:String = null, ?loop:Bool = false)
	{
		super();

		if (anim != null && file != null)
		{
			this.anim = Paths.getSparrowAtlas(file, anim, library);
			this.anim.framerate = 24;
			this.anim.looped = loop;
			inner = this.anim;
		}
		else if (file != null)
		{
			sprite = new CitroSprite();
			if (!sprite.loadGraphic(Paths.imagePath(file, library)))
			{
				trace('[AttachedSprite] Missing image: $file');
				sprite.makeGraphic(32, 32, 0xFFFF00FF);
			}
			inner = sprite;
		}

		if (inner != null)
		{
			add(inner);
			width = inner.width;
			height = inner.height;
		}
	}

	override public function update():Bool
	{
		if (isDestroyed) return false;
		if (sprTracker != null && !sprTracker.isDestroyed)
		{
			x = sprTracker.x + xAdd;
			y = sprTracker.y + yAdd;

			if (copyAngle) angle = sprTracker.angle + angleAdd;
			if (copyAlpha) alpha = sprTracker.alpha * alphaMult;
			if (copyVisible) visible = sprTracker.visible;
		}

		if (inner != null && !inner.isDestroyed)
		{
			inner.x = x;
			inner.y = y;
			inner.angle = angle;
			inner.alpha = alpha;
			inner.visible = visible;
			inner.exists = exists;
			inner.bottom = bottom;
			inner.scale.set(scale.x, scale.y);

			width = inner.width;
			height = inner.height;
		}

		return super.update();
	}

	public inline function setPosition(X:Float = 0, Y:Float = 0):Void
	{
		x = X;
		y = Y;
	}

	public var flipX(get, set):Bool;
	function get_flipX():Bool
	{
		if (sprite != null) return sprite.flipX;
		if (anim != null && anim.atlasSprite != null) return anim.atlasSprite.flipX;
		return false;
	}
	function set_flipX(value:Bool):Bool
	{
		if (sprite != null) sprite.flipX = value;
		if (anim != null && anim.atlasSprite != null) anim.atlasSprite.flipX = value;
		return value;
	}

	public var curAnim(get, never):String;
	inline function get_curAnim():String return anim != null ? anim.curAnim : "";

	public var finished(get, never):Bool;
	inline function get_finished():Bool return anim != null && anim.finished;

	public function playAnim(name:String, forced:Bool = false):Bool
	{
		if (anim == null) return false;
		if (!forced && anim.curAnim == name) return true;
		return anim.play(name);
	}

	override public function destroy():Void
	{
		if (inner != null)
		{
			inner.destroy();
			inner = null;
		}
		sprite = null;
		anim = null;
		sprTracker = null;
		super.destroy();
	}
}























