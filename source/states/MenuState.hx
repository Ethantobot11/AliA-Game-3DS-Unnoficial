package states;

import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroObject;
import citro.object.CitroGroup;
import citro.object.CitroText;
import citro.backend.CitroColor;
import citro.backend.CitroTransitionableState;
import citro.backend.CitroFlicker;
import citro.backend.CitroEase;
import citro.backend.CitroTween;
import citro.backend.CitroKey;
import citro.backend.CitroAtlasFrames;

import citro.backend.CitroSystem as CitroSystem;
import citro.backend.CitroApplication;

import states.menus.SelectState;
import states.online.OnlineState;
import states.options.OptionsState;

import states.editors.EditorState;

#if MODS_ALLOWED
import states.menus.ModsState;
#end

#if DISCORD_ALLOWED
import data.debug.DiscordRPC;
#end

using StringTools;

class MenuState extends GameState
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

	#if mobile
    public var manager:MobileInputManager;
    #end

    public function new():Void
    {
        super();
        #if mobile
        manager = new MobileInputManager();
        #end
    }

	override function create()
	{
		if (CitroG.sound.music == null || !CitroG.sound.music.playing) {
		    CitroG.sound.playMusic(Paths.music('menus/menu'), 1, true);
		} else if (CitroG.sound.music != null || !CitroG.sound.music.playing) {
			CitroG.sound.music.resume();
		}
		
		#if MODS_ALLOWED
		Mods.pushGlobalMods();
		Mods.loadTopMod();
		#end

		#if DISCORD_ALLOWED
		DiscordClient.changePresence("Menus", null);
		#end

		transIn = CitroTransitionableState.defaultTransIn;
		transOut = CitroTransitionableState.defaultTransOut;

		persistentUpdate = persistentDraw = true;

		var bg:CitroSprite = new CitroSprite(0, 0).loadGraphic(Paths.image('menus/Menus/background'));
		add(bg);

		menuItems = new CitroGroup();
		add(menuItems);

		for (i in 0...optionShit.length)
		{
			var baseX:Float = 40;
			var baseY:Float = 20;
			
			var menuItem:CitroSprite = new CitroSprite(baseX + (i * 180), baseY + (i * 135));
			menuItem.loadGraphic(Paths.image('menus/Menus/' + optionShit[i] + '_button'));
			menuItems.add(menuItem);

			var scr:Float = (optionShit.length - 4) * 0.9;
			if (optionShit.length < 6)
				scr = 0;
			menuItem.scrollFactor.set(0, scr);
			//menuItems.centerOffsets();
			menuItem.updateHitbox();
		}

		/*var version:CitroText = new CitroText(12, CitroG.height - 24, 0, 'Ali Alafandy Game v' + Application.current.meta.get('version'), 12);
		version.scrollFactor.set();
		version.setFormat("VCR OSD Mono", 16, CitroColor.WHITE, LEFT, CitroTextBorderStyle.OUTLINE, CitroColor.BLACK);
		add(version);*/

		changeItem();

		super.create();

		#if mobile
		addCustomDPad('NONE', 'SECRET');
		addCustomDPadCam();
		#end
	}

	override function update(elapsed:Float)
	{
		/*if (CitroG.sound.music == null || !CitroG.sound.music.playing)
		{
		    CitroG.sound.playMusic(Paths.music('menus/menu'), 1, true);
		} else if (CitroG.sound.music != null || !CitroG.sound.music.playing) {
			CitroG.sound.music.resume();
		}*/

		if (!selectedSomethin)
		{
			#if mobile
			for (i in 0...menuItems.members.length)
			{
				if (TouchUtil.justPressedOn(menuItems.members[i]))
				{
					curSelected = i;
					changeItem();
					activateMobileItem(i);
					break;
				}
			}
			#end

			if (controls.UI_UP_P)
				changeItem(-1);

			if (controls.UI_DOWN_P)
				changeItem(1);

			if (controls.BACK)
			{
				CitroG.sound.music.stop();
				selectedSomethin = true;
				CitroG.sound.play(Paths.sound('cancel_sound'));
				GameState.switchState(new states.TitleState());
			}

			if (controls.ACCEPT)
			{
				//CitroG.sound.music.pause(); ?
				CitroG.sound.play(Paths.sound('confirm_sound'));
				selectedSomethin = true;

				CitroFlicker.flicker(menuItems.members[curSelected], 1, 0.06, false, false, function(flick:CitroFlicker)
				{
					switch (optionShit[curSelected]) {
						case 'play': GameState.switchState(new SelectState());
						case 'online': GameState.switchState(new OnlineState());
						#if MODS_ALLOWED
						case 'mods': GameState.switchState(new ModsState());
						#end
						case 'options': GameState.switchState(new OptionsState());
						case 'exit': LimeSystem.exit(1);
					}
				});

				for (i in 0...menuItems.members.length)
				{
					if (i == curSelected)
						continue;

					CitroTween.tween(menuItems.members[i], {alpha: 0}, 0.4, {
						ease: CitroEase.quadOut,
						onComplete: function(twn:CitroTween)
						{
							menuItems.members[i].kill();
						}
					});
				}
			}

			if (CitroG.keys.justPressed.E #if mobile || customDPad.secretButton.justPressed #end)
			{
				GameState.switchState(new EditorState());
			}
		}

		super.update(elapsed);
	}

	#if mobile
	private function activateMobileItem(index:Int):Void
	{
		if (selectedSomethin || index < 0 || index >= optionShit.length) return;
		CitroG.sound.play(Paths.sound('confirm_sound'));
		selectedSomethin = true;

		CitroFlicker.flicker(menuItems.members[index], 1, 0.06, false, false, function(flick:CitroFlicker)
		{
			switch (optionShit[index]) {
				case 'play': GameState.switchState(new SelectState());
				case 'online': GameState.switchState(new OnlineState());
				#if MODS_ALLOWED
				case 'mods': GameState.switchState(new ModsState());
				#end
				case 'options': GameState.switchState(new OptionsState());
				case 'exit': LimeSystem.exit(1);
			}
		});

		for (i in 0...menuItems.members.length)
		{
			if (i == curSelected)
				continue;

			CitroTween.tween(menuItems.members[i], {alpha: 0}, 0.4, {
			    ease: CitroEase.quadOut,
			    onComplete: function(twn:CitroTween)
			    {
			        menuItems.members[i].kill();
			    }
			});
		}
	}
	#end

	function changeItem(huh:Int = 0)
	{
	    CitroG.sound.play(Paths.sound('scroll_sound'));
	
	    curSelected += huh;
	
	    if (curSelected >= menuItems.length)
	        curSelected = 0;
	    if (curSelected < 0)
	        curSelected = menuItems.length - 1;
	
	    for (i in 0...menuItems.members.length)
	    {
	        var item = menuItems.members[i];
	
	        if (i == curSelected)
	        {
	            item.alpha = 1.0;
	            item.scale.set(0.9, 0.9);
				// item.x = item.x - 20;
			/*} else if ( && ) {
				item.alpha = 0.6;
	            item.scale.set(0.75, 0.75);
				item.x = item.x + 20;*/
	        } else {
	            item.alpha = 0.6;
	            item.scale.set(0.75, 0.75);
	        }
	        
	        item.updateHitbox();
	    }
	}
}























