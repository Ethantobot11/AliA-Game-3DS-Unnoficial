package substates;

import citro.CitroG;
import citro.state.CitroSubState;
import citro.object.CitroText;
import citro.object.CitroText; 
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import data.backend.GameState;
import data.backend.Paths;
import states.MenuState;

@:headerInclude("3ds.h")
class PauseSubState extends CitroSubState
{
	private var selected:Int = 0;
	private final options:Array<String> = ['RESUME', 'RESTART', 'QUIT'];
	private var menuText:CitroText;

	public function new()
	{
		super(0xB2000000);
	}

	override public function create()
	{
		super.create();
		menuText = new CitroText(0, 70, "");
		menuText.alignment = Align.CENTER;
		menuText.scale.set(0.5, 0.5);
		menuText.color = 0xFFFFFFFF;
		menuText.bottom = true;
		add(menuText);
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
		if (HID.keyPressed(HIDKey.A)) select();
		if (HID.keyPressed(HIDKey.B)) close();
	}

	private function refresh():Void
	{
		var output = "PAUSED\n\n";
		for (i in 0...options.length)
			output += (i == selected ? "> " + options[i] + " <" : "  " + options[i]) + "\n";
		menuText.text = output;
	}

	private function select():Void
	{
		switch (options[selected])
		{
			case 'RESUME':
				close();
			case 'RESTART':
				var cls = Type.getClass(CitroG.state);
				close();
				GameState.switchState(Type.createInstance(cls, []));
			case 'QUIT':
				close();
				CitroG.sound.stopMusic();
				GameState.switchState(new MenuState());
		}
	}
}