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

	override public function create()
	{
		super.create();
		if (CitroG.sound.currentMusic == null || !CitroG.sound.currentMusic.isPlaying) {
			CitroG.sound.playMusic("romfs:/assets/music/menus/menu.cwav", 1.0, true);
		}

		var bg = new CitroSprite(0, 0);
		bg.loadGraphic("romfs:/assets/images/menus/Menus/background.t3x");
		bg.bottom = false;
		CitroG.state.add(bg);

		menuItems = new CitroGroup();
		CitroG.state.add(menuItems);

		for (i in 0...optionShit.length)
		{
			var baseX:Float = 40;
			var baseY:Float = 20;
			var menuItem = new CitroSprite(baseX + (i * 180), baseY + (i * 135));
			menuItem.loadGraphic('romfs:/assets/images/menus/Menus/${optionShit[i]}_button.t3x');
			menuItem.bottom = true;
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
				item.scale.x = 0.9; item.scale.y = 0.9;
			} else {
				item.alpha = 0.6;
				item.scale.x = 0.75; item.scale.y = 0.75;
			}
		}
	}
}