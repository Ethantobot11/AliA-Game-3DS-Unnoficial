package states.menus;

import citro.CitroG;
import citro.backend.CitroTimer;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroAnimate;
import citro.object.CitroText; 
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import data.backend.GameState;
import data.backend.Paths;
import states.PlayState;

class CharacterState extends GameState
{
	public static var selectedCharacter:String = "Ellawy";
	public static var selectedCharacterIndex:Int = 0;

	var index:Int = 0;
	var confirmingSelection:Bool = false;
	var chars:Array<String> = ["Ellawy", "Hamedo", "Zezo", "Shaaban", "Ellawy+"];

	var gridGroup:CitroGroup;
	var nameTxt:CitroText;
	var selectors:Array<CitroAnimate> = [];
	var characterBoxes:Array<CitroAnimate> = [];
	static inline var SLOTS:Int = 5;
	static inline var BOX_SIZE:Float = 64;
	static inline var SPACING_X:Float = 12;

	public function new() super();

	override public function create()
	{
		super.create();
		CitroG.sound.playMusic(Paths.music('menus/select_character'), 1.0, true);

		var bg = new CitroSprite(0, 0);
		if (!bg.loadGraphic(Paths.imagePath('menus/background')))
			bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF101722);
		bg.bottom = false;
		add(bg);

		nameTxt = new CitroText(0, 40, "Select Character");
		nameTxt.alignment = Align.CENTER;
		nameTxt.scale.set(0.6, 0.6);
		nameTxt.color = 0xFFFFFFFF;
		nameTxt.bottom = false;
		add(nameTxt);

		gridGroup = new CitroGroup();
		gridGroup.bottom = false;
		add(gridGroup);

		createGrid();
		updateSelection();
	}

	private function fitTo(obj:CitroAnimate, size:Float):Void
	{
		if (obj.width > 0) obj.scale.set(size / obj.width, size / obj.width);
	}

	private function createGrid()
	{
		selectors = [];
		characterBoxes = [];

		var gridWidth:Float = SLOTS * BOX_SIZE + (SLOTS - 1) * SPACING_X;
		var startX:Float = (CitroG.WIDTH - gridWidth) / 2;
		var startY:Float = 96;
		var ceaPath:String = Paths.getPath('menus/Selects/char_place.cea');

		for (i in 0...chars.length)
		{
			var posX:Float = startX + (i % SLOTS) * (BOX_SIZE + SPACING_X);
			var posY:Float = startY + Std.int(i / SLOTS) * (BOX_SIZE + 16);

			var box = new CitroAnimate(ceaPath, "Idle");
			box.looped = true;
			box.x = posX; box.y = posY;
			box.bottom = false;
			fitTo(box, BOX_SIZE);
			gridGroup.add(box);
			characterBoxes.push(box);

			var charName = chars[i];
			var iconKey = charName == "Ellawy+" ? 'characters/Ellawy/icon-partner' : 'characters/$charName/icon';
			var icon = new CitroSprite(posX, posY);
			if (!icon.loadGraphic(Paths.imagePath(iconKey)))
				icon.makeGraphic(32, 32, 0xFF55CCFF);
			icon.bottom = false;
			if (icon.width > 0) icon.scale.set(BOX_SIZE / icon.width, BOX_SIZE / icon.height);
			gridGroup.add(icon);

			var selector = new CitroAnimate(ceaPath, "Select");
			selector.looped = true;
			selector.x = posX; selector.y = posY;
			selector.bottom = false;
			selector.visible = false;
			fitTo(selector, BOX_SIZE);
			gridGroup.add(selector);
			selectors.push(selector);
		}
	}

	private function updateSelection()
	{
		for (i in 0...selectors.length)
			selectors[i].visible = (i == index);
		nameTxt.text = chars[index];
	}

	override public function update(delta:Int)
	{
		super.update(delta);
		if (confirmingSelection) return;

		if (HID.keyPressed(HIDKey.LEFT))
		{
			index--; if (index < 0) index = chars.length - 1;
			CitroG.sound.play(Paths.sound('scroll_sound'));
			updateSelection();
		}
		if (HID.keyPressed(HIDKey.RIGHT))
		{
			index++; if (index >= chars.length) index = 0;
			CitroG.sound.play(Paths.sound('scroll_sound'));
			updateSelection();
		}
		if (HID.keyPressed(HIDKey.A))
		{
			confirmingSelection = true;
			selectedCharacter = chars[index];
			selectedCharacterIndex = index;
			CitroG.sound.play(Paths.sound('confirm_sound'));
			CitroTimer.start(1.0, function()
			{
				CitroG.sound.stopMusic();
				GameState.switchState(new PlayState());
			}, 1);
		}
		if (HID.keyPressed(HIDKey.B))
		{
			CitroG.sound.play(Paths.sound('cancel_sound'));
			GameState.switchState(new SelectState());
		}
	}
}