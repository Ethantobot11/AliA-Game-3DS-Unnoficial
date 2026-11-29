package data.controls;

import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import cpp.UInt32;

@:headerInclude("3ds.h")
class Controls
{
	public static var instance:Controls;
	public var binds:Map<String, Array<UInt32>>;

	public function new()
	{
		binds = new Map();
		binds.set('ui_up', [HIDKey.UP, HIDKey.CPAD_UP]);
		binds.set('ui_down', [HIDKey.DOWN, HIDKey.CPAD_DOWN]);
		binds.set('ui_left', [HIDKey.LEFT, HIDKey.CPAD_LEFT]);
		binds.set('ui_right', [HIDKey.RIGHT, HIDKey.CPAD_RIGHT]);
		
		binds.set('game_up', [HIDKey.UP, HIDKey.CPAD_UP]);
		binds.set('game_down', [HIDKey.DOWN, HIDKey.CPAD_DOWN]);
		binds.set('game_left', [HIDKey.LEFT, HIDKey.CPAD_LEFT]);
		binds.set('game_right', [HIDKey.RIGHT, HIDKey.CPAD_RIGHT]);
		
		binds.set('accept', [HIDKey.A]);
		binds.set('back', [HIDKey.B]);
		binds.set('pause', [HIDKey.START, HIDKey.SELECT]);
	}

	public function justPressed(action:String):Bool
	{
		if (!binds.exists(action)) return false;
		for (key in binds.get(action))
			if (HID.keyPressed(key)) return true;
		return false;
	}

	public function pressed(action:String):Bool
	{
		if (!binds.exists(action)) return false;
		for (key in binds.get(action))
			if (HID.keyHeld(key)) return true;
		return false;
	}

	public function justReleased(action:String):Bool
	{
		if (!binds.exists(action)) return false;
		for (key in binds.get(action))
			if (HID.keyUp(key)) return true;
		return false;
	}

	public var GAME_UP(get, never):Bool; private function get_GAME_UP() return pressed('game_up');
	public var GAME_DOWN(get, never):Bool; private function get_GAME_DOWN() return pressed('game_down');
	public var GAME_LEFT(get, never):Bool; private function get_GAME_LEFT() return pressed('game_left');
	public var GAME_RIGHT(get, never):Bool; private function get_GAME_RIGHT() return pressed('game_right');
	public var UI_UP_P(get, never):Bool; private function get_UI_UP_P() return justPressed('ui_up');
	public var UI_DOWN_P(get, never):Bool; private function get_UI_DOWN_P() return justPressed('ui_down');
	public var UI_LEFT_P(get, never):Bool; private function get_UI_LEFT_P() return justPressed('ui_left');
	public var UI_RIGHT_P(get, never):Bool; private function get_UI_RIGHT_P() return justPressed('ui_right');
	public var GAME_UP_P(get, never):Bool; private function get_GAME_UP_P() return justPressed('game_up');
	public var GAME_DOWN_P(get, never):Bool; private function get_GAME_DOWN_P() return justPressed('game_down');
	public var GAME_LEFT_P(get, never):Bool; private function get_GAME_LEFT_P() return justPressed('game_left');
	public var GAME_RIGHT_P(get, never):Bool; private function get_GAME_RIGHT_P() return justPressed('game_right');
	public var ACCEPT(get, never):Bool; private function get_ACCEPT() return justPressed('accept');
	public var BACK(get, never):Bool; private function get_BACK() return justPressed('back');
	public var PAUSE(get, never):Bool; private function get_PAUSE() return justPressed('pause');
}