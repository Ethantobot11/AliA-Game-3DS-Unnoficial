package states.options;

import citro.object.CitroText;
import citro.backend.CitroColor;
import citro.CitroG;
import citro.backend.CitroKey;
import citro.backend.CitroGamepad;
import citro.backend.CitroGamepadInputID;
import citro.backend.CitroGamepadManager;

import data.objects.CheckboxThingie;
import data.objects.AttachedText;

import states.options.Option;

import data.controls.InputFormatter;

#if mobile
import mobile.backend.Vibration;
#end

class lBaseOptionsMenu extends GameSubState
{
	private var curOption:Option = null;
	private var curSelected:Int = 0;
	private var optionsArray:Array<Option>;

	private var grpOptions:FlxTypedGroup<Alphabet>;
	private var checkboxGroup:FlxTypedGroup<CheckboxThingie>;
	private var grpTexts:FlxTypedGroup<AttachedText>;

	private var descBox:FlxSprite;
	private var descText:CitroText;

	public var title:String;
	public var rpcTitle:String;

	public var bg:FlxSprite;

	#if mobile
	public var manager:MobileInputManager;
	#end

	public function new()
	{
		controls.isInSubstate = true;

		super();

		#if mobile
		manager = new MobileInputManager();
		#end

		if (title == null) title = 'Options';
		if (rpcTitle == null) rpcTitle = 'Options Menu';

		#if DISCORD_ALLOWED
		DiscordClient.changePresence(rpcTitle, null);
		#end

		bg = new FlxSprite().loadGraphic(Paths.image('menuDesat'));
		bg.screenCenter();
		bg.antialiasing = ClientPrefs.data.antialiasing;
		add(bg);

		grpOptions = new FlxTypedGroup<Alphabet>();
		add(grpOptions);

		grpTexts = new FlxTypedGroup<AttachedText>();
		add(grpTexts);

		checkboxGroup = new FlxTypedGroup<CheckboxThingie>();
		add(checkboxGroup);

		descBox = new FlxSprite().makeGraphic(1, 1, CitroColor.BLACK);
		descBox.alpha = 0.6;
		add(descBox);

		var titleText:Alphabet = new Alphabet(75, 45, title, true);
		titleText.setScale(0.6);
		titleText.alpha = 0.4;
		add(titleText);

		descText = new CitroText(50, 600, 1180, "", 32);
		descText.setFormat(Paths.font("vcr.ttf"), 32, CitroColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, CitroColor.BLACK);
		descText.scrollFactor.set();
		descText.borderSize = 2.4;
		add(descText);

		for (i in 0...optionsArray.length)
		{
			var optionText:Alphabet = new Alphabet(290, 260, optionsArray[i].name, false);
			optionText.isMenuItem = true;
			optionText.targetY = i;
			grpOptions.add(optionText);

			if (optionsArray[i].type == 'bool')
			{
				var checkbox:CheckboxThingie = new CheckboxThingie(optionText.x - 105, optionText.y, Std.string(optionsArray[i].getValue()) == 'true');
				checkbox.sprTracker = optionText;
				checkbox.ID = i;
				checkboxGroup.add(checkbox);
			}
			else
			{
				optionText.x -= 80;
				optionText.startPosition.x -= 80;
				var valueText:AttachedText = new AttachedText('' + optionsArray[i].getValue(), optionText.width + 60);
				valueText.sprTracker = optionText;
				valueText.copyAlpha = true;
				valueText.ID = i;
				grpTexts.add(valueText);
				optionsArray[i].child = valueText;
			}
			updateTextFrom(optionsArray[i]);
		}

		changeSelection();
		reloadCheckboxes();

		#if mobile
		addTouchPad("LEFT_FULL", "A_B_C");
		#end
	}

	public function addOption(option:Option)
	{
		if (optionsArray == null || optionsArray.length < 1) optionsArray = [];
		optionsArray.push(option);
		return option;
	}

	var nextAccept:Int = 5;
	var holdTime:Float = 0;
	var holdValue:Float = 0;

	var bindingKey:Bool = false;
	var holdingEsc:Float = 0;
	var bindingBlack:FlxSprite;
	var bindingText:Alphabet;
	var bindingText2:Alphabet;

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		if (bindingKey)
		{
			bindingKeyUpdate(elapsed);
			return;
		}

		if (controls.UI_UP_P)
		{
			changeSelection(-1);
		}
		if (controls.UI_DOWN_P)
		{
			changeSelection(1);
		}

