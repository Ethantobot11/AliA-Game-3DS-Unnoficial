package data.debug;

import citro.CitroG;
import citro.object.CitroText;

@:headerInclude("3ds.h")
@:headerInclude("3ds/os.h")
class FPSCounter extends CitroText
{
	public var currentFPS(default, null):Int = 0;
	public var memoryMegas(get, never):Float;
	public static var memoryPeak:Int = 0;

	public var engineVersion:String = '\nAli-A Game 3DS';

	private var times:Array<Float> = [];
	private var deltaTimeout:Float = 0;
	private var fontLoaded:Bool = false;

	public function new(x:Float = 10, y:Float = 3, color:Int = 0xFFFFFFFF)
	{
		super(x, y, "FPS: ");
		scale.set(0.5, 0.5);
		this.color = color;
		bottom = false;
	}

	override public function update():Bool
	{
		if (ClientPrefs.data.customFPSFont) {
			if (!fontLoaded) {
				fontLoaded = loadFont("romfs:/assets/fonts/alafandy.bcfnt");
			}
		}

		final now:Float = haxe.Timer.stamp() * 1000;
		times.push(now);
		while (times.length > 0 && times[0] < now - 1000) times.shift();

		var target:Int = CitroG.targetFps > 0 ? CitroG.targetFps : 60;
		currentFPS = times.length < target ? times.length : target;
		deltaTimeout += CitroG.deltaTime;
		if (deltaTimeout >= 250)
		{
			deltaTimeout = 0;
			updateText();
		}

		return super.update();
	}

	public dynamic function updateText():Void
	{
		var used:Int = untyped __cpp__("osGetMemRegionUsed(MEMREGION_APPLICATION)");
		if (used > memoryPeak) memoryPeak = used;

		text = 'FPS: $currentFPS'
			+ '\nRAM: ' + formatBytes(used)
			+ '  Peak: ' + formatBytes(memoryPeak)
			+ engineVersion;

		color = currentFPS < (CitroG.targetFps > 0 ? CitroG.targetFps : 60) * 0.5 ? 0xFFFF0000 : 0xFFFFFFFF;
	}

	inline function get_memoryMegas():Float
		return untyped __cpp__("osGetMemRegionUsed(MEMREGION_APPLICATION)");

	public inline function positionFPS(X:Float, Y:Float, ?scale:Float = 1):Void
	{
		x = X;
		y = Y;
		this.scale.set(scale, scale);
	}

	public static function formatBytes(bytes:Int):String
	{
		if (bytes > 1000000000) return Std.string(Math.round(bytes / 1000000000 * 100) / 100) + " GB";
		if (bytes > 1000000) return Std.string(Math.round(bytes / 1000000 * 100) / 100) + " MB";
		if (bytes > 1000) return Std.string(Math.round(bytes / 1000 * 100) / 100) + " KB";
		return bytes + " B";
	}
}






















