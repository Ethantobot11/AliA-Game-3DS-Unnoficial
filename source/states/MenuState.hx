package states;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.backend.CitroTimer; 
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import data.backend.GameState;
import data.backend.Paths;
import states.menus.SelectState;
import states.online.OnlineState;
import states.options.OptionsState;
import states.editors.EditorState;

#if MODS_ALLOWED
import states.menus.ModsState;
#end

@:headerInclude("3ds.h")
class MenuState extends CitroState
{
	public static var curSelected:Int = 0;
	var menuItems:CitroGroup;
	var selectedSomethin:Bool = false;

	var optionShit:Array<String> = [
		'play',
		'online',
		#if MODS_ALLOWED
		'mods',
		#end
		'options',
		'exit'
	];

	override public function create()
	{
		super.create();
		if (CitroG.sound.currentMusic == null || !CitroG.sound.currentMusic.isPlaying) {
			CitroG.sound.playMusic(Paths.music('menus/menu'), 1.0, true);
		}

		var bg = Paths.image('menus/Menus/background');
		bg.bottom = false;
		add(bg);

		var bgBottom = new CitroSprite(0, 0);
		bgBottom.makeGraphic(CitroG.BOTTOM_WIDTH, CitroG.HEIGHT, 0xFF101722);
		bgBottom.bottom = true;
		add(bgBottom);

		menuItems = new CitroGroup();
		add(menuItems);

		var baseX:Float = 10;
		var baseY:Float = 0;
		var dx:Float = 80;
		var dy:Float = 50;
		var baseScale:Float = 0.45;

		for (i in 0...optionShit.length)
		{
			var itemX:Float = baseX + (i * dx);
			var itemY:Float = baseY + (i * dy);
			
			var menuItem = new CitroSprite(itemX, itemY);
			menuItem.loadGraphic(Paths.imagePath('menus/Menus/' + optionShit[i] + '_button'));
			menuItem.bottom = false;
			menuItem.scale.set(baseScale, baseScale);
			menuItems.add(menuItem);
		}
		changeItem();
	}

	override public function update(delta:Int)
	{
		super.update(delta);
		if (!selectedSomethin)
		{
			if (HID.keyPressed(HIDKey.UP)) { changeItem(-1); CitroG.sound.play(Paths.sound('scroll_sound')); }
			if (HID.keyPressed(HIDKey.DOWN)) { changeItem(1); CitroG.sound.play(Paths.sound('scroll_sound')); }

			if (HID.keyPressed(HIDKey.B))
			{
				CitroG.sound.stopMusic();
				selectedSomethin = true;
				CitroG.sound.play(Paths.sound('cancel_sound'));
				GameState.switchState(new TitleState());
			}

			if (HID.keyPressed(HIDKey.A))
			{
				CitroG.sound.play(Paths.sound('confirm_sound'));
				selectedSomethin = true;
				var target = menuItems.members[curSelected];
				target.alpha = 0.5;
				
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
		CitroG.sound.play(Paths.sound('scroll_sound'));
		curSelected += huh;
		if (curSelected >= menuItems.length) curSelected = 0;
		if (curSelected < 0) curSelected = menuItems.length - 1;

		var baseScale:Float = 0.45;
		var selectedScale:Float = 0.55;

		for (i in 0...menuItems.members.length)
		{
			var item = menuItems.members[i];
			if (i == curSelected) {
				item.alpha = 1.0;
				item.scale.set(selectedScale, selectedScale); 
			} else {
				item.alpha = 0.6;
				item.scale.set(baseScale, baseScale);
			}
		}
	}
}