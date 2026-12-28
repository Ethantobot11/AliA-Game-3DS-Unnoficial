package backend;

import g2x.G2Text;
import g2x.G2;
import backend.ClientPrefs;

class GameFps extends G2Text {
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
		var dt = G2.deltaTime > 0 ? G2.deltaTime : 16;
		currentTime += dt;
		times.push(currentTime);
		while (times.length > 0 && times[0] < currentTime - 1000) {
			times.shift();
		}
		currentFPS = times.length;
		if (currentFPS > ClientPrefs.data.framerate) currentFPS = ClientPrefs.data.framerate;

		if (ClientPrefs.data.showFPS) {
			text = "FPS: " + currentFPS;
			color = currentFPS <= 30 ? 0xFFFF0000 : 0xFF000000;
		} else {
			text = "";
		}
		return super.update();
	}
}
