package data.objects;

import citro.CitroG;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.backend.CitroColor;
import citro.math.CitroMath;

class Bar extends CitroGroup
{
	public var leftBar:CitroSprite;
	public var rightBar:CitroSprite;
	public var bg:CitroSprite;
	public var valueFunction:Void->Float = null;
	public var percent(default, set):Float = 0;
	public var bounds:Dynamic = {min: 0.0, max: 1.0};
	public var leftToRight(default, set):Bool = true;
	public var barCenter(default, null):Float = 0;
	public var barWidth(default, set):Int = 1;
	public var barHeight(default, set):Int = 1;
	public var barOffsetX:Float = 3;
	public var barOffsetY:Float = 3;
	public var enabled:Bool = true;

	public function new(x:Float, y:Float, image:String = 'healthBar', valueFunction:Void->Float = null, boundX:Float = 0, boundY:Float = 1)
	{
		super();
		this.x = x;
		this.y = y;
		this.valueFunction = valueFunction;
		setBounds(boundX, boundY);

		bg = new CitroSprite();
		if (!bg.loadGraphic(Paths.imagePath(image))) bg.makeGraphic(140, 16, 0xFF000000);
		barWidth = Std.int(bg.width - 6);
		barHeight = Std.int(bg.height - 6);

		leftBar = new CitroSprite();
		leftBar.makeGraphic(barWidth, barHeight, 0xFFFFFFFF);
		rightBar = new CitroSprite();
		rightBar.makeGraphic(barWidth, barHeight, 0xFF000000);

		add(leftBar);
		add(rightBar);
		add(bg);
		updateBar();
	}

	override public function update():Bool
	{
		if (enabled && valueFunction != null)
		{
			var v:Float = CitroMath.clamp(valueFunction(), bounds.min, bounds.max);
			percent = (v - bounds.min) / (bounds.max - bounds.min) * 100;
		}
		else if (enabled) percent = 0;

		bg.x = x; bg.y = y;
		updateBar();
		return super.update();
	}

	public function setBounds(min:Float, max:Float):Void { bounds.min = min; bounds.max = max; }

	public function setColors(left:Null<CitroColor> = null, right:Null<CitroColor> = null):Void
	{
		if (left != null) leftBar.color = left;
		if (right != null) rightBar.color = right;
	}

	public function updateBar():Void
	{
		if (leftBar == null || rightBar == null) return;
		var frac:Float = CitroMath.clamp(percent / 100, 0, 1);
		var leftSize:Float = barWidth * (leftToRight ? frac : 1 - frac);

		leftBar.x = x + barOffsetX;
		leftBar.y = y + barOffsetY;
		leftBar.scale.x = leftSize / barWidth;

		rightBar.x = x + barOffsetX + leftSize;
		rightBar.y = y + barOffsetY;
		rightBar.scale.x = (barWidth - leftSize) / barWidth;

		barCenter = leftBar.x + leftSize;
	}

	private function set_percent(value:Float):Float { percent = value; updateBar(); return value; }
	private function set_leftToRight(value:Bool):Bool { leftToRight = value; updateBar(); return value; }
	private function set_barWidth(value:Int):Int { barWidth = value; updateBar(); return value; }
	private function set_barHeight(value:Int):Int { barHeight = value; updateBar(); return value; }
}























