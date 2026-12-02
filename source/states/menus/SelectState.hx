package states.menus;

import citro.CitroG;
import citro.object.CitroText;
import citro.object.CitroSprite;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import data.backend.GameState;
import data.backend.Paths;
import states.PlayState;

class SelectState extends GameState
{
    private var selected:Int = 0;
    private var deleting:Bool = false;
    private var saveStatus:String = "";
    private var fontPath:String = "romfs:/assets/fonts/alafandy.bcfnt";

    private final saves:Array<String> = [
        'NO SAVE', 'NEW GAME 1', 'NEW GAME 2', 'NEW GAME 3', 'NEW GAME 4',
        'NEW GAME 5', 'NEW GAME 6', 'NEW GAME 7', 'NEW GAME 8', 'DELETE'
    ];

    private var t:CitroText;
    private var statusTxt:CitroText;

    public function new() super();

    override public function create()
    {
        super.create();

        if (CitroG.sound.currentMusic == null || !CitroG.sound.currentMusic.isPlaying)
            CitroG.sound.playMusic(Paths.music('menus/menu'), 1.0, true);

        // Fix: Use lowercase path and add to 'this' not CitroG.state
        var bg = new CitroSprite(0, 0);
        if (!bg.loadGraphic(Paths.imagePath('menus/background'))) {
            bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF101722);
        }
        bg.bottom = false;
        add(bg);

        var bg2 = new CitroSprite(0, 0);
        if (!bg2.loadGraphic(Paths.imagePath('menus/background'))) {
            bg2.makeGraphic(CitroG.BOTTOM_WIDTH, CitroG.HEIGHT, 0xFF101722);
        }
        bg2.bottom = true;
        add(bg2);

        t = new CitroText(0, 20, "");
        t.alignment = Align.CENTER;
        t.scale.set(0.45, 0.45);
        t.color = 0xFFFFFFFF;
        t.bottom = false;
        t.loadFont(fontPath);
        add(t);

        statusTxt = new CitroText(0, 200, "");
        statusTxt.alignment = Align.CENTER;
        statusTxt.scale.set(0.32, 0.32);
        statusTxt.color = 0xFFFFFFFF;
        statusTxt.bottom = false;
        statusTxt.loadFont(fontPath);
        add(statusTxt);

        refresh();
    }

    override public function update(delta:Int)
    {
        super.update(delta);

        if (HID.keyPressed(HIDKey.UP))
        {
            selected--; if (selected < 0) selected = saves.length - 1;
            CitroG.sound.play(Paths.sound('scroll_sound'));
            refresh();
        }
        if (HID.keyPressed(HIDKey.DOWN))
        {
            selected++; if (selected >= saves.length) selected = 0;
            CitroG.sound.play(Paths.sound('scroll_sound'));
            refresh();
        }
        if (HID.keyPressed(HIDKey.A)) openSelectedSave();
        if (HID.keyPressed(HIDKey.B))
        {
            CitroG.sound.play(Paths.sound('cancel_sound'));
            GameState.switchState(new MenuState());
        }
    }
    
    private function slotKey(slot:Int):String return 'slot$slot';

    private function getSlots():Dynamic
    {
        if (CitroG.save.data.slots == null) CitroG.save.data.slots = {};
        return CitroG.save.data.slots;
    }

    private function openSelectedSave()
    {
        CitroG.sound.play(Paths.sound('confirm_sound'));

        if (selected == 0)
        {
            PlayState.saveSlot = 0;
            PlayState.noSave = true;
            GameState.switchState(new CharacterState());
            return;
        }

        if (selected == saves.length - 1)
        {
            deleting = !deleting;
            saveStatus = deleting ? 'DELETE MODE: pick slot 1-8, press A' : 'Delete mode cancelled';
            refresh();
            return;
        }

        var slot = selected;
        var slots = getSlots();

        if (deleting)
        {
            Reflect.deleteField(slots, slotKey(slot));
            CitroG.save.flush();
            deleting = false;
            saveStatus = 'SAVE SLOT $slot deleted.';
            refresh();
            return;
        }

        Reflect.setField(slots, slotKey(slot), {
            character: CharacterState.selectedCharacter,
            characterIndex: CharacterState.selectedCharacterIndex,
            stage: PlayState.curStage,
            flashCount: 0,
            elapsedTime: 0.0
        });
        CitroG.save.flush();

        PlayState.saveSlot = slot;
        PlayState.noSave = false;
        GameState.switchState(new PlayState());
    }

    private function refresh()
    {
        var output = "SELECT SAVE\n\n";
        for (i in 0...saves.length)
            output += (i == selected ? "> " : "  ") + saves[i] + "\n";
        t.text = output;
        statusTxt.text = saveStatus;
    }
}