		if (controls.BACK)
		{
			ClientPrefs.saveSettings();
			close();
			CitroG.sound.play(Paths.sound('cancelMenu'));
			triggerVibration(Short);
		}

		if (nextAccept <= 0)
		{
			if (curOption.type == 'bool')
			{
				if (controls.ACCEPT)
				{
					CitroG.sound.play(Paths.sound('scrollMenu'));
					triggerVibration(Medium);
					curOption.setValue((curOption.getValue() == true) ? false : true);
					curOption.change();
					reloadCheckboxes();
				}
			}
			else
			{
				if (curOption.type == 'keybind')
				{
					if (controls.ACCEPT)
					{
						bindingBlack = new FlxSprite().makeGraphic(1, 1, CitroColor.WHITE);
						bindingBlack.scale.set(CitroG.width, CitroG.height);
						bindingBlack.updateHitbox();
						bindingBlack.alpha = 0;
						CitroTween.tween(bindingBlack, {alpha: 0.6}, 0.35, {ease: CitroEase.linear});
						add(bindingBlack);

						bindingText = new Alphabet(CitroG.width / 2, 160, "Rebinding " + curOption.name, false);
						bindingText.alignment = CENTERED;
						add(bindingText);

						var funnyText:String;

						if (controls.mobileC)
						{
							funnyText = "Hold B to Cancel\nHold C to Delete";
						}
						else
						{
							funnyText = "Hold ESC to Cancel\nHold Backspace to Delete";
						}

						bindingText2 = new Alphabet(CitroG.width / 2, 340, funnyText, true);
						bindingText2.alignment = CENTERED;
						add(bindingText2);

						bindingKey = true;
						holdingEsc = 0;
						ClientPrefs.toggleVolumeKeys(false);
						CitroG.sound.play(Paths.sound('scrollMenu'));
						triggerVibration(Medium);
					}
				}
				else if (controls.UI_LEFT || controls.UI_RIGHT)
				{
					var pressed = (controls.UI_LEFT_P || controls.UI_RIGHT_P);
					if (holdTime > 0.5 || pressed)
					{
						if (pressed)
						{
							var add:Dynamic = null;
							if (curOption.type != 'string')
								add = controls.UI_LEFT ? -curOption.changeValue : curOption.changeValue;

							switch (curOption.type)
							{
								case 'int' | 'float' | 'percent':
									holdValue = curOption.getValue() + add;
									if (holdValue < curOption.minValue) holdValue = curOption.minValue;
									else if (holdValue > curOption.maxValue) holdValue = curOption.maxValue;

									switch (curOption.type)
									{
										case 'int':
											holdValue = Math.round(holdValue);
											curOption.setValue(holdValue);

										case 'float' | 'percent':
											holdValue = CitroMath.roundDecimal(holdValue, curOption.decimals);
											curOption.setValue(holdValue);
									}

								case 'string':
									var num:Int = curOption.curOption;
									if (controls.UI_LEFT_P) --num;
									else num++;

									if (num < 0)
										num = curOption.options.length - 1;
									else if (num >= curOption.options.length)
										num = 0;

									curOption.curOption = num;
									curOption.setValue(curOption.options[num]);
							}
							updateTextFrom(curOption);
							curOption.change();
							CitroG.sound.play(Paths.sound('scrollMenu'));
							triggerVibration(Short);
						}
						else if (curOption.type != 'string')
						{
							holdValue += curOption.scrollSpeed * elapsed * (controls.UI_LEFT ? -1 : 1);
							if (holdValue < curOption.minValue) holdValue = curOption.minValue;
							else if (holdValue > curOption.maxValue) holdValue = curOption.maxValue;

							switch (curOption.type)
							{
								case 'int':
									curOption.setValue(Math.round(holdValue));

								case 'float' | 'percent':
									curOption.setValue(CitroMath.roundDecimal(holdValue, curOption.decimals));
							}
							updateTextFrom(curOption);
							curOption.change();
						}
					}

					if (curOption.type != 'string')
						holdTime += elapsed;
				}
				else if (controls.UI_LEFT_R || controls.UI_RIGHT_R)
				{
					if (holdTime > 0.5) CitroG.sound.play(Paths.sound('scrollMenu'));
					holdTime = 0;
				}
			}

			var resetPressed:Bool = controls.RESET;
			#if mobile
			resetPressed = resetPressed || touchPad.buttonC.justPressed;
			#end

			if (resetPressed)
			{
				var leOption:Option = optionsArray[curSelected];
				if (leOption.type != 'keybind')
				{
					leOption.setValue(leOption.defaultValue);
					if (leOption.type != 'bool')
					{
						if (leOption.type == 'string') leOption.curOption = leOption.options.indexOf(leOption.getValue());
						updateTextFrom(leOption);
					}
				}
				else
				{
					leOption.setValue(!Controls.instance.controllerMode ? leOption.defaultKeys.keyboard : leOption.defaultKeys.gamepad);
					updateBind(leOption);
				}
				leOption.change();
				CitroG.sound.play(Paths.sound('cancelMenu'));
				triggerVibration(Medium);
				reloadCheckboxes();
			}
		}

