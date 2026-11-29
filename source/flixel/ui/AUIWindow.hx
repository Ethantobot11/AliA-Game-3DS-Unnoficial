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

class AUIWindow extends CitroGroup
{
    public var background:CitroSprite;
    public var titleBar:CitroSprite;
    public var titleText:CitroText;
    public var title:String;
    public var windowWidth:Float;
    public var windowHeight:Float;
    public var draggable:Bool = true;
    
    private var dragging:Bool = false;
    private var dragOffsetX:Float = 0;
    private var dragOffsetY:Float = 0;
    private var hitArea:CitroObject;

    public function new(x:Float, y:Float, width:Float, height:Float, title:String = "Window")
    {
        super();
        this.x = x;
        this.y = y;
        this.title = title;
        windowWidth = width;
        windowHeight = height;
        
        background = new CitroSprite(0, 0);
        background.makeGraphic(width, height, 0xFF172332);
        background.bottom = true;
        add(background);
        
        titleBar = new CitroSprite(0, 0);
        titleBar.makeGraphic(width, 30, 0xFF26394D);
        titleBar.bottom = true;
        add(titleBar);
        
        titleText = new CitroText(10, 8, title);
        titleText.alignment = Align.LEFT;
        titleText.color = 0xFFFFFFFF;
        titleText.bottom = true;
        add(titleText);
        
        hitArea = new CitroObject();
        hitArea.x = x;
        hitArea.y = y;
        hitArea.width = width;
        hitArea.height = 30;
        hitArea.bottom = true;
        hitArea.visible = false;
    }

    public function addContent(item:CitroObject):Void 
    {
        add(item);
    }

    override public function update():Bool
    {
        if (!super.update()) return false;
        if (!draggable) return true;
        
        var touched = CitroG.isTouching(hitArea) || TouchUtil.justPressedOn(hitArea);
        var released = HID.keyJustReleased(HIDKey.TOUCH) || (untyped __cpp__('hidKeysUp() & KEY_TOUCH') != 0);
        
        if (touched && !dragging)
        {
            dragging = true;
            dragOffsetX = HID.touch.px - this.x;
            dragOffsetY = HID.touch.py - this.y;
        }
        
        if (released) dragging = false;
        
        if (dragging)
        {
            this.x = HID.touch.px - dragOffsetX;
            this.y = HID.touch.py - dragOffsetY;
            
            hitArea.x = this.x;
            hitArea.y = this.y;
        }
        
        return true;
    }
}