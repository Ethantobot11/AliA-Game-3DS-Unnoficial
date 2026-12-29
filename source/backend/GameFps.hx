package backend;

import citro.object.CitroText;
import citro.CitroG;

class GameFps extends CitroText {
    private var times:Array<Float> = [];
    private var currentTime:Float = 0;
    public var currentFPS:Int = 0;

    public function new() {
        super(4, 2, "");
        scale.x = 0.5;
        scale.y = 0.5;
        bottom = false;
        color = 0xFF000000;
    }

    override public function update():Bool {
        var dt = CitroG.deltaTime > 0 ? CitroG.deltaTime : 16;
        currentTime += dt;
        times.push(currentTime);
        while (times.length > 0 && times[0] < currentTime - 1000) {
            times.shift();
        }
        currentFPS = times.length;

        if (ClientPrefs.data.showFPS) {
            text = "FPS: " + currentFPS;
            color = currentFPS <= 30 ? 0xFFFF0000 : 0xFF000000;
        } else {
            text = "";
        }
        return super.update();
    }
}























