package states;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.backend.CitroTimer; 
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import data.backend.GameState;
import states.menus.SelectState;
import states.online.OnlineState;
import states.options.OptionsState;
import states.editors.EditorState;

@:headerInclude("3ds.h")
class MenuState extends CitroState
{
	public static var curSelected:Int = 0;
	var menuItems:CitroGroup;
	var selectedSomethin:Bool = false;
	var optionShit:Array<String> = ['play', 'online', 'options', 'exit'];
	private var bg:CitroSprite;

	override public function create()
	{
		super.create();
		if (CitroG.sound.currentMusic == null || !CitroG.sound.currentMusic.isPlaying) {
			CitroG.sound.playMusic("romfs:/assets/music/menus/menu.cwav", 1.0, true);
		}

		bg = new CitroSprite(0, 0);
		if (!bg.loadGraphic(Paths.imagePath('menus/Options/background')))
			bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF101722);
		bg.bottom = false;
		add(bg);

		var bg2 = new CitroSprite(0, 0);
		bg2.loadGraphic(Paths.imagePath("Menus/Options/background.t3x"));
		bg2.bottom = true;
		CitroG.state.add(bg2);

		menuItems = new CitroGroup();
		CitroG.state.add(menuItems);

		for (i in 0...optionShit.length)
		{
			var itemX:Float = 100;
			var itemY:Float = 40 + (i * 45);
			var menuItem = new CitroSprite(itemX, itemY);
			menuItem.loadGraphic('romfs:/assets/menus/Menus/${optionShit[i]}_button.t3x');
			menuItem.bottom = false;
			menuItem.scale.set(0.5, 0.5);
			menuItems.add(menuItem);
		}
		changeItem();
	}

	override public function update(delta:Int)
	{
		super.update(delta);
		if (!selectedSomethin)
		{
			if (HID.keyPressed(HIDKey.UP)) { changeItem(-1); CitroG.sound.play("romfs:/assets/music/sounds/scroll.cwav"); }
			if (HID.keyPressed(HIDKey.DOWN)) { changeItem(1); CitroG.sound.play("romfs:/assets/music/sounds/scroll.cwav"); }

			if (HID.keyPressed(HIDKey.B))
			{
				CitroG.sound.stopMusic();
				selectedSomethin = true;
				CitroG.sound.play("romfs:/assets/music/sounds/cancel.cwav");
				GameState.switchState(new TitleState());
			}

			if (HID.keyPressed(HIDKey.A))
			{
				CitroG.sound.play("romfs:/assets/music/sounds/confirm.cwav");
				selectedSomethin = true;
				var target = menuItems.members[curSelected];
				target.alpha = 0.5;
				
				var timer:Float = 0;
				CitroTimer.start(0.1, function() {
				switch (optionShit[curSelected]) {
					case 'play': GameState.switchState(new SelectState());
					case 'online': GameState.switchState(new OnlineState());
					#if MODS_ALLOWED
					case 'mods': GameState.switchState(new ModsState());
					#end
					case 'options': GameState.switchState(new OptionsState());
					case 'exit': CitroG.exitGame();
				}
			}, 1);
			}

			if (HID.keyPressed(HIDKey.X)) {
				GameState.switchState(new EditorState());
			}
		}
	}

	function changeItem(huh:Int = 0)
	{
		curSelected += huh;
		if (curSelected >= menuItems.length) curSelected = 0;
		if (curSelected < 0) curSelected = menuItems.length - 1;

		for (i in 0...menuItems.members.length)
		{
			var item = menuItems.members[i];
			if (i == curSelected) {
				item.alpha = 1.0;
				item.scale.set(0.6, 0.6); 
			} else {
				item.alpha = 0.6;
				item.scale.set(0.5, 0.5);
			}
		}
	}
}