package data.backend;

import citro.backend.CitroColor;
import sys.io.File;
import sys.FileSystem;

class CoolUtil
{
	public static function coolTextFile(path:String):Array<String> {
		var daList:String = null;
		#if (cpp && !wiiu && !cafe)
		if (FileSystem.exists(path)) daList = File.getContent(path);
		#end
		return daList != null ? listFromString(daList) : [];
	}

	public static function colorFromString(rawColor:String):CitroColor {
		var color = rawColor.trim();
		if (color.startsWith('0x')) color = color.substring(2);
		if (!color.startsWith('#')) color = '#' + color;
		
		// Simple hex parser for CitroColor
		var num = Std.parseInt("0x" + color.substring(1));
		return num != null ? cast num : 0xFFFFFFFF;
	}

	public static function listFromString(string:String):Array<String> {
		var daList = string.trim().split('\n');
		for (i in 0...daList.length) daList[i] = daList[i].trim();
		return daList;
	}

	public static function showPopUp(message:String, title:String):Void
	{
		var err = new haxe3ds.applet.Error(haxe3ds.applet.Error.ErrorType.TEXT_WORD_WRAP);
		err.text = title + "\n\n" + message;
		err.display();
	}
}






















