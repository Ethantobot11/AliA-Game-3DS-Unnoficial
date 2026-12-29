package states.editors;

import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.backend.CitroColor;
import citro.backend.CitroMath;
import citro.backend.CitroRectangle;
import citro.backend.CitroUIBox;
import citro.backend.CitroUIButton;
import citro.backend.CitroTextEvent;
import citro.backend.CitroKeyboardEvent;
import citro.backend.CitroKeyboard;

#if sys
import sys.FileSystem;
import sys.io.File;
import citro.backend.CitroFileDialog;
import citro.backend.CitroFileDialogType;
import haxe.io.Bytes;
#end
using StringTools;

/**
 * Visual Ellawy workspace: file browser, open-file tabs, code canvas,
 * keyboard text input, completion hints and save controls.
 * This editor handles .ellawy only; it does not embed Lua or OpenFL CitroTextField.
 */
class ScriptEditorState extends GameState
{
    private var files:Array<String> = [];
    private var tabs:Array<String> = [];
    private var selectedFile:Int = -1;
    private var selectedTab:Int = -1;
    private var source:String = "";
    private var dirty:Bool = false;
    private var buffers:Map<String, String> = new Map();
    private var dirtyPaths:Map<String, Bool> = new Map();

    private var fileText:CitroText;
    private var tabText:CitroText;
    private var codeText:CitroText;
    private var status:CitroText;
    private var completion:CitroText;
    private var lineNumbers:CitroText;

    private var codeAreaRect:CitroRectangle;
    private var isFocused:Bool = false;

    #if sys
    private var rootPath:String = "";
    #end

    #if mobile
    public var manager:MobileInputManager;
    #end

    public function new():Void
    {
        super();
        #if mobile
        manager = new MobileInputManager();
        #end
    }

    override public function create():Void
    {
        super.create();
        CitroG.camera.bgColor = 0xFF101722;

        add(new CitroSprite().makeGraphic(CitroG.width, CitroG.height, 0xFF101722));
        add(new CitroSprite(0, 0).makeGraphic(CitroG.width, 48, 0xFF202D40));

        var heading = new CitroText(14, 13, CitroG.width - 28, "ELLAWY WORKSPACE     .ellawy", 20);
        heading.setFormat(null, 20, CitroColor.WHITE, LEFT);
        add(heading);

        var filePanelWidth = Std.int(CitroG.width * 0.28);
        add(new CitroUIBox(10, 60, filePanelWidth, CitroG.height - 126, "FILES"));
        add(new CitroUIBox(Std.int(CitroG.width * 0.30), 92, Std.int(CitroG.width * 0.69) - 10, CitroG.height - 158));

        fileText = new CitroText(20, 96, filePanelWidth - 22, "", 12);
        fileText.setFormat("_typewriter", 12, CitroColor.WHITE, LEFT);
        add(fileText);

        tabText = new CitroText(Std.int(CitroG.width * 0.30) + 8, 62, CitroG.width * 0.68, "No file open", 12);
        tabText.setFormat(null, 12, CitroColor.YELLOW, LEFT);
        add(tabText);

        lineNumbers = new CitroText(Std.int(CitroG.width * 0.30) + 12, 102, 38, "1", 12);
        lineNumbers.setFormat("_typewriter", 12, 0xFF6F829B, RIGHT);
        add(lineNumbers);

        var codeX = Std.int(CitroG.width * 0.30) + 58;
        var codeY = 102;
        var codeW = Std.int(CitroG.width * 0.66);
        var codeH = CitroG.height - 168;
        
        codeText = new CitroText(codeX, codeY, codeW, "", 14);
        codeText.setFormat("_typewriter", 14, 0xFFE5EDF7, LEFT);
        add(codeText);
        
        codeAreaRect = new CitroRectangle(codeX, codeY, codeW, codeH);

        completion = new CitroText(codeX, CitroG.height - 82, codeW, "", 12);
        completion.setFormat(null, 12, CitroColor.YELLOW, LEFT);
        add(completion);

        status = new CitroText(12, CitroG.height - 28, CitroG.width - 24, "Click code area to type | UP/DOWN files | ENTER open | CTRL+S save | N new script | ESC back", 12);
        status.setFormat(null, 12, 0xFF9EADC2, LEFT);
        add(status);

        #if sys
        rootPath = Paths.mods();
        #end
        scanFiles();
        refreshFiles();
        refreshCode();

        #if (js || sys)
        CitroG.stage.addEventListener(CitroTextEvent.TEXT_INPUT, onTextInput);
        CitroG.stage.addEventListener(CitroKeyboardEvent.KEY_DOWN, onKeyDown);
        #end

        addEditorButton(12, CitroG.height - 66, "OPEN", openWithDialog);
        addEditorButton(102, CitroG.height - 66, "SAVE", saveWithDialog);
        addEditorButton(192, CitroG.height - 66, "NEW", createScript);
        addEditorButton(282, CitroG.height - 66, "BACK", function() GameState.switchState(new EditorState()));

        #if mobile
        addCustomDPad("NONE", "BACK");
        addCustomDPadCam();
        #end
    }

