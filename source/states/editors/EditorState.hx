package states.editors;

import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroText; 

import data.backend.GameState;
import data.controls.Controls;
import states.MenuState;

typedef EditorOption = {
	var label:String;
	var description:String;
	var action:Void->Void;
}

@:headerInclude("3ds.h")
class EditorState extends GameState
{
	var controls(get, never):Controls;
	inline function get_controls() return Controls.instance;

	var options:Array<EditorOption>;
	var selectedIndex:Int = 0;
	var listText:CitroText;
	var descText:CitroText;

	public function new() super();

	override public function create():Void
	{
		super.create();

		if (CitroG.sound.currentMusic == null || !CitroG.sound.currentMusic.isPlaying)
			CitroG.sound.playMusic("romfs:/assets/music/menus/menu.cwav", 1.0, true);

		var header = new CitroSprite(0, 0);
		header.makeGraphic(CitroG.WIDTH, 30, 0xFF263449);
		header.bottom = false;
		add(header);

		var title = new CitroText(0, 5, "ALI A-GAME / EDITOR ZONE");
		title.alignment = Align.CENTER;
		title.scale.set(0.6, 0.6);
		title.color = 0xFFFFFFFF;
		title.bottom = false;
		add(title);

		descText = new CitroText(0, 100, "");
		descText.alignment = Align.CENTER;
		descText.scale.set(0.45, 0.45);
		descText.color = 0xFF9EADC2;
		descText.bottom = false;
		add(descText);

		var bottomBg = new CitroSprite(0, 0);
		bottomBg.makeGraphic(CitroG.BOTTOM_WIDTH, CitroG.HEIGHT, 0xFF101722);
		bottomBg.bottom = true;
		add(bottomBg);

		var subtitle = new CitroText(0, 14, "Choose a workspace");
		subtitle.alignment = Align.CENTER;
		subtitle.scale.set(0.5, 0.5);
		subtitle.color = 0xFF9EADC2;
		subtitle.bottom = true;
		add(subtitle);

		listText = new CitroText(24, 60, "");
		listText.scale.set(0.5, 0.5);
		listText.color = 0xFFFFFFFF;
		listText.bottom = true;
		add(listText);

		var footer = new CitroText(0, 214, "UP/DOWN Select   A Open   B Menu");
		footer.alignment = Align.CENTER;
		footer.scale.set(0.35, 0.35);
		footer.color = 0xFF8798AE;
		footer.bottom = true;
		add(footer);

		options = [
			{label: "LEVEL EDITOR", description: "Build scenes, place objects and configure level data.", action: openLevelEditor},
			{label: "CHARACTER EDITOR", description: "Preview and configure character properties.", action: openCharacterEditor},
			{label: "ANIMATION EDITOR", description: "Create and preview sprite animations and frame timing.", action: openAnimationEditor},
			{label: "ELLAWY SCRIPT EDITOR", description: "Write and manage .ellawy mod scripts.", action: openScriptEditor}
		];
		refreshSelection();
	}

	override public function update(delta:Int):Void
	{
		super.update(delta);
		if (controls.GAME_UP_P) moveSelection(-1);
		else if (controls.GAME_DOWN_P) moveSelection(1);
		if (controls.ACCEPT)
		{
			CitroG.sound.play("romfs:/assets/music/sounds/confirm_sound.cwav");
			options[selectedIndex].action();
		}
		if (controls.BACK) GameState.switchState(new MenuState());
	}

	function moveSelection(amount:Int):Void
	{
		selectedIndex = (selectedIndex + amount + options.length) % options.length;
		CitroG.sound.play("romfs:/assets/music/sounds/scroll_sound.cwav");
		refreshSelection();
	}

	function refreshSelection():Void
	{
		var lines:Array<String> = [];
		for (i in 0...options.length)
			lines.push((i == selectedIndex ? "> " : "  ") + options[i].label + (i == selectedIndex ? " <" : ""));
		listText.text = lines.join("\n\n");
		descText.text = options[selectedIndex].description;
	}

	function openLevelEditor():Void GameState.switchState(new LevelEditorState());
	function openCharacterEditor():Void GameState.switchState(new CharacterEditorState());
	function openAnimationEditor():Void GameState.switchState(new AnimationEditorState());
	function openScriptEditor():Void GameState.switchState(new ScriptEditorState());
}