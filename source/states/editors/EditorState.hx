package states.editors;

import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.backend.CitroColor;
import citro.backend.CitroTween;
import citro.backend.CitroEase;
import citro.object.CitroGroup;
import citro.backend.CitroUIBox;
import citro.backend.CitroUIButton;

/**
 * Visual editor hub for AliA-Game.
 * The layout borrows the panel/tool workflow of game editors without importing FNF content.
 */
class EditorState extends GameState
{
	private var options:Array<EditorOption>;
	private var selectedIndex:Int = 0;
	private var descriptions:CitroGroup;
	private var footer:CitroText;
	private var optionButtons:Array<CitroUIButton> = [];
	private var optionLabels:Array<CitroText> = [];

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

	override public function create():Void
	{
		super.create();

		if (CitroG.sound.music == null || !CitroG.sound.music.playing) {
		    CitroG.sound.playMusic(Paths.music('menus/menu'), 1, true);
		} else if (CitroG.sound.music != null || !CitroG.sound.music.playing) {
			CitroG.sound.music.resume();
		}

		CitroG.camera.bgColor = 0xFF101722;

		var background = new CitroSprite().makeGraphic(CitroG.width, CitroG.height, 0xFF101722);
		add(background);
		// Keep the editor header clear of the engine's top-left debug overlay.
		add(new CitroUIBox(0, 48, CitroG.width, 58, "ALI A-GAME / EDITOR ZONE"));

		var subtitle = new CitroText(22, 118, CitroG.width - 44, "Choose a workspace", 16);
		subtitle.setFormat(null, 16, 0xFF9EADC2, LEFT);
		add(subtitle);

		options = [
			{label:"LEVEL EDITOR", description:"Build scenes, place objects and configure level data.", action:openLevelEditor},
			{label:"CHARACTER EDITOR", description:"Preview and configure character properties.", action:openCharacterEditor},
			{label:"ANIMATION EDITOR", description:"Create and preview sprite animations and frame timing.", action:openAnimationEditor},
			{label:"ELLAWY SCRIPT EDITOR", description:"Write and manage .ellawy mod scripts.", action:openScriptEditor}
		];

		descriptions = new CitroGroup();
		add(descriptions);

		var cardW = CitroG.width - 44;
		var cardH = Std.int(Math.min(82, (CitroG.height - 226) / 4));
		for (i in 0...options.length)
		{
			var y = 154 + i * (cardH + 10);
			var option = options[i];
			var button = new CitroUIButton(22, y, cardW, cardH, option.label, function() {
				CitroG.sound.play(Paths.sound("confirm_sound"));
				option.action();
			});
			// Keep hit testing in CitroUIButton, but render labels as state-level
			// text objects so they are not clipped by CitroGroup bounds.
			button.caption.visible = false;
			optionButtons.push(button);
			add(button);

			var label = new CitroText(40, y + 10, cardW - 36, options[i].label, 17);
			label.setFormat(null, 17, CitroColor.WHITE, LEFT);
			label.color = i == selectedIndex ? CitroColor.YELLOW : CitroColor.WHITE;
			optionLabels.push(label);
			add(label);

			var desc = new CitroText(40, y + 42, cardW - 36, options[i].description, 12);
			desc.setFormat(null, 12, 0xFF9EADC2, LEFT);
			descriptions.add(desc);
		}

		footer = new CitroText(20, CitroG.height - 32, CitroG.width - 40, "UP / DOWN  SELECT     ENTER  OPEN     BACK  MENU", 12);
		footer.setFormat(null, 12, 0xFF8798AE, CENTER);
		add(footer);

		#if mobile
		addCustomDPad('NONE', 'BACK');
		addCustomDPadCam();
		#end
		refreshSelection();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (controls.GAME_UP_P) moveSelection(-1);
		else if (controls.GAME_DOWN_P) moveSelection(1);
		if (controls.ACCEPT) options[selectedIndex].action();
		if (controls.BACK) GameState.switchState(new MenuState());
	}

	private function moveSelection(amount:Int):Void
	{
		selectedIndex = CitroMath.wrap(selectedIndex + amount, 0, options.length - 1);
		CitroG.sound.play(Paths.sound("scroll_sound"));
		refreshSelection();
	}

	private function refreshSelection():Void
	{
		for (i in 0...optionButtons.length)
		{
			var active = i == selectedIndex;
			optionButtons[i].background.color = active ? 0xFF315A7C : 0xFF202B3A;
			optionButtons[i].background.alpha = active ? 0.65 : 0.28;
			// Card titles are rendered as standalone CitroText objects; the CitroUIButton
			// captions stay hidden and are used only for click/touch hit testing.
			if (optionLabels[i] != null)
			{
				optionLabels[i].color = active ? CitroColor.YELLOW : CitroColor.WHITE;
				CitroTween.cancelTweensOf(optionLabels[i]);
				CitroTween.tween(optionLabels[i], {x: active ? 46 : 40, alpha: active ? 1 : 0.78}, 0.16, {ease: CitroEase.quadOut});
			}
			if (descriptions.members[i] != null)
			{
				descriptions.members[i].color = active ? CitroColor.WHITE : 0xFF9EADC2;
				CitroTween.cancelTweensOf(descriptions.members[i]);
				CitroTween.tween(descriptions.members[i], {x: active ? 46 : 40, alpha: active ? 1 : 0.68}, 0.16, {ease: CitroEase.quadOut});
			}
			CitroTween.cancelTweensOf(optionButtons[i]);
			CitroTween.tween(optionButtons[i], {x: active ? 28 : 22}, 0.16, {ease: CitroEase.quadOut});
			CitroTween.cancelTweensOf(optionButtons[i].background);
			CitroTween.tween(optionButtons[i].background, {alpha: active ? 0.95 : 0.55}, 0.16, {ease: CitroEase.quadOut});
		}
	}

	private function openLevelEditor():Void GameState.switchState(new LevelEditorState());
	private function openCharacterEditor():Void GameState.switchState(new CharacterEditorState());
	private function openAnimationEditor():Void GameState.switchState(new AnimationEditorState());
	private function openScriptEditor():Void GameState.switchState(new ScriptEditorState());
}

typedef EditorOption =
{
	var label:String;
	var description:String;
	var action:Void->Void;
}























