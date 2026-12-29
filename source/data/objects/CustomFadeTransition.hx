package data.objects;

import citro.backend.CitroColor;
import citro.CitroG;
import citro.backend.CitroGradient;
import citro.state.CitroSubState;
import citro.object.CitroSprite;

class CustomFadeTransition extends CitroSubState {
	public static var finishCallback:Void->Void;
	var isTransIn:Bool = false;
	var transBlack:CitroSprite;
	var transGradient:CitroSprite;

	var duration:Float;
	public function new(duration:Float, isTransIn:Bool)
	{
		this.duration = duration;
		this.isTransIn = isTransIn;
		super();
	}

	override function create()
	{
		cameras = [CitroG.cameras.list[CitroG.cameras.list.length-1]];
		var width:Int = Std.int(CitroG.width / Math.max(camera.zoom, 0.001));
		var height:Int = Std.int(CitroG.height / Math.max(camera.zoom, 0.001));
		transGradient = CitroGradient.createGradientCitroSprite(1, height, (isTransIn ? [0x0, CitroColor.BLACK] : [CitroColor.BLACK, 0x0]));
		transGradient.scale.x = width;
		transGradient.updateHitbox();
		transGradient.scrollFactor.set();
		transGradient.screenCenter(X);
		add(transGradient);

		transBlack = new CitroSprite().makeGraphic(1, 1, CitroColor.BLACK);
		transBlack.scale.set(width, height + 400);
		transBlack.updateHitbox();
		transBlack.scrollFactor.set();
		transBlack.screenCenter(X);
		add(transBlack);

		if(isTransIn)
			transGradient.y = transBlack.y - transBlack.height;
		else
			transGradient.y = -transGradient.height;

		super.create();
	}

	override function update(elapsed:Float) {
		super.update(elapsed);

		final height:Float = CitroG.height * Math.max(camera.zoom, 0.001);
		final targetPos:Float = transGradient.height + 50 * Math.max(camera.zoom, 0.001);
		if(duration > 0)
			transGradient.y += (height + targetPos) * elapsed / duration;
		else
			transGradient.y = (targetPos) * elapsed;

		if(isTransIn)
			transBlack.y = transGradient.y + transGradient.height;
		else
			transBlack.y = transGradient.y - transBlack.height;

		if(transGradient.y >= targetPos)
		{
			close();
			if(finishCallback != null) finishCallback();
			finishCallback = null;
		}
	}
}
























