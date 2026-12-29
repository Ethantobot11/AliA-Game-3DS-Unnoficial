package bin;

class BIN {
	public static var data:Dynamic = {};
	public static function getValue(key:String):Dynamic {
		return data[key];
	}
}

class BINValue {
	public var value:Dynamic;
	public function new(value:Dynamic) {
		this.value = value;
	}
}

class BINObject {
	public var data:Dynamic = {};
	public function new() {}
}
