package flixel.ui;

import citro.CitroG;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroObject;

class AUIButton extends CitroGroup
{
    public var background:CitroSprite;
    public var caption:CitroText;
    public var onClick:Void->Void;
    public var enabled:Bool = true;
    private var hitArea:CitroObject;

    public function new(x:Float, y:Float, width:Float, height:Float, text:String, ?callback:Void->Void)
    {
        super();
        this.x = x;
        this.y = y;
        onClick = callback;
        hitArea = new CitroObject();
        hitArea.x = x;
        hitArea.y = y;
        hitArea.width = width;
        hitArea.height = height;
        hitArea.visible = false;
        hitArea.bottom = true;
        
        background = new CitroSprite(x, y);
        background.makeGraphic(width, height, 0xFF30445B);
        add(background);
        
        caption = new CitroText(x + 4, y + (height - 12) * 0.5, width - 8, text);
        caption.alignment = CENTER;
        add(caption);
    }

    override public function update():Bool
    {
        if (!enabled || onClick == null) return super.update();
        if (hitArea.bottom && CitroG.isTouching(hitArea))
        {
            CitroG.sound.play("romfs:/assets/sounds/scroll_sound.cwav");
            onClick();
        }
        
        return super.update();
    }

    public function setLabel(value:String):Void 
    {
        caption.text = value;
    }

    override public function destroy():Void
    {
        if (hitArea != null) hitArea.destroy();
        hitArea = null;
        super.destroy();
    }

    public function setEnabled(value:Bool):Void
    {
        enabled = value;
        background.alpha = value ? 1.0 : 0.45;
        caption.alpha = background.alpha;
    }
}