    private function addEditorButton(x:Float, y:Float, label:String, callback:Void->Void):Void
    {
        var button = new CitroUIButton(x, y, 82, 28, label, callback);
        add(button);
    }

    private function scanFiles():Void
    {
        files = [];
        #if sys
        #if MODS_ALLOWED
        if (FileSystem.exists(rootPath))
            for (mod in FileSystem.readDirectory(rootPath))
            {
                var folder = haxe.io.Path.join([rootPath, mod]);
                var scripts = haxe.io.Path.join([folder, "scripts"]);
                if (FileSystem.isDirectory(folder) && FileSystem.exists(scripts)) scanDirectory(scripts);
            }
        #end
        var shared = Paths.getSharedPath() + "scripts/";
        if (FileSystem.exists(shared)) scanDirectory(shared);
        #end
        files.sort(Reflect.compare);
    }

    private function scanDirectory(dir:String):Void
    {
        #if sys
        try for (entry in FileSystem.readDirectory(dir))
        {
            var path = haxe.io.Path.join([dir, entry]);
            if (FileSystem.isDirectory(path)) scanDirectory(path);
            else if (entry.toLowerCase().endsWith(".ellawy") && !files.contains(path)) files.push(path);
        } catch (e:Dynamic) trace("[ScriptEditor] " + e);
        #end
    }

    private function refreshFiles():Void
    {
        var lines:Array<String> = [selectedFile == -1 ? "> + NEW SCRIPT" : "+ NEW SCRIPT"];
        for (i in 0...files.length)
        {
            var marker = (i == selectedFile) ? "> " : "  ";
            var name = files[i].split("/").pop();
            lines.push(marker + name);
        }
        fileText.text = lines.join("\n");
    }

    private function refreshCode():Void
    {
        if (selectedTab < 0 || selectedTab >= tabs.length)
        {
            codeText.text = "// Select or create an .ellawy file";
            lineNumbers.text = "1";
            tabText.text = "No file open";
            return;
        }
        var path = tabs[selectedTab];
        var tabNames:Array<String> = [];
        for (i in 0...tabs.length)
        {
            var label = tabs[i].split("/").pop();
            if (dirtyPaths.exists(tabs[i]) && dirtyPaths.get(tabs[i])) label += "*";
            tabNames.push(i == selectedTab ? "[" + label + "]" : label);
        }
        tabText.text = tabNames.join("   |   ");
        var shown = source;
        if (shown.length == 0) shown = "// Start writing Ellawy here";
        codeText.text = shown + (dirty && isFocused ? "▌" : "");
        var count = source.split("\n").length;
        var nums:Array<String> = [];
        for (i in 1...(count + 1)) nums.push(Std.string(i));
        lineNumbers.text = nums.join("\n");
        updateCompletion();
    }

    private function updateCompletion():Void
    {
        var last = source.substr(source.lastIndexOf("\n") + 1).trim();
        var hints:Array<String> = [];
        if ("function".startsWith(last.toLowerCase()) || last == "fun")
            hints = ["function name() { ... } end", "onCreate", "onUpdate", "onGame"];
        else if (last.endsWith("."))
            hints = ["PlayState", "CitroG", "Paths", "Mods"];
        else if (last.length > 0 && last.length < 12)
            hints = ["function", "if", "else", "while", "return", "end"];
        completion.text = hints.length > 0 ? "Suggestions: " + hints.join("   ") : "";
    }

