package flixel.ui;

import citro.object.CitroText;
import citro.object.Align;

class AUILabel extends CitroText
{
    public function new(x:Float, y:Float, text:String, color:Int = 0xFFFFFFFF)
    {
        super(x, y, text);
        this.alignment = Align.LEFT;
        this.color = color;
    }
}