package backend;

import sys.FileSystem;
import sys.io.File;

using StringTools;

class Paths {
	public static inline var BASE:String = 'fs:/vol/content/assets/';

	public static var SD_BASES:Array<String> = [
		'fs:/vol/external01/AliA-Game/assets/',
		'fs:/vol/external01/wiiu/apps/AliA-Game/assets/'
	];

	public static var EXTRA_BASES:Array<String> = [
		'fs:/vol/content/assets/images/',
		'fs:/vol/external01/AliA-Game/assets/images/'
	];

	static var AUDIO_EXTS:Array<String> = ['.ogg', '.mp3', '.wav'];

	public static function resolve(key:String):Null<String> {
		#if sys
		for (folder in ModManager.activePaths()) {
			final p:String = folder + key;
			if (FileSystem.exists(p)) return p;
		}
		final b:String = BASE + key;
		if (FileSystem.exists(b)) return b;
		for (base in EXTRA_BASES) {
			final p:String = base + key;
			if (FileSystem.exists(p)) return p;
		}
		for (base in SD_BASES) {
			final p:String = base + key;
			if (FileSystem.exists(p)) return p;
		}
		#end
		return null;
	}

	public static function getPath(key:String):String {
		final r:Null<String> = resolve(key);
		return r != null ? r : BASE + key;
	}

	public static function exists(key:String):Bool {
		return resolve(key) != null;
	}

	public static function image(key:String):String return getPath('images/' + key + '.png');
	public static function atlasXml(key:String):String return getPath('images/' + key + '.xml');
	public static function atlasPng(key:String):String return getPath('images/' + key + '.png');
	public static function sound(key:String):String return resolveAudio('sounds/' + key, '.ogg');
	public static function music(key:String):String return resolveAudio('music/' + key, '.ogg');
	public static function font(key:String):String return getPath('fonts/' + key);
	public static function json(key:String):String return getPath(key + '.json');

	static function resolveAudio(keyNoExt:String, fallbackExt:String):String {
		for (ext in AUDIO_EXTS) {
			final r = resolve(keyNoExt + ext);
			if (r != null) return r;
		}
		return BASE + keyNoExt + fallbackExt;
	}

	public static function roots():Array<String> {
		final r:Array<String> = ModManager.activePaths().copy();
		r.push(BASE);
		for (base in EXTRA_BASES) r.push(base);
		for (base in SD_BASES) r.push(base);
		return r;
	}

	public static function readDirectory(key:String):Array<String> {
		final out:Array<String> = [];
		#if sys
		for (root in roots()) {
			final d:String = root + key;
			if (FileSystem.exists(d) && FileSystem.isDirectory(d)) {
				for (f in FileSystem.readDirectory(d)) {
					if (out.indexOf(f) == -1) out.push(f);
				}
			}
		}
		#end
		return out;
	}

	public static function listFiles(key:String, ext:String):Array<String> {
		final out:Array<String> = [];
		final seen:Map<String, Bool> = new Map();
		#if sys
		for (root in roots()) {
			final d:String = root + key;
			if (!FileSystem.exists(d) || !FileSystem.isDirectory(d)) continue;
			for (f in FileSystem.readDirectory(d)) {
				if (!f.toLowerCase().endsWith(ext) || seen.exists(f)) continue;
				seen.set(f, true);
				out.push(d + '/' + f);
			}
		}
		#end
		return out;
	}
}
