package data.backend;

import sys.FileSystem;
import sys.io.File;

import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroAnimate;
import citro.object.CitroAtlas;

using StringTools;

class Paths
{
    inline public static var SOUND_EXT:String = "cwav";
    inline public static var IMAGE_EXT:String = "t3x";
    inline public static var FONT_EXT:String = "bcfnt";
    inline public static var VIDEO_EXT:String = "t3x";

    inline public static var ROMFS_ROOT:String = "romfs:/assets/";
    inline public static var SD_ROOT:String = "sdmc:/Ali-A_Game/";

    static var dirCache:Map<String, Array<String>> = new Map();
    static var resolvedCache:Map<String, String> = new Map();
    
    public static function invalidateFileCache():Void
    {
        dirCache.clear();
        resolvedCache.clear();
    }

    static function listDir(dir:String):Array<String>
    {
        if (dirCache.exists(dir)) return dirCache.get(dir);
        var out:Array<String> = [];
        try
        {
            if (FileSystem.exists(dir) && FileSystem.isDirectory(dir))
                out = FileSystem.readDirectory(dir);
        }
        catch (e:Dynamic) {}
        dirCache.set(dir, out);
        return out;
    }

    static function findNode(dir:String, name:String):String
    {
        var lower = name.toLowerCase();
        for (entry in listDir(dir))
            if (entry.toLowerCase() == lower) return entry;
        return null;
    }

    static function join(a:String, b:String):String return a.endsWith("/") ? a + b : a + "/" + b;

    public static function findFile(path:String):Null<String>
    {
        if (path == null || path.length == 0) return null;
        path = path.replace("\\", "/");
        if (FileSystem.exists(path)) return path;
        if (resolvedCache.exists(path)) return resolvedCache.get(path);

        var root:String;
        var rest:String;
        var colon = path.indexOf(":/");
        if (colon != -1) { root = path.substr(0, colon + 2); rest = path.substr(colon + 2); }
        else if (path.startsWith("/")) { root = "/"; rest = path.substr(1); }
        else { root = "."; rest = path; }

        var current = root;
        for (part in rest.split("/"))
        {
            if (part == "" || part == ".") continue;
            var node = findNode(current, part);
            if (node == null)
            {
                resolvedCache.set(path, null);
                return null;
            }
            current = join(current, node);
        }

        resolvedCache.set(path, current);
        return current;
    }

    static public var currentLevel:String;
    static public function setCurrentLevel(name:String):Void currentLevel = name.toLowerCase();

    inline public static function getSharedPath(file:String = ''):String return ROMFS_ROOT + file;
    static public function getLibraryPath(file:String, library:String):String return getSharedPath('$library/$file');
    
    public static function getPath(file:String, ?library:String, ?modsAllowed:Bool = true):String
    {
        var rel = library != null ? '$library/$file' : file;

        if (modsAllowed)
        {
            var modded = modFolders(rel);
            if (modded != null) return modded;
        }

        var sd = findFile(SD_ROOT + 'assets/' + rel);
        if (sd != null) return sd;

        var rom = findFile(ROMFS_ROOT + rel);
        return rom != null ? rom : ROMFS_ROOT + rel;
    }

    inline static public function txt(key:String, ?library:String):String return getPath('$key.txt', library);
    inline static public function xml(key:String, ?library:String):String return getPath('$key.xml', library);
    inline static public function cea(key:String, ?library:String):String return getPath('$key.cea', library);
    inline static public function json(key:String, ?library:String):String return getPath('$key.json', library);
    inline static public function ellawy(key:String, ?library:String):String return getPath('scripts/$key.ellawy', library);
    inline static public function shader(key:String, ?library:String):String return getPath('shaders/$key.shbin', library);
    
    static public function imagePath(key:String, ?library:String):String return getPath('$key.$IMAGE_EXT', library);
    
    static public function image(key:String, ?library:String):CitroSprite
    {
        var sprite = new CitroSprite();
        var path = imagePath(key, library);
        if (!FileSystem.exists(path))
        {
            var alt = getPath('$key.$IMAGE_EXT', library);
            if (FileSystem.exists(alt)) path = alt;
        }
        track(path);
        if (!sprite.loadGraphic(path))
        {
            trace('[Paths] Missing image: $path');
            sprite.makeGraphic(32, 32, 0xFFFF00FF);
        }
        return sprite;
    }

    static public function characterImage(key:String):CitroSprite return image('characters/$key');
    
    static public function animate(key:String, defaultAnim:String = "", ?library:String):CitroAnimate
    {
        var path = getPath('$key.cea', library);
        if (!FileSystem.exists(path))
        {
            var alt = getPath('characters/$key.cea', library);
            if (FileSystem.exists(alt)) path = alt;
        }
        track(path);
        return new CitroAnimate(path, defaultAnim);
    }

