package states;

import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroShaderSprite;
import citro.object.CitroText;
import data.backend.Paths;
import data.backend.GameState;

class ShaderState extends GameState
{
    private var time:Float = 0;

    override public function create()
    {
        super.create();
        var normalTop = new CitroSprite(10, 10);
        normalTop.loadGraphic(Paths.imagePath('menus/Menus/play_button'));
        normalTop.bottom = false;
        add(normalTop);

        var pixelSprite = new CitroShaderSprite(150, 10, Paths.shader('pixel.shbin'));
        pixelSprite.loadGraphic(Paths.imagePath('menus/Menus/play_button'));
        pixelSprite.bottom = false;
        pixelSprite.setShaderVec2("u_resolution", 400.0, 240.0); 
        pixelSprite.setShaderParam("u_pixel_size", 8.0);
        add(pixelSprite);

        var greySprite = new CitroShaderSprite(290, 10, Paths.shader('greyscale.shbin'));
        greySprite.loadGraphic(Paths.imagePath('menus/Menus/play_button'));
        greySprite.bottom = false;
        add(greySprite);

        var pibSprite = new CitroShaderSprite(10, 10, Paths.shader('pibbified.shbin'));
        pibSprite.loadGraphic(Paths.imagePath('menus/Menus/play_button'));
        pibSprite.bottom = true;
        pibSprite.setShaderParam("u_glitch", 1.0);
        add(pibSprite);

        var tvSprite = new CitroShaderSprite(120, 10, Paths.shader('oldtv.shbin'));
        tvSprite.loadGraphic(Paths.imagePath('menus/Menus/play_button'));
        tvSprite.bottom = true;
        add(tvSprite);

        var apocSprite = new CitroShaderSprite(230, 10, Paths.shader('apocalypse.shbin'));
        apocSprite.loadGraphic(Paths.imagePath('menus/Menus/play_button'));
        apocSprite.bottom = true;
        add(apocSprite);

        var txt = new CitroText(0, 200, "B to Exit");
        txt.alignment = Align.CENTER;
        txt.bottom = true;
        add(txt);
    }

    override public function update(delta:Int)
    {
        super.update(delta);
        
        time += delta / 1000.0;

        for (member in members) {
            if (Std.isOfType(member, CitroShaderSprite)) {
                var s:CitroShaderSprite = cast member;
                if (s.shader != null && s.shader.isLoaded()) {
                    s.setShaderParam("u_time", time);
                }
            }
        }

        if (HID.keyPressed(HIDKey.B)) {
            GameState.switchState(new MenuState());
        }
    }
}