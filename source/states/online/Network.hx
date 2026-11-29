package states.online;

import haxe.Json;
import sys.FileSystem;
import sys.io.File;

/**
 * Pure haxe.Http networking for 3DS.
 * NOTE: haxe.Http is BLOCKING on sys targets. Calls are synchronous with a
 * connection timeout; the game loop pauses briefly during requests.
 * HTTPS requires mbedtls to be linked into your hxcpp build; plain HTTP
 * works with just socInit.
 */
@:cppFileCode('
#include <3ds.h>
#include <malloc.h>
static u32* __socBuffer = NULL;
static bool __socReady = false;
')
class Network
{
	static inline var DEFAULT_TIMEOUT:Float = 15.0;
	static inline var DEFAULT_RETRIES:Int = 2;

	/** libctru socket service must be initialized before any sys socket usage. */
	public static function ensureSockets():Bool
	{
		untyped __cpp__('
			if (!__socReady) {
				__socBuffer = (u32*)memalign(0x1000, 0x100000);
				if (__socBuffer && socInit(__socBuffer, 0x100000) == 0) __socReady = true;
				else if (__socBuffer) { free(__socBuffer); __socBuffer = NULL; }
			}
		');
		return untyped __cpp__('__socReady');
	}

	public static function fetchJson(url:String, onSuccess:Dynamic->Void, onError:String->Void, retries:Int = DEFAULT_RETRIES):Void
	{
		if (!ensureSockets()) { onError("SOC service unavailable"); return; }

		var attempt:Int = 0;
		var lastError:String = "Unknown error";
		while (attempt <= retries)
		{
			var result:String = null;
			var error:String = null;
			var req = new haxe.Http(url);
			req.cnxTimeout = DEFAULT_TIMEOUT;
			req.onData = function(d:String) result = d;
			req.onError = function(e:String) error = e;
			try req.request(false) catch (e:Dynamic) error = Std.string(e);

			if (result != null)
			{
				try { onSuccess(Json.parse(result)); return; }
				catch (e:Dynamic) { onError("Failed to parse response: " + Std.string(e)); return; }
			}
			lastError = error != null ? error : "Request failed";
			attempt++;
		}
		onError(lastError);
	}

	public static function postJson(url:String, payload:Dynamic, onSuccess:Dynamic->Void, onError:String->Void):Void
	{
		if (!ensureSockets()) { onError("SOC service unavailable"); return; }

		var result:String = null;
		var error:String = null;
		var req = new haxe.Http(url);
		req.cnxTimeout = DEFAULT_TIMEOUT;
		req.addHeader("Content-Type", "application/json");
		req.setPostData(Json.stringify(payload));
		req.onData = function(d:String) result = d;
		req.onError = function(e:String) error = e;
		try req.request(true) catch (e:Dynamic) error = Std.string(e);

		if (result == null) { onError(error != null ? error : "Request failed"); return; }
		try
		{
			var response:Dynamic = Json.parse(result);
			if (Reflect.hasField(response, "error") && response.error != null) onError(Std.string(response.error));
			else onSuccess(response);
		}
		catch (e:Dynamic) onError("Invalid server response: " + Std.string(e));
	}

	public static function downloadFile(url:String, savePath:String, ?onProgress:Int->Int->Void, ?onComplete:String->Void, ?onError:String->Void):Void
	{
		if (!ensureSockets()) { if (onError != null) onError("SOC service unavailable"); return; }

		var dir = haxe.io.Path.directory(savePath);
		if (dir != "" && !FileSystem.exists(dir)) ensureDirectory(dir);

		var error:String = null;
		var req = new haxe.Http(url);
		req.cnxTimeout = DEFAULT_TIMEOUT;
		req.onBytes = function(bytes:haxe.io.Bytes)
		{
			try
			{
				File.saveBytes(savePath, bytes);
				if (onProgress != null) onProgress(bytes.length, bytes.length);
				if (onComplete != null) onComplete(savePath);
			}
			catch (e:Dynamic) if (onError != null) onError("Failed to save file: " + Std.string(e));
		};
		req.onError = function(e:String) error = e;
		try req.request(false) catch (e:Dynamic) error = Std.string(e);
		if (error != null && onError != null) onError("Download failed: " + error);
	}

	public static function isReachable(onResult:Bool->Void, testUrl:String = "http://github.com"):Void
	{
		fetchJson(testUrl, function(_) onResult(true), function(_) onResult(false), 0);
	}

	public static function ensureDirectory(path:String):Void
	{
		if (path == null || path.length == 0 || FileSystem.exists(path)) return;
		var parent = haxe.io.Path.directory(path);
		if (parent != null && parent.length > 0 && parent != path) ensureDirectory(parent);
		try FileSystem.createDirectory(path) catch (e:Dynamic) {}
	}
}