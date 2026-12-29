package flixel.input.gamepad;

class FlxGamepadButton {
	public var pressed:Bool = false;
	public var justPressed:Bool = false;
	public var justReleased:Bool = false;
}

class FlxGamepadInputID {
	public static var A:Int = 0;
	public static var B:Int = 1;
	public static var X:Int = 2;
	public static var Y:Int = 3;
	public static var LEFT_SHOULDER:Int = 4;
	public static var RIGHT_SHOULDER:Int = 5;
	public static var LEFT_TRIGGER:Int = 6;
	public static var RIGHT_TRIGGER:Int = 7;
	public static var BACK:Int = 8;
	public static var START:Int = 9;
	public static var LEFT_STICK:Int = 10;
	public static var RIGHT_STICK:Int = 11;
	public static var DPAD_UP:Int = 12;
	public static var DPAD_DOWN:Int = 13;
	public static var DPAD_LEFT:Int = 14;
	public static var DPAD_RIGHT:Int = 15;
}
