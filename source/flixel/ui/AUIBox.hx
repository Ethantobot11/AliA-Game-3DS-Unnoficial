package flixel.ui;

import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroObject;
import citro.object.Align;

class AUIBox extends CitroGroup
{
    public var panel:CitroSprite;
    public var heading:CitroText;

    public function new(x:Float, y:Float, width:Float, height:Float, title:String = "")
    {
        super();
        this.x = x;
        this.y = y;
        
        panel = new CitroSprite(0, 0);
        panel.makeGraphic(width, height, 0xFF1B2736);
        add(panel);
        
        if (title != "")
        {
            var bar = new CitroSprite(0, 0);
            bar.makeGraphic(width, 30, 0xFF263449);
            add(bar);
            
            heading = new CitroText(10, 8, title);
            heading.alignment = Align.LEFT;
            heading.color = 0xFF00FFFF;
            add(heading);
        }
    }

    public function addContent(item:CitroObject):Void 
    {
        add(item);
    }
}