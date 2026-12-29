package citro.backend;

class CitroArrayUtil {
	public static function remove<T>(arr:Array<T>, value:T):Bool {
		var index = arr.indexOf(value);
		if (index >= 0) {
			arr.splice(index, 1);
			return true;
		}
		return false;
	}
	public static function contains<T>(arr:Array<T>, value:T):Bool {
		return arr.indexOf(value) >= 0;
	}
}















