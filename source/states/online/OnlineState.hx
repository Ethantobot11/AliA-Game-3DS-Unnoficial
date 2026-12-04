package states.online;

import citro.CitroG;
import citro.object.CitroGroup;
import citro.object.CitroSprite;
import citro.object.CitroText;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import haxe3ds.applet.SWKBD.SWKBDHandler;
import haxe3ds.applet.SWKBD.SWKBDType;
import data.backend.GameState;
import data.backend.Paths;
import states.MenuState;
import states.online.mods.ModLoader;
import states.online.mods.ModInstaller;

class OnlineState extends GameState
{
    private var currentTab:Int = 0;
    private var fontPath:String = "romfs:/assets/fonts/alafandy.bcfnt";
    private var tabModsBtn:CitroSprite;
    private var tabMultiBtn:CitroSprite;
    private var listText:CitroText;
    private var statusText:CitroText;
    private var roomCodeText:CitroText;
    private var mods:Array<Dynamic> = [];
    private var selectedMod:Int = 0;
    private var roomCode:String = "";
    private var playerName:String = "Player";

    override public function create()
    {
        super.create();
        
        if (CitroG.sound.currentMusic == null || !CitroG.sound.currentMusic.isPlaying)
            CitroG.sound.playMusic(Paths.music('menus/menu'), 1.0, true);

        var bg = Paths.image('menus/background');
		bg.bottom = false;
		add(bg);

		var bgBottom = Paths.image('menus/background');
		bgBottom.bottom = true;
		if (bgBottom.width > 0) {
			bgBottom.scale.set(CitroG.BOTTOM_WIDTH / bgBottom.width, CitroG.HEIGHT / bgBottom.height);
		}
		add(bgBottom);

        var title = new CitroText(0, 10, "ONLINE");
        title.alignment = Align.CENTER;
        title.scale.set(0.6, 0.6);
        title.color = 0xFFFFFFFF;
        title.bottom = false;
        title.loadFont(fontPath);
        add(title);

        tabModsBtn = new CitroSprite(20, 40);
        tabModsBtn.makeGraphic(170, 30, 0xFF30445B);
        tabModsBtn.bottom = false;
        add(tabModsBtn);
        var modsLabel = new CitroText(60, 46, "MODS");
        modsLabel.scale.set(0.45, 0.45);
        modsLabel.color = 0xFFFFFFFF;
        modsLabel.bottom = false;
        modsLabel.loadFont(fontPath);
        add(modsLabel);

        tabMultiBtn = new CitroSprite(210, 40);
        tabMultiBtn.makeGraphic(170, 30, 0xFF30445B);
        tabMultiBtn.bottom = false;
        add(tabMultiBtn);
        var multiLabel = new CitroText(230, 46, "MULTIPLAYER");
        multiLabel.scale.set(0.45, 0.45);
        multiLabel.color = 0xFFFFFFFF;
        multiLabel.bottom = false;
        multiLabel.loadFont(fontPath);
        add(multiLabel);

        listText = new CitroText(10, 20, "");
        listText.scale.set(0.4, 0.4);
        listText.color = 0xFFFFFFFF;
        listText.bottom = true;
        listText.loadFont(fontPath);
        add(listText);

        statusText = new CitroText(10, 200, "");
        statusText.scale.set(0.35, 0.35);
        statusText.color = 0xFFAAAAAA;
        statusText.bottom = true;
        statusText.loadFont(fontPath);
        add(statusText);

        roomCodeText = new CitroText(10, 180, "Room: NONE");
        roomCodeText.scale.set(0.4, 0.4);
        roomCodeText.color = 0xFFFFFF00;
        roomCodeText.bottom = false;
        roomCodeText.loadFont(fontPath);
        add(roomCodeText);

        switchTab(0);
        loadMods();
    }

    private function switchTab(tab:Int):Void
    {
        currentTab = tab;
        tabModsBtn.color = tab == 0 ? 0xFF35A6D8 : 0xFF30445B;
        tabMultiBtn.color = tab == 1 ? 0xFF35A6D8 : 0xFF30445B;
        refreshList();
    }

    private function loadMods():Void
    {
        statusText.text = "Loading mods from server...";
        Network.fetchJson("http://alia-server.onrender.com/api/mods", 
            function(data:Dynamic) {
                mods = data.mods;
                statusText.text = "Mods loaded: " + mods.length;
                refreshList();
            },
            function(err:String) {
                statusText.text = "Failed to load mods: " + err;
            }
        );
    }

