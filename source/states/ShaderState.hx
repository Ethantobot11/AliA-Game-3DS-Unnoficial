package states;

import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroShaderSprite;
import citro.object.CitroText;
import data.backend.Paths;
import data.backend.GameState;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

class ShaderState extends GameState
{
    private var glitchIntensity:Float = 0.0;
    private var isGlitching:Bool = false;
    private var rightSprite:CitroShaderSprite;
    private var fontPath:String = "romfs:/assets/fonts/alafandy.bcfnt";
    private var statusTxt:CitroText;
    private var lHoldTimer:Float = 0;
    private var rHoldTimer:Float = 0;

    override public function create()
    {
        super.create();
        
        var leftSprite = new CitroSprite(40, 60);
        leftSprite.loadGraphic(Paths.imagePath('menus/Menus/play_button'));
        leftSprite.bottom = false;
        leftSprite.scale.set(0.25, 0.25);
        add(leftSprite);

        rightSprite = new CitroShaderSprite(200, 60, Paths.shader('glitch'));
        rightSprite.loadGraphic(Paths.imagePath('menus/Menus/play_button'));
        rightSprite.bottom = false;
        rightSprite.scale.set(0.25, 0.25);
        add(rightSprite);

        var title = new CitroText(0, 10, "3DS VERTEX SHADER TEST");
        title.alignment = Align.CENTER;
        title.scale.set(0.5, 0.5);
        title.bottom = false;
        title.loadFont(fontPath);
        add(title);

        statusTxt = new CitroText(0, 180, "GLITCH: OFF");
        statusTxt.alignment = Align.CENTER;
        statusTxt.scale.set(0.45, 0.45);
        statusTxt.bottom = false;
        statusTxt.color = 0xFF00FF00;
        statusTxt.loadFont(fontPath);
        add(statusTxt);

        var instructions = new CitroText(0, 210, "Hold L+R to Toggle | B to Exit");
        instructions.alignment = Align.CENTER;
        instructions.scale.set(0.35, 0.35);
        instructions.bottom = false;
        instructions.loadFont(fontPath);
        add(instructions);
    }

    override public function update(delta:Int)
    {
        super.update(delta);
        var dt:Float = delta / 1000.0;
        if (HID.keyHeld(HIDKey.L)) lHoldTimer += dt; else lHoldTimer = 0;
        if (HID.keyHeld(HIDKey.R)) rHoldTimer += dt; else rHoldTimer = 0;

        if (lHoldTimer >= 0.3 && rHoldTimer >= 0.3 && !isGlitching) {
            isGlitching = true;
            lHoldTimer = 0;
            rHoldTimer = 0;
        } else if (!HID.keyHeld(HIDKey.L) && !HID.keyHeld(HIDKey.R)) {
            isGlitching = false;
        }

        var targetIntensity:Float = isGlitching ? 0.15 : 0.0;
        glitchIntensity += (targetIntensity - glitchIntensity) * 0.1;

        if (rightSprite != null && rightSprite.shader != null && rightSprite.shader.isLoaded()) {
            rightSprite.setShaderParam("u_glitch", glitchIntensity);
        }

        if (statusTxt != null) {
            statusTxt.text = isGlitching ? "GLITCH: ON" : "GLITCH: OFF";
            statusTxt.color = isGlitching ? 0xFFFF0000 : 0xFF00FF00;
        }

        if (HID.keyPressed(HIDKey.B)) {
            GameState.switchState(new MenuState());
        }
    }
}