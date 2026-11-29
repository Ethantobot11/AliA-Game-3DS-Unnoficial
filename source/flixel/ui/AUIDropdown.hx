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

class AUIDropdown extends CitroGroup
{
    public var background:CitroSprite;
    public var caption:CitroText;
    public var options:Array<String>;
    public var selectedIndex(default, set):Int = 0;
    public var isOpen:Bool = false;
    public var onChange:Int->String->Void;
    
    private var optionRows:Array<CitroSprite> = [];
    private var optionLabels:Array<CitroText> = [];
    private var controlWidth:Float;
    private var rowHeight:Float = 27;
    private var hitArea:CitroObject;

    public var selectedValue(get, never):String;
    private function get_selectedValue():String
        return options != null && selectedIndex >= 0 && selectedIndex < options.length ? options[selectedIndex] : "";

    public function new(x:Float, y:Float, width:Float, options:Array<String>, initialIndex:Int = 0, ?callback:Int->String->Void)
    {
        super();
        this.x = x;
        this.y = y;
        controlWidth = width;
        this.options = options == null ? [] : options.copy();
        onChange = callback;
        
        background = new CitroSprite(0, 0);
        background.makeGraphic(width, 30, 0xFF172332);
        background.bottom = true;
        add(background);
        
        caption = new CitroText(8, 8, "");
        caption.alignment = Align.LEFT;
        caption.color = 0xFFFFFFFF;
        caption.bottom = true;
        add(caption);
        
        hitArea = new CitroObject();
        hitArea.x = x;
        hitArea.y = y;
        hitArea.width = width;
        hitArea.height = 30;
        hitArea.bottom = true;
        hitArea.visible = false;

        selectedIndex = initialIndex;
        refresh();
    }

    override public function update():Bool
    {
        if (!super.update()) return false;
        
        if (!HID.keyJustPressed(HIDKey.TOUCH) && !TouchUtil.justPressed) return true;
        
        if (CitroG.isTouching(hitArea) || TouchUtil.justPressedOn(hitArea))
        {
            setOpen(!isOpen);
            return true;
        }
        
        if (isOpen)
        {
            for (i in 0...optionRows.length)
            {
                if (optionRows[i].visible && (CitroG.isTouching(optionRows[i]) || TouchUtil.justPressedOn(optionRows[i])))
                {
                    selectedIndex = i;
                    setOpen(false);
                    break;
                }
            }
        }
        return true;
    }

    public function setOpen(state:Bool):Void
    {
        isOpen = state;
        
        if (optionRows.length == 0 && options.length > 0)
        {
            for (i in 0...options.length)
            {
                var row = new CitroSprite(0, 32 + i * rowHeight);
                row.makeGraphic(controlWidth, rowHeight, 0xFF26394D);
                row.bottom = true;
                row.visible = false;
                
                var label = new CitroText(8, 39 + i * rowHeight, options[i]);
                label.alignment = Align.LEFT;
                label.color = 0xFFFFFFFF;
                label.bottom = true;
                label.visible = false;
                
                optionRows.push(row);
                optionLabels.push(label);
                add(row);
                add(label);
            }
        }
        
        for (i in 0...optionRows.length)
        {
            optionRows[i].visible = isOpen;
            optionLabels[i].visible = isOpen;
        }
    }

    private function set_selectedIndex(next:Int):Int
    {
        if (options.length == 0) selectedIndex = 0;
        else selectedIndex = next < 0 ? 0 : (next >= options.length ? options.length - 1 : next);
        refresh();
        if (onChange != null) onChange(selectedIndex, selectedValue);
        return selectedIndex;
    }

    private function refresh():Void
    {
        if (caption != null) caption.text = selectedValue + (isOpen ? "  ▲" : "  ▼");
    }
}