    private function openFile(path:String):Void
    {
        #if sys
        if (!path.toLowerCase().endsWith(".ellawy")) return;
        try
        {
            if (!tabs.contains(path)) tabs.push(path);
            if (selectedTab >= 0 && selectedTab < tabs.length) { buffers.set(tabs[selectedTab], source); dirtyPaths.set(tabs[selectedTab], dirty); }
            selectedTab = tabs.indexOf(path);
            source = buffers.exists(path) ? buffers.get(path) : File.getContent(path);
            dirty = dirtyPaths.exists(path) && dirtyPaths.get(path);
            refreshCode();
            status.text = "Opened " + path;
            isFocused = true;
        }
        catch (e:Dynamic) status.text = "Open failed: " + Std.string(e);
        #end
    }

    private function saveFile():Void
    {
        #if sys
        if (selectedTab < 0 || selectedTab >= tabs.length) return;
        var path = tabs[selectedTab];
        if (!path.toLowerCase().endsWith(".ellawy")) return;
        try
        {
            File.saveContent(path, source);
            dirty = false;
            dirtyPaths.set(path, false);
            buffers.set(path, source);
            status.text = "Saved " + path;
            refreshCode();
        }
        catch (e:Dynamic) status.text = "Save failed: " + Std.string(e);
        #end
    }

    private function createScript():Void
    {
        #if sys
        #if MODS_ALLOWED
        var modFolder:String = null;
        if (FileSystem.exists(rootPath))
            for (entry in FileSystem.readDirectory(rootPath))
            {
                var candidate = haxe.io.Path.join([rootPath, entry]);
                if (FileSystem.isDirectory(candidate)) { modFolder = candidate; break; }
            }
        if (modFolder == null) { status.text = "Create a mod folder first."; return; }
        var dir = haxe.io.Path.join([modFolder, "scripts"]);
        if (!FileSystem.exists(dir)) FileSystem.createDirectory(dir);
        var path = haxe.io.Path.join([dir, "new_script.ellawy"]);
        var i = 1;
        while (FileSystem.exists(path)) { path = haxe.io.Path.join([dir, "new_script_" + i + ".ellawy"]); i++; }
        File.saveContent(path, "// Ellawy mod script\n\nfunction onGame()\n{\n}\nend\n");
        scanFiles();
        selectedFile = files.indexOf(path);
        refreshFiles();
        openFile(path);
        #else
        status.text = "Mod support is disabled.";
        #end
        #end
    }

    private function openWithDialog():Void
    {
        #if sys
        var dialog = new FileDialog();
        dialog.onOpen.add(function(bytes:Bytes) {
            var content = bytes.toString();
            var fileName = "imported_script.ellawy";
            
            var basePath = Paths.mods();
            if (!FileSystem.exists(basePath)) basePath = "scripts";
            var path = haxe.io.Path.join([basePath, "scripts", fileName]);
            
            var dir = haxe.io.Path.directory(path);
            if (!FileSystem.exists(dir)) FileSystem.createDirectory(dir);
            
            if (!tabs.contains(path)) tabs.push(path);
            selectedTab = tabs.indexOf(path);
            source = content;
            dirty = true;
            dirtyPaths.set(path, true);
            buffers.set(path, source);
            refreshCode();
            status.text = "Opened via system dialog. Ready to edit and save.";
            isFocused = true;
        });
        dialog.onCancel.add(function() {
            status.text = "Open cancelled.";
        });
        var filter = { description: "Ellawy Scripts", extension: "ellawy" };
        dialog.open(FileDialogType.OPEN, filter, "Open Ellawy Script");
        #end
    }

    private function saveWithDialog():Void
    {
        #if sys
        if (selectedTab < 0 || selectedTab >= tabs.length) 
        {
            status.text = "No file open to save.";
            return;
        }
        var currentPath = tabs[selectedTab];
        var defaultName = currentPath.split("/").pop();
        
        var dialog = new FileDialog();
        dialog.onSave.add(function(path:String) {
            if (path != null) {
                try {
                    File.saveContent(path, source);
                    dirty = false;
                    if (path != currentPath) {
                        tabs[selectedTab] = path;
                        dirtyPaths.remove(currentPath);
                        buffers.remove(currentPath);
                    }
                    dirtyPaths.set(path, false);
                    buffers.set(path, source);
                    
                    status.text = "Saved to: " + path;
                    refreshCode();
                } catch (e:Dynamic) {
                    status.text = "Save failed: " + Std.string(e);
                }
            } else {
                status.text = "Save cancelled.";
            }
        });
        dialog.onCancel.add(function() {
            status.text = "Save cancelled.";
        });
        var filter = { description: "Ellawy Scripts", extension: "ellawy" };
        dialog.save(Bytes.ofString(source), filter, defaultName, "Save Ellawy Script");
        #end
    }

