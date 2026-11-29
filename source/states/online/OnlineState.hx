package states.online;

import citro.CitroG;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroText; 
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import data.backend.GameState;
import data.backend.Paths;
import states.MenuState;

@:headerInclude("3ds.h")
class OnlineState extends GameState
{
	static inline var LIST_START_Y:Int = 80;

	var currentTab:Int = 0;
	var tabModsBtn:CitroSprite;
	var tabMultiBtn:CitroSprite;

	var modsGroup:CitroGroup;
	var multiGroup:CitroGroup;
	var statusText:CitroText;
	var multiStatus:CitroText;

	public function new() super();

	override public function create()
	{
		super.create();

		if (CitroG.sound.currentMusic == null || !CitroG.sound.currentMusic.isPlaying)
			CitroG.sound.playMusic(Paths.music('menus/menu'), 1.0, true);

		var bg = new CitroSprite(0, 0);
		if (!bg.loadGraphic(Paths.imagePath('menus/background')))
			bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF101722);
		bg.bottom = false;
		add(bg);

		var titleText = new CitroText(0, 20, "ONLINE");
		titleText.alignment = Align.CENTER;
		titleText.scale.set(0.7, 0.7);
		titleText.color = 0xFFFFFFFF;
		titleText.bottom = false;
		add(titleText);

		tabModsBtn = new CitroSprite(20, 20);
		tabModsBtn.makeGraphic(130, 30, 0xFF30445B);
		tabModsBtn.bottom = true;
		add(tabModsBtn);

		var modsLabel = new CitroText(45, 26, "MODS");
		modsLabel.scale.set(0.45, 0.45);
		modsLabel.color = 0xFFFFFFFF;
		modsLabel.bottom = true;
		add(modsLabel);

		tabMultiBtn = new CitroSprite(170, 20);
		tabMultiBtn.makeGraphic(130, 30, 0xFF30445B);
		tabMultiBtn.bottom = true;
		add(tabMultiBtn);

		var multiLabel = new CitroText(180, 26, "MULTIPLAYER");
		multiLabel.scale.set(0.4, 0.4);
		multiLabel.color = 0xFFFFFFFF;
		multiLabel.bottom = true;
		add(multiLabel);

		var hint = new CitroText(0, 214, "L/R or TOUCH tabs   B Back");
		hint.alignment = Align.CENTER;
		hint.scale.set(0.35, 0.35);
		hint.color = 0xFF9EADC2;
		hint.bottom = true;
		add(hint);

		modsGroup = new CitroGroup();
		modsGroup.bottom = false;
		add(modsGroup);

		multiGroup = new CitroGroup();
		multiGroup.bottom = false;
		add(multiGroup);

		statusText = new CitroText(0, LIST_START_Y, "Mods tab ready");
		statusText.alignment = Align.CENTER;
		statusText.scale.set(0.5, 0.5);
		statusText.bottom = false;
		modsGroup.add(statusText);

		multiStatus = new CitroText(0, LIST_START_Y, "Not connected");
		multiStatus.alignment = Align.CENTER;
		multiStatus.scale.set(0.5, 0.5);
		multiStatus.color = 0xFFFF6060;
		multiStatus.bottom = false;
		multiGroup.add(multiStatus);

		switchTab(0);
	}

	private function setGroupVisible(group:CitroGroup, v:Bool):Void
	{
		group.visible = v;
		for (m in group.members)
		{
			if (m == null) continue;
			m.visible = v;
			m.exists = v;
		}
	}

	private function switchTab(tab:Int):Void
	{
		currentTab = tab;
		setGroupVisible(modsGroup, tab == 0);
		setGroupVisible(multiGroup, tab == 1);
		tabModsBtn.color = tab == 0 ? 0xFF35A6D8 : 0xFF30445B;
		tabMultiBtn.color = tab == 1 ? 0xFF35A6D8 : 0xFF30445B;
	}

	override public function update(delta:Int)
	{
		super.update(delta);

		if (HID.keyPressed(HIDKey.L)) switchTab(0);
		if (HID.keyPressed(HIDKey.R)) switchTab(1);

		if (HID.keyPressed(HIDKey.TOUCH))
		{
			var t = HID.touch;
			if (t.py < 60)
			{
				if (t.px >= 20 && t.px <= 150) switchTab(0);
				else if (t.px >= 170 && t.px <= 300) switchTab(1);
			}
		}

		if (HID.keyPressed(HIDKey.B))
		{
			CitroG.sound.play(Paths.sound('cancel_sound'));
			GameState.switchState(new MenuState());
		}
	}
}