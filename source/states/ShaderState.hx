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

    override public function create()
    {
        super.create();
        var leftSprite = new CitroSprite(40, 60);
        leftSprite.loadGraphic(Paths.imagePath('menus/Menus/play_button'));
        leftSprite.bottom = false;
        add(leftSprite);

        rightSprite = new CitroShaderSprite(200, 60, Paths.shader('glitch'));
        rightSprite.loadGraphic(Paths.imagePath('menus/Menus/play_button'));
        rightSprite.bottom = false;
        add(rightSprite);

        var title = new CitroText(0, 10, "3DS VERTEX SHADER TEST");
        title.alignment = Align.CENTER;
        title.bottom = false;
        title.loadFont(fontPath);
        add(title);

        var statusTxt = new CitroText(0, 180, "GLITCH: OFF");
        statusTxt.alignment = Align.CENTER;
        statusTxt.bottom = false;
        statusTxt.color = 0xFF00FF00;
        statusTxt.loadFont(fontPath);
        add(statusTxt);

        var instructions = new CitroText(0, 210, "Press A to Toggle | B to Exit");
        instructions.alignment = Align.CENTER;
        instructions.bottom = false;
        instructions.loadFont(fontPath);
        add(instructions);
    }

    override public function update(delta:Int)
    {
        super.update(delta);
        if (HID.keyPressed(HIDKey.A)) {
            isGlitching = !isGlitching;
        }

        var targetIntensity:Float = isGlitching ? 0.15 : 0.0;
        glitchIntensity += (targetIntensity - glitchIntensity) * 0.1;

        if (rightSprite != null && rightSprite.shader != null && rightSprite.shader.isLoaded()) {
            rightSprite.setShaderParam("u_glitch", glitchIntensity);
        }

        if (HID.keyPressed(HIDKey.B)) {
            GameState.switchState(new MenuState());
        }
    }
}