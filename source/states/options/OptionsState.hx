package states.options;

import citro.object.CitroSprite;
import citro.CitroG;
import citro.object.CitroText;
import citro.backend.CitroColor;
import states.MenuState;

class OptionsState extends GameState
{
    private var selected:Int = 0;

    private final options:Array<String> = [
        'Data',
		'Controls',
		'Graphics',
		'Audio',
		'Gameplay',
    ];

	public var bg:CitroSprite;
    private var text:CitroText;

    function openSelectedSubstate(label:String) {
		switch(label) {
			case 'Data':
				openSubState(new substates.options.DataSubState());
			case 'Controls':
				openSubState(new substates.options.ControlsSubState());
			case 'Graphics':
				openSubState(new substates.options.GraphicsSubState());
			case 'Audio':
				openSubState(new substates.options.AudioSubState());
			case 'Gameplay':
				openSubState(new substates.options.GameplaySubState());
		}
	}

    override function create()
    {
        super.create();

        bg = new CitroSprite(0, 0).loadGraphic(Paths.image('menus/Options/background'));
		add(bg);

        text = new CitroText(0, 0, CitroG.width, '', 24);
        text.setFormat(null, 24, CitroColor.WHITE, CENTER);
        add(text);

		refresh();

		/*#if mobile
		addCustomDPad('EXITE', 'MENU');
		addCustomDPadCam();
		#end*/
    }

	override function closeSubState() {
		super.closeSubState();

		#if DISCORD_ALLOWED
		DiscordClient.changePresence("Options Menu", null);
		#end

		ClientPrefs.saveSettings();
		ClientPrefs.loadPrefs();

		#if mobile
		removeCustomDPad();
		addCustomDPad("NONE", "BACK");
		#end
	}

    override function update(elapsed:Float)
    {
        super.update(elapsed);

		if (CitroG.sound.music == null)
			CitroG.sound.playMusic(Paths.music('menus/menu'));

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
                var row = Std.int((touch.y - text.y) / 34) - 2;
                if (row >= 0 && row < options.length)
                {
                    selected = row;
                    refresh();
                    CitroG.sound.play(Paths.sound('confirm_sound'));
                    openSelectedSubstate(options[selected]);
                    break;
                }
            }
        }
        #end

        if (controls.ACCEPT)
        {
			CitroG.sound.play(Paths.sound('confirm_sound'));
            openSelectedSubstate(options[selected]);
        }

        if (controls.BACK)
        {
			CitroG.sound.play(Paths.sound('cancel_sound'));
            GameState.switchState(new MenuState());
        }
    }


    private function refresh():Void
    {
        var output:String = 'OPTIONS\n\n';

        for (i in 0...options.length)
        {
            var prefix:String = i == selected ? '> ' : '';
			var prefix2:String = i == selected ? ' <' : '';
            output += prefix + options[i] + prefix2 + '\n';
        }

        // output += '\nUP / DOWN - Select\nENTER - Open\nESC - Back';

        text.text = output;
        text.screenCenter();
    }

	override function destroy()
	{
		ClientPrefs.loadPrefs();
		super.destroy();
	}
}
























