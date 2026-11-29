package flixel.ui;

import citro.object.CitroGroup;
import citro.object.CitroSprite;

class AUITabMenu extends CitroGroup
{
    public var tabs:Array<String>;
    public var selectedIndex(default, set):Int = 0;
    public var contentPanel:CitroSprite;
    public var onChange:Int->String->Void;
    public var tabButtons:Array<AUIButton> = [];
    
    private var tabWidth:Float;

    public function new(x:Float, y:Float, width:Float, height:Float, tabs:Array<String>, ?callback:Int->String->Void)
    {
        super();
        this.x = x;
        this.y = y;
        this.tabs = tabs == null ? [] : tabs.copy();
        onChange = callback;
        tabWidth = this.tabs.length == 0 ? width : width / this.tabs.length;
        
        for (i in 0...this.tabs.length)
        {
            final index = i;
            var button = new AUIButton(i * tabWidth, 0, tabWidth, 30, this.tabs[i], function() selectedIndex = index);
            button.bottom = true;
            tabButtons.push(button);
            add(button);
        }
        
        contentPanel = new CitroSprite(0, 34);
        contentPanel.makeGraphic(width, height, 0xFF172332);
        contentPanel.bottom = true;
        add(contentPanel);
        
        selectedIndex = 0;
    }

    private function set_selectedIndex(next:Int):Int
    {
        if (tabs.length == 0) selectedIndex = 0;
        else selectedIndex = next < 0 ? 0 : (next >= tabs.length ? tabs.length - 1 : next);
        
        for (i in 0...tabButtons.length)
        {
            tabButtons[i].setEnabled(i != selectedIndex);
        }
        
        if (onChange != null && tabs.length > 0) onChange(selectedIndex, tabs[selectedIndex]);
        return selectedIndex;
    }
}