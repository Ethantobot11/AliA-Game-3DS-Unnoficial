package flixel.ui;

import citro.CitroG;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroObject;
import haxe3ds.services.HID;
import haxe3ds.types.HIDKey;
import mobile.TouchUtil;

class AUISlider extends CitroGroup
{
    public var track:CitroSprite;
    public var fill:CitroSprite;
    public var knob:CitroSprite;
    public var caption:CitroText;
    public var min:Float;
    public var max:Float;
    public var step:Float;
    public var value(default, set):Float = 0;
    public var onChange:Float->Void;
    
    private var sliderWidth:Float;
    private var dragging:Bool = false;
    private var hitArea:CitroObject;

    public function new(x:Float, y:Float, width:Float, min:Float, max:Float, initialValue:Float = 0, step:Float = 1, ?callback:Float->Void)
    {
        super();
        this.x = x;
        this.y = y;
        sliderWidth = width;
        this.min = min;
        this.max = max <= min ? min + 1 : max;
        this.step = step <= 0 ? 1 : step;
        onChange = callback;
        
        caption = new CitroText(0, 0, "");
        caption.alignment = Align.LEFT;
        caption.color = 0xFFFFFFFF;
        caption.bottom = true;
        add(caption);
        
        track = new CitroSprite(0, 24);
        track.makeGraphic(width, 6, 0xFF34475A);
        track.bottom = true;
        add(track);
        
        fill = new CitroSprite(0, 24);
        fill.makeGraphic(width, 6, 0xFF35A6D8);
        fill.bottom = true;
        add(fill);
        
        knob = new CitroSprite(0, 18);
        knob.makeGraphic(14, 18, 0xFFEAF4FA);
        knob.bottom = true;
        add(knob);
        
        hitArea = new CitroObject();
        hitArea.x = x;
        hitArea.y = y;
        hitArea.width = width;
        hitArea.height = 42;
        hitArea.bottom = true;
        hitArea.visible = false;
        
        value = initialValue;
        refresh();
    }

    override public function update():Bool
    {
        if (!super.update()) return false;
        
        var touched = CitroG.isTouching(hitArea) || TouchUtil.justPressedOn(hitArea);
        var released = HID.keyJustReleased(HIDKey.TOUCH) || (untyped __cpp__('hidKeysUp() & KEY_TOUCH') != 0); 
        
        if (touched && !dragging) dragging = true;
        if (released) dragging = false;
        
        if (dragging)
        {
            var touchX = HID.touch.px - this.x;
            var ratio = touchX / sliderWidth;
            value = min + (max - min) * Math.max(0, Math.min(1, ratio));
        }
        
        return true;
    }

    private function set_value(next:Float):Float
    {
        var clamped = Math.max(min, Math.min(max, next));
        var stepped = min + Math.round((clamped - min) / step) * step;
        value = Math.max(min, Math.min(max, stepped));
        refresh();
        if (onChange != null) onChange(value);
        return value;
    }

    private function refresh():Void
    {
        if (caption != null) caption.text = Std.string(Math.round(value * 100) / 100);
        if (fill != null && knob != null)
        {
            var ratio = (value - min) / (max - min);
            fill.scale.x = ratio; // CRITICAL: width is read-only, use scale!
            knob.x = ratio * sliderWidth - 7; // 14 * 0.5
        }
    }
}