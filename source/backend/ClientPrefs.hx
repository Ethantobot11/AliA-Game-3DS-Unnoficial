package backend;

import citro.CitroG;
import citro.CitroSave;

public var data:Dynamic = {};

public function new() {}

public static function init():Void {
    try {
        if (CitroG.save.data != null) {
            data = CitroG.save.data;
        }
    } catch(e) {
        trace("Failed to load client prefs: " + e);
    }
}

public static function save():Void {
    try {
        CitroG.save.data = data;
        CitroG.save.flush();
    } catch(e) {
        trace("Failed to save client prefs: " + e);
    }
}

public static function getGameplaySetting(name:String, defaultValue:Dynamic):Dynamic {
    if (data != null && Reflect.hasField(data, name)) {
        return Reflect.field(data, name);
    }
    return defaultValue;
}























