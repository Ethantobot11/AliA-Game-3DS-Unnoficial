package data.debug;

#if sys
import sys.FileSystem;
import sys.io.File;
#end

class CrashHandler
{
	private static var traceBuffer:Array<String> = [];
	private static var maxBufferLines:Int = 500;

	public static function init():Void
	{
		var oldTrace = haxe.Log.trace;
		haxe.Log.trace = function(v:Dynamic, ?infos:haxe.PosInfos)
		{
			oldTrace(v, infos);
			var logMessage = '[TRACE] ${infos != null ? infos.fileName + ":" + infos.lineNumber : ""}: $v';
			addToBuffer(logMessage);
		};

		#if cpp
		untyped __global__.__hxcpp_set_critical_error_handler(onError);
		#end
	}

	private static function addToBuffer(text:String):Void
	{
		traceBuffer.push(text);
		if (traceBuffer.length > maxBufferLines)
			traceBuffer.shift();

		#if sys
		saveLogFile();
		#end
	}

	#if cpp
	private static function onError(message:Dynamic):Void
	{
		final log:Array<String> = [];
		if (message != null && message.length > 0)
			log.push(Std.string(message));

		log.push(haxe.CallStack.toString(haxe.CallStack.exceptionStack(true)));

		#if sys
		addToBuffer('\n--- CRITICAL ERROR ---\n' + log.join('\n'));
		#end
		
		#if sys
		Sys.exit(1);
		#end
	}
	#end

	#if sys
	private static function saveLogFile():Void
	{
		try
		{
			var logDir = 'logs';
			if (!FileSystem.exists(logDir))
				FileSystem.createDirectory(logDir);

			File.saveContent(logDir + '/Trace_Logs.txt', traceBuffer.join('\n'));
		}
		catch (e:Dynamic) { }
	}
	#end
}