    private function onTextInput(event:CitroTextEvent):Void
    {
        if (!isFocused || selectedTab < 0 || event.text == null) return;
        
        var text = event.text;
        for (i in 0...text.length)
        {
            var code = text.charCodeAt(i);
            if (code >= 32 || code == 10 || code == 13) source += text.charAt(i);
        }
        dirty = true;
        if (selectedTab >= 0) { buffers.set(tabs[selectedTab], source); dirtyPaths.set(tabs[selectedTab], true); }
        refreshCode();
    }

    private function onKeyDown(event:CitroKeyboardEvent):Void
    {
        // ONLY accept special editor keys if focused
        if (!isFocused) return; 
        
        if (event.ctrlKey && event.keyCode == Keyboard.S) { 
            event.preventDefault(); 
            saveFile(); 
            return; 
        }
        if (event.keyCode == Keyboard.ESCAPE) { 
            event.preventDefault(); 
            isFocused = false; 
            status.text = "Editor unfocused. Game controls and shortcuts are active.";
            return; 
        }
        if (selectedTab < 0) return;
        
        if (event.keyCode == Keyboard.BACKSPACE)
        {
            if (source.length > 0) source = source.substr(0, source.length - 1);
            dirty = true;
            buffers.set(tabs[selectedTab], source);
            dirtyPaths.set(tabs[selectedTab], true);
            refreshCode();
        }
        else if (event.keyCode == Keyboard.ENTER)
        {
            source += "\n";
            dirty = true;
            buffers.set(tabs[selectedTab], source);
            dirtyPaths.set(tabs[selectedTab], true);
            refreshCode();
        }
        else if (event.keyCode == Keyboard.TAB)
        {
            event.preventDefault();
            source += "    ";
            dirty = true;
            buffers.set(tabs[selectedTab], source);
            dirtyPaths.set(tabs[selectedTab], true);
            refreshCode();
        }
    }

    private function switchTab():Void
    {
        if (tabs.length < 2 || selectedTab < 0) return;
        buffers.set(tabs[selectedTab], source);
        dirtyPaths.set(tabs[selectedTab], dirty);
        selectedTab = (selectedTab + 1) % tabs.length;
        var path = tabs[selectedTab];
        source = buffers.exists(path) ? buffers.get(path) : "";
        dirty = dirtyPaths.exists(path) && dirtyPaths.get(path);
        refreshCode();
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);
        if (CitroG.mouse.justPressed)
        {
            if (codeAreaRect != null && codeAreaRect.contains(CitroG.mouse.x, CitroG.mouse.y))
            {
                isFocused = true;
                status.text = "Editor focused. Type to edit. Click outside or press ESC to unfocus.";
            }
            else
            {
                isFocused = false;
                status.text = "Editor unfocused. Game controls and shortcuts (like 'N') are active.";
            }
        }

        if (isFocused)
        {
            if (CitroG.keys.justPressed.ESCAPE)
            {
                isFocused = false;
                status.text = "Editor unfocused.";
            }
        }
        else
        {
            if (selectedTab < 0)
            {
                if (controls.GAME_UP_P && files.length > 0) { selectedFile = CitroMath.wrap(selectedFile - 1, -1, files.length - 1); refreshFiles(); }
                if (controls.GAME_DOWN_P && files.length > 0) { selectedFile = CitroMath.wrap(selectedFile + 1, -1, files.length - 1); refreshFiles(); }
                if (controls.ACCEPT)
                {
                    if (selectedFile < 0) createScript();
                    else if (files.length > 0) openFile(files[selectedFile]);
                }
            }
            if (CitroG.keys.justPressed.N) createScript();
            if (CitroG.keys.justPressed.F5) saveFile();
            if (CitroG.keys.justPressed.TAB && CitroG.keys.pressed.CONTROL) switchTab();
        }
    }

    override public function destroy():Void
    {
        #if (js || sys)
        CitroG.stage.removeEventListener(CitroTextEvent.TEXT_INPUT, onTextInput);
        CitroG.stage.removeEventListener(CitroKeyboardEvent.KEY_DOWN, onKeyDown);
        #end
        super.destroy();
    }
}























