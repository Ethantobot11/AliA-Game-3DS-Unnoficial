package substates;

import citro.CitroG;
import citro.object.CitroText;
import citro.backend.CitroColor;

#if mobile
import mobile.TouchUtil;
#end

import states.PlayState;
import states.MenuState;
import states.options.OptionsState;

class PauseSubState extends GameSubState
{
    private var selected:Int = 0;

    private final options:Array<String> = [
        'RESUME',
        'RESTART',
        'QUIT'
    ];

    private var menuText:CitroText;

	#if mobile
	public var manager:MobileInputManager;
	#end

    public function new()
    {
        super();

		#if mobile
		manager = new MobileInputManager();
		#end

        CitroG.camera.stopFX();

        var background:CitroText = new CitroText(0, 0, CitroG.width, '', 1);
        background.scrollFactor.set();
        background.color = CitroColor.BLACK;
        background.alpha = 0.65;
        background.makeGraphic(CitroG.width, CitroG.height, CitroColor.BLACK);
        add(background);

        menuText = new CitroText(0, 120, CitroG.width, '', 28);
        menuText.setFormat(null, 28, CitroColor.WHITE, CENTER);
        menuText.scrollFactor.set();
        add(menuText);

		/*#if mobile
        addCustomDPad('EXIST', 'JUMP');
		addCustomDPadCam();
        #end*/

        refresh();
    }

    override public function update(elapsed:Float):Void
    {
        if (controls.UI_UP_P)
        {
            selected--;

            if (selected < 0)
                selected = options.length - 1;

			CitroG.sound.play(Paths.sound('scroll_sound'));

            refresh();
        }

        if (controls.UI_DOWN_P)
        {
            selected++;

            if (selected >= options.length)
                selected = 0;
			
			CitroG.sound.play(Paths.sound('scroll_sound'));

            refresh();
        }

        #if mobile
        if (TouchUtil.justPressed)
        {
            for (touch in CitroG.touches.list)
            {
                if (!touch.justPressed) continue;

                // The menu has a two-line heading; each option occupies one 32px row.
                var row = Std.int((touch.y - menuText.y) / 32) - 2;
                if (row >= 0 && row < options.length)
                {
                    selected = row;
                    refresh();
                    CitroG.sound.play(Paths.sound('confirm_sound'));
                    select();
                    break;
                }
            }
        }
        #end

        if (controls.ACCEPT)
        {
            select();
        }

        /*if (controls.BACK)
        {
            close();
        }*/

        super.update(elapsed);
    }

    private function refresh():Void
    {
        var output:String = 'PAUSED\n\n';

        for (i in 0...options.length)
        {
            if (i == selected)
                output += '> ' + options[i] + ' <\n';
            else
                output += options[i] + '\n';
        }

        /*output += '\nUP / DOWN - Select';
        output += '\nENTER - Confirm';*/

        menuText.text = output;
        menuText.screenCenter();
    }

    private function select():Void
    {
        switch (options[selected])
        {
            case 'RESUME':
                close();
				CitroG.sound.music.resume();

            case 'RESTART':
                close();
				CitroG.sound.music.resume();
                GameState.resetState();

            case 'QUIT':
                close();
				CitroG.sound.music.stop();
                GameState.switchState(new MenuState());
        }
    }

    override public function close():Void
    {
        super.close();

		/*#if mobile
		removeCustomDPad();
		#end*/
    }
}