		if (nextAccept > 0)
		{
			nextAccept -= 1;
		}
	}

	function bindingKeyUpdate(elapsed:Float)
	{
		var cancelHeld:Bool = CitroG.keys.pressed.ESCAPE || CitroG.gamepads.anyPressed(B);
		var deleteHeld:Bool = CitroG.keys.pressed.BACKSPACE || CitroG.gamepads.anyPressed(BACK);

		#if mobile
		cancelHeld = cancelHeld || touchPad.buttonB.pressed;
		deleteHeld = deleteHeld || touchPad.buttonC.pressed;
		#end

		if (cancelHeld)
		{
			holdingEsc += elapsed;
			if (holdingEsc > 0.5)
			{
				CitroG.sound.play(Paths.sound('cancelMenu'));
				triggerVibration(Medium);
				closeBinding();
			}
		}
		else if (deleteHeld)
		{
			holdingEsc += elapsed;
			if (holdingEsc > 0.5)
			{
				if (!controls.controllerMode) curOption.keys.keyboard = NONE;
				else curOption.keys.gamepad = NONE;
				updateBind(!controls.controllerMode ? InputFormatter.getKeyName(NONE) : InputFormatter.getGamepadName(NONE));
				CitroG.sound.play(Paths.sound('cancelMenu'));
				triggerVibration(Medium);
				closeBinding();
			}
		}
		else
		{
			holdingEsc = 0;
			var changed:Bool = false;

			if (!controls.controllerMode)
			{
				if (CitroG.keys.justPressed.ANY || CitroG.keys.justReleased.ANY)
				{
					var keyPressed:CitroKey = cast (CitroG.keys.firstJustPressed(), CitroKey);
					var keyReleased:CitroKey = cast (CitroG.keys.firstJustReleased(), CitroKey);

					if (keyPressed != NONE && keyPressed != ESCAPE && keyPressed != BACKSPACE)
					{
						changed = true;
						curOption.keys.keyboard = keyPressed;
					}
					else if (keyReleased != NONE && (keyReleased == ESCAPE || keyReleased == BACKSPACE))
					{
						changed = true;
						curOption.keys.keyboard = keyReleased;
					}
				}
			}
			else if (CitroG.gamepads.anyJustPressed(ANY) || CitroG.gamepads.anyJustPressed(LEFT_TRIGGER) || CitroG.gamepads.anyJustPressed(RIGHT_TRIGGER) || CitroG.gamepads.anyJustReleased(ANY))
			{
				var keyPressed:CitroGamepadInputID = NONE;
				var keyReleased:CitroGamepadInputID = NONE;

				if (CitroG.gamepads.anyJustPressed(LEFT_TRIGGER))
					keyPressed = LEFT_TRIGGER;
				else if (CitroG.gamepads.anyJustPressed(RIGHT_TRIGGER))
					keyPressed = RIGHT_TRIGGER;
				else
				{
					for (i in 0...CitroG.gamepads.numActiveGamepads)
					{
						var gamepad:FlxGamepad = CitroG.gamepads.getByID(i);
						if (gamepad != null)
						{
							keyPressed = gamepad.firstJustPressedID();
							keyReleased = gamepad.firstJustReleasedID();
							if (keyPressed != NONE || keyReleased != NONE) break;
						}
					}
				}

				if (keyPressed != NONE && keyPressed != CitroGamepadInputID.BACK && keyPressed != CitroGamepadInputID.B)
				{
					changed = true;
					curOption.keys.gamepad = keyPressed;
				}
				else if (keyReleased != NONE && (keyReleased == CitroGamepadInputID.BACK || keyReleased == CitroGamepadInputID.B))
				{
					changed = true;
					curOption.keys.gamepad = keyReleased;
				}
			}

			if (changed)
			{
				var key:String = null;
				if (!controls.controllerMode)
				{
					if (curOption.keys.keyboard == null) curOption.keys.keyboard = 'NONE';
					curOption.setValue(curOption.keys.keyboard);
					key = InputFormatter.getKeyName(CitroKey.fromString(curOption.keys.keyboard));
				}
				else
				{
					if (curOption.keys.gamepad == null) curOption.keys.gamepad = 'NONE';
					curOption.setValue(curOption.keys.gamepad);
					key = InputFormatter.getGamepadName(CitroGamepadInputID.fromString(curOption.keys.gamepad));
				}
				updateBind(key);
				CitroG.sound.play(Paths.sound('confirmMenu'));
				triggerVibration(Medium);
				closeBinding();
			}
		}
	}

	final MAX_KEYBIND_WIDTH = 320;

	function updateBind(?text:String = null, ?option:Option = null)
	{
		if (option == null) option = curOption;
		if (text == null)
		{
			text = option.getValue();
			if (text == null) text = 'NONE';

			if (!controls.controllerMode)
				text = InputFormatter.getKeyName(CitroKey.fromString(text));
			else
				text = InputFormatter.getGamepadName(CitroGamepadInputID.fromString(text));
		}

		var bind:AttachedText = cast option.child;
		var attach:AttachedText = new AttachedText(text, bind.offsetX);
		attach.sprTracker = bind.sprTracker;
		attach.copyAlpha = true;
		attach.ID = bind.ID;
		playstationCheck(attach);
		attach.scaleX = Math.min(1, MAX_KEYBIND_WIDTH / attach.width);
		attach.x = bind.x;
		attach.y = bind.y;

		option.child = attach;
		grpTexts.insert(grpTexts.members.indexOf(bind), attach);
		grpTexts.remove(bind);
		bind.destroy();
	}

	function playstationCheck(alpha:Alphabet)
	{
		if (!controls.controllerMode) return;

		var gamepad:FlxGamepad = CitroG.gamepads.firstActive;
		var model:FlxGamepadModel = gamepad != null ? gamepad.detectedModel : UNKNOWN;
		var letter = alpha.letters[0];
		if (model == PS4)
		{
			switch (alpha.text)
			{
				case '[', ']':
					letter.image = 'alphabet_playstation';
					letter.updateHitbox();

					letter.offset.x += 4;
					letter.offset.y -= 5;
			}
		}
	}

	function closeBinding()
	{
		bindingKey = false;
		bindingBlack.destroy();
		remove(bindingBlack);

		bindingText.destroy();
		remove(bindingText);

		bindingText2.destroy();
		remove(bindingText2);
		ClientPrefs.toggleVolumeKeys(true);
	}

	function updateTextFrom(option:Option)
	{
		if (option.type == 'keybind')
		{
			updateBind(option);
			return;
		}

		var text:String = option.displayFormat;
		var val:Dynamic = option.getValue();
		if (option.type == 'percent') val *= 100;
		var def:Dynamic = option.defaultValue;
		option.text = text.replace('%v', val).replace('%d', def);
	}

	function changeSelection(change:Int = 0)
	{
		curSelected += change;
		if (curSelected < 0)
			curSelected = optionsArray.length - 1;
		else if (curSelected >= optionsArray.length)
			curSelected = 0;

		descText.text = optionsArray[curSelected].description;
		descText.screenCenter(Y);
		descText.y += 270;

		var index:Int = 0;

		for (item in grpOptions.members)
		{
			item.targetY = index - curSelected;
			index++;

			item.alpha = 0.6;
			if (item.targetY == 0) item.alpha = 1;
		}
		for (text in grpTexts)
		{
			text.alpha = 0.6;
			if (text.ID == curSelected) text.alpha = 1;
		}

		descBox.setPosition(descText.x - 10, descText.y - 10);
		descBox.setGraphicSize(Std.int(descText.width + 20), Std.int(descText.height + 25));
		descBox.updateHitbox();

		curOption = optionsArray[curSelected];
		CitroG.sound.play(Paths.sound('scrollMenu'));

		if (change != 0) triggerVibration(Short);
	}

	function reloadCheckboxes()
		for (checkbox in checkboxGroup)
			checkbox.daValue = Std.string(optionsArray[checkbox.ID].getValue()) == 'true';

	inline function triggerVibration(pattern:VibrationPattern):Void
	{
		#if mobile
		Vibration.trigger(pattern);
		#end
	}
}












