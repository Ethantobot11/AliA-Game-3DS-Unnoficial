package flixel.ui;

import citro.CitroG;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroObject;
import citro.object.Align;
import haxe3ds.services.HID;
import haxe3ds.types.HIDKey;
import haxe3ds.applet.SWKBDHandler;
import haxe3ds.applet.SWKBDType;
import haxe3ds.applet.SWKBDValidInputHandler;
import mobile.TouchUtil;

class AUIInput extends CitroGroup
{
    public var background:CitroSprite;
    public var caption:CitroText;
    public var value(default, set):String = "";
    public var placeholder:String;
    public var focused:Bool = false;
    public var onChange:String->Void;
    public var onSubmit:String->Void;
    
    private var hitArea:CitroObject;
    private var keyboard:SWKBDHandler;

    public function new(x:Float, y:Float, width:Float, height:Float, placeholder:String = "", initialValue:String = "")
    {
        super();
        this.x = x;
        this.y = y;
        this.placeholder = placeholder;
        value = initialValue;
        
        background = new CitroSprite(0, 0);
        background.makeGraphic(width, height, 0xFF172332);
        background.bottom = true;
        add(background);
        
        caption = new CitroText(8, 5, "");
        caption.alignment = Align.LEFT;
        caption.bottom = true;
        add(caption);
        
        hitArea = new CitroObject();
        hitArea.x = x;
        hitArea.y = y;
        hitArea.width = width;
        hitArea.height = height;
        hitArea.bottom = true;
        hitArea.visible = false;
        keyboard = new SWKBDHandler(SWKBDType.NORMAL, 2, 128);
        keyboard.buttonData[0] = {input: "Cancel", buttonWillSubmit: false};
        keyboard.buttonData[1] = {input: "OK", buttonWillSubmit: true};
        keyboard.hintText = placeholder != "" ? placeholder : "Enter text...";
        keyboard.initialText = initialValue;
        keyboard.validInput = SWKBDValidInputHandler.ANYTHING;
        
        refresh();
    }

    override public function update():Bool
    {
        if (!super.update()) return false;
        
        var touched = CitroG.isTouching(hitArea) || TouchUtil.justPressedOn(hitArea);
        if (touched && !focused)
        {
            setFocused(true);
            keyboard.initialText = value;
            var result:String = keyboard.display();
            if (result != value) {
                value = result;
            }
            
            if (onSubmit != null) {
                onSubmit(value);
            }
            
            setFocused(false);
        }
        
        return true;
    }

    public function setFocused(state:Bool):Void
    {
        focused = state;
        background.color = focused ? 0xFF29445F : 0xFF172332;
        refresh();
    }

    private function set_value(next:String):String
    {
        value = next == null ? "" : next;
        refresh();
        if (onChange != null) onChange(value);
        return value;
    }

    private function refresh():Void
    {
        if (caption != null) {
            caption.text = value.length == 0 && !focused ? placeholder : value + (focused ? "|" : "");
            caption.color = (value.length == 0 && !focused) ? 0xFF8795A5 : 0xFFFFFFFF;
        }
    }
}