    private function refreshList():Void
    {
        if (currentTab == 0)
        {
            var output = "AVAILABLE MODS:\n\n";
            if (mods.length == 0) output += "None found.\n";
            for (i in 0...mods.length)
            {
                var mark = i == selectedMod ? "> " : "  ";
                output += mark + mods[i].name + "\n";
            }
            listText.text = output;
            statusText.text = "A: Download  B: Back  L/R: Switch Tab";
        }
        else
        {
            var output = "MULTIPLAYER\n\n";
            output += "Player: " + playerName + "\n";
            output += "Room: " + (roomCode.length > 0 ? roomCode : "NONE") + "\n\n";
            output += "A: Join Room\n";
            output += "Y: Enter Room Code\n";
            output += "X: Connect to Server";
            listText.text = output;
            statusText.text = "B: Back  L/R: Switch Tab";
        }
    }

    private function openKeyboard(?defaultText:String = ""):String
    {
        var kbd = new SWKBDHandler(SWKBDType.NORMAL, 1, 32);
        kbd.hintText = "Enter text";
        kbd.initialText = defaultText;
        return kbd.display();
    }

    override public function update(delta:Int)
    {
        super.update(delta);
        if (HID.keyPressed(HIDKey.L)) switchTab(0);
        if (HID.keyPressed(HIDKey.R)) switchTab(1);

        if (currentTab == 0)
        {
            if (HID.keyPressed(HIDKey.UP)) { selectedMod--; if (selectedMod < 0) selectedMod = mods.length - 1; refreshList(); }
            if (HID.keyPressed(HIDKey.DOWN)) { selectedMod++; if (selectedMod >= mods.length) selectedMod = 0; refreshList(); }
            
                        if (HID.keyPressed(HIDKey.A) && mods.length > 0)
            {
                var mod = mods[selectedMod];
                statusText.text = "Downloading " + mod.name + "...";
                Network.downloadFile(
                    mod.download_url, 
                    "sdmc:/Ali-A_Game/mods/" + mod.id + ".zip",
                    function(loaded:Int, total:Int) {
                        if (total > 0) {
                            var percent = Std.int(loaded / total * 100);
                            statusText.text = "Downloading... " + percent + "%";
                        }
                    },
                    
                    function(path:String) {
                        statusText.text = "Installing...";
                        var meta:states.online.mods.ModInstaller.ModMeta = {
                            id: mod.id != null ? mod.id : "mod_" + selectedMod,
                            name: mod.name,
                            version: "1.0.0",
                            author: mod.uploader != null ? mod.uploader : "Unknown",
                            description: mod.description != null ? mod.description : ""
                        };

                        var result = ModInstaller.install(path, false, meta);
                        
                        switch (result) {
                            case Success(m):
                                statusText.text = "Installed: " + m.name;
                                ModLoader.loadAllMods();
                            case AlreadyInstalled(m):
                                statusText.text = "Already installed: " + m.name;
                            case InvalidZip(r):
                                statusText.text = "Invalid ZIP file";
                            case MissingMeta:
                                statusText.text = "Missing mod.json in ZIP";
                            case Failed(r):
                                statusText.text = "Install failed: " + r;
                        }
                    },
                    
                    function(reason:String) {
                        statusText.text = "Download failed: " + reason;
                    }
                );
            }
        }
        else
        {
            if (HID.keyPressed(HIDKey.A))
            {
                if (roomCode.length > 0 && MultiPlayer.instance.isConnected())
                {
                    MultiPlayer.instance.joinRoom(roomCode);
                    statusText.text = "Joining room " + roomCode + "...";
                }
                else statusText.text = "Connect to server first!";
            }
            if (HID.keyPressed(HIDKey.Y))
            {
                roomCode = openKeyboard(roomCode);
                roomCodeText.text = "Room: " + roomCode;
                refreshList();
            }
            if (HID.keyPressed(HIDKey.X))
            {
                if (MultiPlayer.instance == null) new MultiPlayer();
                MultiPlayer.instance.connect("http://alia-server.onrender.com", 0, playerName);
                statusText.text = "Connecting...";
            }
        }

        if (HID.keyPressed(HIDKey.B))
        {
            CitroG.sound.play(Paths.sound('cancel_sound'));
            GameState.switchState(new MenuState());
        }
    }
}