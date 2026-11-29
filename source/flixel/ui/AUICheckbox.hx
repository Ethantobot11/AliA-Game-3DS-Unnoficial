package flixel.ui;

import citro.CitroG;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroObject;
import citro.object.Align;
import haxe3ds.services.HID;
import haxe3ds.types.HIDKey;
import mobile.TouchUtil;

class AUICheckbox extends CitroGroup
{
    public var box:CitroSprite;
    public var mark:CitroText;
    public var caption:CitroText;
    public var checked(default, set):Bool = false;
    public var onChange:Bool->Void;
    
    private var hitArea:CitroObject;

    public function new(x:Float, y:Float, label:String, initialValue:Bool = false, ?callback:Bool->Void)
    {
        super();
        this.x = x;
        this.y = y;
        checked = initialValue;
        onChange = callback;
        
        box = new CitroSprite(0, 0);
        box.makeGraphic(20, 20, 0xFF172332);
        box.bottom = true;
        add(box);
        
        mark = new CitroText(2, 1, "");
        mark.alignment = Align.CENTER;
        mark.color = 0xFF00FF00;
        mark.bottom = true;
        add(mark);
        
        caption = new CitroText(28, 3, label);
        caption.alignment = Align.LEFT;
        caption.color = 0xFFFFFFFF;
        caption.bottom = true;
        add(caption);

        hitArea = new CitroObject();
        hitArea.x = x;
        hitArea.y = y;
        hitArea.width = 248; // 28 + 220 approx
        hitArea.height = 20;
        hitArea.bottom = true;
        hitArea.visible = false;
        
        refresh();
    }

    override public function update():Bool
    {
        if (!super.update()) return false;
        
        if ((HID.keyJustPressed(HIDKey.TOUCH) && CitroG.isTouching(hitArea)) || TouchUtil.justPressedOn(hitArea))
        {
            checked = !checked;
        }
        return true;
    }

    private function set_checked(next:Bool):Bool
    {
        if (checked == next) return next;
        checked = next;
        refresh();
        if (onChange != null) onChange(checked);
        return checked;
    }

    private function refresh():Void
    {
        if (mark != null) mark.text = checked ? "✓" : "";
        if (box != null) box.color = checked ? 0xFF286B55 : 0xFF172332;
    }
}