    inline static public function getSparrowAtlas(key:String, defaultAnim:String = "", ?library:String):CitroAnimate return animate(key, defaultAnim, library);
    inline static public function getAtlas(key:String, defaultAnim:String = "", ?library:String):CitroAnimate return animate(key, defaultAnim, library);
    inline static public function getCharacterSparrowAtlas(key:String, defaultAnim:String = ""):CitroAnimate return animate('characters/$key', defaultAnim);
    
    static public function citroAtlas(key:String, ?library:String):CitroAtlas
    {
        return new CitroAtlas(key, getPath('images/$key.xml', library), getPath('images/$key.$IMAGE_EXT', library));
    }

    static public function sound(key:String, ?library:String):String
    {
        var path = getPath('music/sounds/$key.$SOUND_EXT', library);
        track(path);
        return path;
    }

    static public function music(key:String, ?library:String):String
    {
        var path = getPath('music/$key.$SOUND_EXT', library);
        track(path);
        return path;
    }

    inline static public function soundRandom(key:String, min:Int, max:Int, ?library:String):String
        return sound(key + (min + Std.random(max - min + 1)), library);

    inline static public function font(key:String):String return getPath('fonts/$key.$FONT_EXT');
    static public function video(key:String, ?library:String):String return getPath('videos/$key.$VIDEO_EXT', library);
    static public function videoFile(key:String, ?library:String):Null<String> return findFile(video(key, library));
    static public function videoSheet(key:String, index:Int, ?library:String):String return getPath('videos/${key}_$index.$VIDEO_EXT', library);

    static public function getTextFromFile(key:String, ?ignoreMods:Bool = false):Null<String>
    {
        var path = getPath(key, null, !ignoreMods);
        if (FileSystem.exists(path))
        {
            try { return File.getContent(path); } 
            catch (e:Dynamic) { trace('[Paths] Read failed: $path'); }
        }
        return null;
    }

    public static function fileExists(key:String, ?ignoreMods:Bool = false, ?library:String):Bool
        return FileSystem.exists(getPath(key, library, !ignoreMods));

    public static function readDirectory(directory:String):Array<String>
    {
        var real = findFile(directory);
        if (real == null) return [];
        try { return FileSystem.readDirectory(real); }
        catch (e:Dynamic) { return []; }
    }

    public static var dumpExclusions:Array<String> = ['music/themes/start_nice.$SOUND_EXT'];
    public static var localTrackedAssets:Array<String> = [];

    public static function excludeAsset(key:String):Void
    {
        if (!dumpExclusions.contains(key)) dumpExclusions.push(key);
    }

    static function track(key:String):Void
    {
        if (!localTrackedAssets.contains(key)) localTrackedAssets.push(key);
    }

    static function isExcluded(key:String):Bool
    {
        for (excl in dumpExclusions)
            if (key == excl || key.endsWith(excl)) return true;
        return false;
    }

    public static function clearUnusedMemory():Void
    {
        for (key in CitroG.caches.getKeys())
            if (!localTrackedAssets.contains(key) && !isExcluded(key))
                CitroG.caches.remove(key);
    }

    public static function clearStoredMemory():Void
    {
        CitroG.caches.clear();
        localTrackedAssets = [];
        invalidateFileCache();
    }

    inline static public function mods(key:String = ''):String return SD_ROOT + 'mods/' + key;

    inline static public function modsFont(key:String):Null<String> return modFolders('fonts/$key.$FONT_EXT');
    inline static public function modsJson(key:String):Null<String> return modFolders('$key.json');
    inline static public function modsVideo(key:String):Null<String> return modFolders('videos/$key.$VIDEO_EXT');
    inline static public function modsSounds(path:String, key:String):Null<String> return modFolders('$path/$key.$SOUND_EXT');
    inline static public function modsImages(key:String):Null<String> return modFolders('$key.$IMAGE_EXT');
    inline static public function modsXml(key:String):Null<String> return modFolders('$key.xml');
    inline static public function modsCharactersImage(key:String):Null<String> return modFolders('characters/$key.$IMAGE_EXT');
    inline static public function modsCharactersXml(key:String):Null<String> return modFolders('characters/$key.xml');
    inline static public function modsTxt(key:String):Null<String> return modFolders('$key.txt');
    inline static public function modsEllawy(key:String):Null<String> return modFolders('$key.ellawy');

    static public function modFolders(key:String):Null<String>
    {
        if (Mods.currentModDirectory != null && Mods.currentModDirectory.length > 0)
        {
            var found = findFile(mods(Mods.currentModDirectory + '/' + key));
            if (found != null) return found;
        }
        for (mod in Mods.getGlobalMods())
        {
            var found = findFile(mods(mod + '/' + key));
            if (found != null) return found;
        }
        return findFile(mods(key));
    }
}






















