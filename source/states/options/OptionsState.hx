package states.options;

import citro.CitroG;
import citro.state.CitroSubState;
import citro.object.CitroText;
import citro.object.CitroSprite;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import data.backend.GameState;
import data.backend.Paths;
import states.MenuState;
import substates.options.DataSubState;
import substates.options.ControlsSubState;
import substates.options.GraphicsSubState;
import substates.options.AudioSubState;
import substates.options.GameplaySubState;

@:headerInclude("3ds.h")
class OptionsState extends GameState
{
    private var selected:Int = 0;
    private final options:Array<String> = ['Data', 'Controls', 'Graphics', 'Audio', 'Gameplay'];
    private var text:CitroText;
    private var bg:CitroSprite;
    private var bgBottom:CitroSprite;
    private var fontPath:String = "romfs:/assets/fonts/alafandy.bcfnt";

    override public function create()
    {
        super.create();
        bg = new CitroSprite(0, 0);
        if (!bg.loadGraphic(Paths.imagePath('menus/Options/background'))) {
            bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF101722);
        }
        bg.bottom = false;
        add(bg);

        bgBottom = new CitroSprite(0, 0);
        if (!bgBottom.loadGraphic(Paths.imagePath('menus/Options/background'))) {
            bgBottom.makeGraphic(CitroG.BOTTOM_WIDTH, CitroG.HEIGHT, 0xFF101722);
        }
        bgBottom.bottom = true;
        add(bgBottom);

        text = new CitroText(0, 30, "");
        text.alignment = Align.CENTER;
        text.scale.set(0.45, 0.45);
        text.color = 0xFFFFFFFF;
        text.bottom = false;
        text.loadFont(fontPath);
        add(text);
        
        refresh();
    }

    override public function update(delta:Int)
    {
        super.update(delta);
        if (HID.keyPressed(HIDKey.UP))
        {
            selected--; if (selected < 0) selected = options.length - 1;
            CitroG.sound.play(Paths.sound('scroll_sound')); refresh();
        }
        if (HID.keyPressed(HIDKey.DOWN))
        {
            selected++; if (selected >= options.length) selected = 0;
            CitroG.sound.play(Paths.sound('scroll_sound')); refresh();
        }
        if (HID.keyPressed(HIDKey.A))
        {
            CitroG.sound.play(Paths.sound('confirm_sound'));
            openSelectedSubstate(options[selected]);
        }
        if (HID.keyPressed(HIDKey.B))
        {
            CitroG.sound.play(Paths.sound('cancel_sound'));
            GameState.switchState(new MenuState());
        }
    }

    private function openSelectedSubstate(label:String)
    {
        var sub:CitroSubState = switch (label)
        {
            case 'Data': new DataSubState();
            case 'Controls': new ControlsSubState();
            case 'Graphics': new GraphicsSubState();
            case 'Audio': new AudioSubState();
            case 'Gameplay': new GameplaySubState();
            default: null;
        };
        if (sub != null) openSubstate(sub);
    }

    private function refresh():Void
    {
        var output = "OPTIONS\n\n";
        for (i in 0...options.length)
            output += (i == selected ? "> " + options[i] + " <" : "  " + options[i]) + "\n";
        text.text = output;
    }
}