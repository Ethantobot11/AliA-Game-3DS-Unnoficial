package states.online;

import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroGroup;
import citro.object.CitroGroup;
import citro.object.CitroText;
import citro.backend.CitroTextField;
import citro.backend.CitroButton;
import citro.backend.CitroColor;
import citro.backend.CitroAxes;

import states.online.mods.ModLoader;

import citro.backend.CitroTextEvent;
import citro.backend.CitroEvent;
import citro.backend.CitroKeyboardEvent;
import citro.backend.CitroEvent;
import citro.backend.CitroTextField;
import citro.backend.CitroTextFieldType;
import citro.backend.CitroTextFormat;

import states.online.Network;
import states.online.MultiPlayer;
import states.online.MultiPlayer.RemotePlayer;
import states.online.MultiPlayer.ConnectionState;
import states.online.mods.ModInstaller;
import states.online.mods.ModInstaller.InstallResult;

enum abstract OnlineTab(Int)
{
	var MODS = 0;
	var MULTIPLAYER = 1;
}

class TextInputField
{
	public var value:String = "";
	public var maxLength:Int = 24;
	public var active:Bool = false;
	public var display:CitroText;
	public var placeholder:String;
	public var onSubmit:String->Void;

	public function new(x:Float, y:Float, width:Int, placeholder:String)
	{
		this.placeholder = placeholder;
		display = new CitroText(x, y, width, "", 16);
		display.setFormat(null, 16, CitroColor.WHITE, CENTER);
		display.borderStyle = OUTLINE;
		display.borderColor = CitroColor.BLACK;
		display.borderSize = 2;
		refresh();
	}

	public function focus():Void
	{
		active = true;
		refresh();
	}

	public function unfocus():Void
	{
		active = false;
		refresh();
	}

	public function handleChar(char:String):Void
	{
		if (!active)
			return;

		if (value.length < maxLength && char.charCodeAt(0) >= 32)
		{
			value += char;
			refresh();
		}
	}

	public function handleBackspace():Void
	{
		if (!active || value.length == 0)
			return;

		value = value.substr(0, value.length - 1);
		refresh();
	}

	public function handleEnter():Void
	{
		if (!active)
			return;

		if (onSubmit != null)
			onSubmit(value);
	}

	public function clear():Void
	{
		value = "";
		refresh();
	}

	public function refreshFromNative():Void
	{
		refresh();
	}

	private function refresh():Void
	{
		var shown = value.length > 0 ? value : placeholder;
		if (placeholder == "Password" && value.length > 0) {
			shown = "";
			for (i in 0...value.length) shown += "*";
		}
		
		display.text = (active ? "> " : "  ") + shown + (active ? "_" : "");
		display.color = value.length > 0 ? CitroColor.WHITE : CitroColor.GRAY;
	}
}

class OnlineState extends GameState
{
	static inline var ENTRY_HEIGHT:Int = 60;
	static inline var LIST_START_Y:Int = 120;
	static inline var CHAT_LINES_MAX:Int = 8;

	var mods:Array<Dynamic> = [];
	var listGroup:CitroGroup;
	var statusText:CitroText;

	var scrollY:Float = 0;
	var maxScroll:Float = 0;

	var currentTab:OnlineTab = MODS;
	var tabModsBtn:CitroButton;
	var tabMultiBtn:CitroButton;

	var modsGroup:CitroGroup;
	var multiGroup:CitroGroup;

	var nameInput:TextInputField;
	var roomInput:TextInputField;
	var chatInput:TextInputField;
	var activeInput:TextInputField;
	var nativeTextInput:CitroTextField;

	var connectionStatusText:CitroText;
	var playerListText:CitroText;
	var chatLogText:CitroText;
	var chatLines:Array<String> = [];

	var connectBtn:CitroButton;
	var joinBtn:CitroButton;
	var disconnectBtn:CitroButton;
	var sendChatBtn:CitroButton;

	#if mobile
	public var manager:MobileInputManager;
	var lastTouchY:Float = 0;
	#end

	public function new():Void
	{
		super();
		#if mobile
		manager = new MobileInputManager();
		#end
	}

	override public function create()
	{
		super.create();

		var bg:CitroSprite = new CitroSprite(0, 0).loadGraphic(Paths.image('menus/background'));
		add(bg);

		if (MultiPlayer.instance == null)
			new MultiPlayer();

		var titleText = new CitroText(0, 20, 0, "ONLINE", 24);
		titleText.screenCenter(CitroAxes.X);
		add(titleText);

		tabModsBtn = new CitroButton(CitroG.width / 2 - 90, 55, "Mods", function() switchTab(MODS));
		tabMultiBtn = new CitroButton(CitroG.width / 2 + 10, 55, "Multiplayer", function() switchTab(MULTIPLAYER));
		add(tabModsBtn);
		add(tabMultiBtn);

		buildModsTab();
		buildMultiplayerTab();
		bindMultiplayerEvents();

		if (CitroG.sound.music == null)
			CitroG.sound.playMusic(Paths.music('menus/menu'));

		#if mobile
		addCustomDPad('NONE', 'BACK');
		addCustomDPadCam();
		#end

		#if (js || sys)
		citro.backend.CitroApplication.current.stage.addEventListener(CitroTextEvent.TEXT_INPUT, onTextInput);
		#end

		// A CitroText is only a visual label; it cannot request Android/iOS's
		// soft keyboard. Use a real OpenFL INPUT CitroTextField as the native editor.
		// It is nearly transparent but remains focusable by the platform.
		nativeTextInput = new CitroTextField();
		nativeTextInput.type = CitroTextFieldType.INPUT;
		nativeTextInput.defaultTextFormat = new TextFormat("_sans", 16, 0xFFFFFF);
		nativeTextInput.text = "";
		nativeTextInput.width = 280;
		nativeTextInput.height = 42;
		nativeTextInput.alpha = 0.015;
		nativeTextInput.background = false;
		nativeTextInput.border = false;
		nativeTextInput.multiline = false;
		nativeTextInput.visible = true;
		nativeTextInput.addEventListener(Event.CHANGE, onNativeTextChanged);
		nativeTextInput.addEventListener(CitroKeyboardEvent.KEY_DOWN, onNativeKeyDown);
		citro.backend.CitroApplication.current.addChild(nativeTextInput);
		nativeTextInput.visible = false;

		switchTab(MODS);
	}

	private function buildModsTab():Void
	{
		modsGroup = new CitroGroup();
		add(modsGroup);
	
		statusText = new CitroText(0, LIST_START_Y - 30, CitroG.width, "Loading mods...", 16);
		statusText.alignment = CENTER;
		modsGroup.add(statusText);
	
		listGroup = new CitroGroup();
		modsGroup.add(listGroup);
	
		loadModList();
	}

	private function buildMultiplayerTab():Void
	{
		multiGroup = new CitroGroup();
		add(multiGroup);

		connectionStatusText = new CitroText(0, LIST_START_Y - 30, CitroG.width, "Disconnected", 16);
		connectionStatusText.setFormat(null, 16, CitroColor.RED, CENTER);
		multiGroup.add(connectionStatusText);

		var inputWidth = 280;
		var centerX = (CitroG.width - inputWidth) / 2;

		nameInput = new TextInputField(centerX - 5, LIST_START_Y, inputWidth, "Player name");
		nameInput.value = MultiPlayer.instance.localPlayerName;
		multiGroup.add(nameInput.display);

		roomInput = new TextInputField(centerX - 5, LIST_START_Y + 35, inputWidth, "Room code");
		roomInput.onSubmit = function(code) attemptJoinRoom(code);
		multiGroup.add(roomInput.display);

		connectBtn = new CitroButton(CitroG.width / 2 - 130, LIST_START_Y + 75, "Connect", onConnectPressed);
		joinBtn = new CitroButton(CitroG.width / 2 - 40, LIST_START_Y + 75, "Join Room", onJoinPressed);
		disconnectBtn = new CitroButton(CitroG.width / 2 + 50, LIST_START_Y + 75, "Disconnect", onDisconnectPressed);
		multiGroup.add(connectBtn);
		multiGroup.add(joinBtn);
		multiGroup.add(disconnectBtn);

		playerListText = new CitroText(0, LIST_START_Y + 115, CitroG.width, "", 14);
		playerListText.setFormat(null, 14, CitroColor.WHITE, CENTER);
		multiGroup.add(playerListText);

		chatLogText = new CitroText(0, LIST_START_Y + 175, CitroG.width, "", 13);
		chatLogText.setFormat(null, 13, CitroColor.LIME, CENTER);
		multiGroup.add(chatLogText);

		chatInput = new TextInputField(centerX - 60, LIST_START_Y + 300, 260, "Type a message...");
		chatInput.onSubmit = function(message) sendChatMessage(message);
		multiGroup.add(chatInput.display);

		sendChatBtn = new CitroButton(centerX + 210, LIST_START_Y + 300, "Send", function() sendChatMessage(chatInput.value));
		multiGroup.add(sendChatBtn);

		refreshPlayerList();
	}

	private function bindMultiplayerEvents():Void
	{
		MultiPlayer.instance.on("connected", function(_) refreshConnectionStatus());
		MultiPlayer.instance.on("disconnected", function(_) refreshConnectionStatus());
		MultiPlayer.instance.on("connection_lost", function(_) refreshConnectionStatus());
		MultiPlayer.instance.on("reconnect_failed", function(_) refreshConnectionStatus());
		MultiPlayer.instance.on("room_state", function(_) refreshPlayerList());
		MultiPlayer.instance.on("player_joined", function(player:RemotePlayer)
		{
			pushChatLine('* ${player.name} joined');
			refreshPlayerList();
		});
		MultiPlayer.instance.on("player_left", function(player:RemotePlayer)
		{
			pushChatLine('* ${player.name} left');
			refreshPlayerList();
		});
		MultiPlayer.instance.on("chat", function(data:Dynamic)
		{
			pushChatLine('${data.name}: ${data.message}');
		});
		MultiPlayer.instance.on("error", function(data:Dynamic)
		{
			pushChatLine('! Error: ${data.message}');
		});
	}

	private function switchTab(tab:OnlineTab):Void
	{
		currentTab = tab;
		modsGroup.visible = (tab == MODS);
		multiGroup.visible = (tab == MULTIPLAYER);

		tabModsBtn.color = (tab == MODS) ? CitroColor.YELLOW : CitroColor.WHITE;
		tabMultiBtn.color = (tab == MULTIPLAYER) ? CitroColor.YELLOW : CitroColor.WHITE;
	}

	private function loadModList():Void
	{
		Network.fetchJson("https://alia-server.onrender.com/api/mods", onModsLoaded, onModsFailed);
	}

	private function onModsLoaded(data:Dynamic):Void
	{
		mods = data.mods;
		statusText.text = mods.length == 0 ? "No mods available" : "";
		renderList();
	}

	private function onModsFailed(reason:String):Void
	{
		statusText.text = "Failed to load mods list";
	}

	private function renderList():Void
	{
		listGroup.clear();
	
		var y = LIST_START_Y;
		for (mod in mods)
		{
			var nameText = new CitroText(0, y, CitroG.width, mod.name, 16);
			nameText.setFormat(null, 16, CitroColor.YELLOW, CENTER);
			listGroup.add(nameText);
	
			var authorName:String = mod.uploader != null ? mod.uploader : "Unknown";
			var likesCount:Int = mod.likes != null ? mod.likes : 0;
			var infoText = new CitroText(0, y + 20, CitroG.width, 'By: $authorName  |  ❤️ Likes: $likesCount', 12);
			infoText.setFormat(null, 12, CitroColor.WHITE, CENTER);
			listGroup.add(infoText);

			var descText = new CitroText(0, y + 38, CitroG.width, mod.description, 11);
			descText.setFormat(null, 11, CitroColor.GRAY, CENTER);
			listGroup.add(descText);
	
			var btn = new CitroButton(0, y + 56, "Download", null);
			btn.screenCenter(CitroAxes.X);
			
			var modId = mod.id;
			if (modId == null) {
				modId = mod.download_url.split("/").pop().split(".").shift();
			}

			var isAlreadyInstalled = false;
			for (loadedMod in ModLoader.getLoadedMods()) {
				if (loadedMod.id == modId) {
					isAlreadyInstalled = true;
					break;
				}
			}

			if (isAlreadyInstalled) {
				btn.text = "Installed";
			} else {
				btn.onUp.callback = function() downloadMod(mod, btn);
			}

			listGroup.add(btn);
	
			y += ENTRY_HEIGHT + 45;
		}
	
		maxScroll = Math.max(0, y - CitroG.height + 140);
		scrollY = 0;
		listGroup.y = 0;
	}

	private function downloadMod(mod:Dynamic, btn:CitroButton):Void
	{
		#if sys
		btn.onUp.callback = null;
		btn.text = "0%";

		var dir = getModsDirectory();
		var fileName = mod.download_url.split("/").pop();
		var savePath = dir + "/" + fileName;

		Network.downloadFile(mod.download_url, savePath,
			function(loaded, total)
			{
				btn.text = total > 0 ? Std.int(loaded / total * 100) + "%" : "...";
			},
			function(path)
			{
				handleInstall(path, mod, btn);
			},
			function(reason)
			{
				btn.text = "Failed";
				btn.onUp.callback = function() downloadMod(mod, btn);
			}
		);
		#else
		btn.text = "Unsupported";
		#end
	}

	#if sys
	private function handleInstall(zipPath:String, modData:Dynamic, btn:CitroButton):Void
	{
		var meta:states.online.mods.ModInstaller.ModMeta = {
			id: modData.id != null ? modData.id : modData.download_url.split("/").pop().split(".").shift(),
			name: modData.name,
			version: "1.0.0",
			author: modData.uploader != null ? modData.uploader : "Unknown",
			description: modData.description != null ? modData.description : ""
		};

		var result = states.online.mods.ModInstaller.install(zipPath, false, meta);

		switch (result)
		{
			case Success(m):
				ModLoader.loadAllMods();
				btn.text = "Installed";

			case AlreadyInstalled(m):
				ModLoader.loadAllMods();
				btn.onUp.callback = function()
				{
					var overwrite = states.online.mods.ModInstaller.install(zipPath, true, meta);
					switch (overwrite)
					{
						case Success(_):
							ModLoader.loadAllMods();
							btn.text = "Installed";
						case _:
							btn.text = "Failed";
					}
				};

			case InvalidZip(reason):
				btn.text = "Invalid ZIP";

			case MissingMeta:
				btn.text = "Missing mod.json";

			case Failed(reason):
				btn.text = "Install failed";
		}
	}

	private function getModsDirectory():String
	{
		return #if mobile StorageUtil.getStorageDirectory() + #end "mods";
	}
	#end

	private function onConnectPressed():Void
	{
		MultiPlayer.instance.connect("https://alia-server.onrender.com", 0, nameInput.value.length > 0 ? nameInput.value : "Player");
		refreshConnectionStatus();
	}

	private function onJoinPressed():Void
	{
		attemptJoinRoom(roomInput.value);
	}

	private function attemptJoinRoom(code:String):Void
	{
		if (code.length == 0 || !MultiPlayer.instance.isConnected())
			return;

		MultiPlayer.instance.joinRoom(code);
		pushChatLine('* Joining room $code...');
	}

	private function onDisconnectPressed():Void
	{
		MultiPlayer.instance.disconnect();
		refreshConnectionStatus();
		refreshPlayerList();
	}

	private function sendChatMessage(message:String):Void
	{
		if (message.length == 0 || !MultiPlayer.instance.isConnected())
			return;

		MultiPlayer.instance.sendChat(message);
		chatInput.clear();
	}

	private function pushChatLine(line:String):Void
	{
		chatLines.push(line);
		if (chatLines.length > CHAT_LINES_MAX)
			chatLines.shift();

		chatLogText.text = chatLines.join("\n");
	}

	private function refreshConnectionStatus():Void
	{
		var label:String;
		var color:CitroColor;

		switch (MultiPlayer.instance.state)
		{
			case CONNECTED:
				label = 'Connected as ${MultiPlayer.instance.localPlayerName}';
				color = CitroColor.LIME;
			case CONNECTING:
				label = "Connecting...";
				color = CitroColor.YELLOW;
			case RECONNECTING:
				label = "Reconnecting...";
				color = CitroColor.ORANGE;
			case DISCONNECTED:
				label = "Disconnected";
				color = CitroColor.RED;
		}

		connectionStatusText.text = label;
		connectionStatusText.color = color;
	}

	private function refreshPlayerList():Void
	{
		var lines:Array<String> = [];
		lines.push('You: ${MultiPlayer.instance.localPlayerName} (${MultiPlayer.instance.currentPing}ms)');

		for (player in MultiPlayer.instance.getPlayers())
			lines.push('${player.name} (${player.ping}ms)');

		playerListText.text = lines.join("\n");
	}

	override public function update(elapsed:Float)
	{
		super.update(elapsed);

		if (CitroG.sound.music == null)
			CitroG.sound.playMusic(Paths.music('menus/menu'));

		MultiPlayer.instance.update(elapsed);

		if (currentTab == MULTIPLAYER)
			refreshPlayerList();

		if (currentTab == MODS)
		{
			#if mobile
			handleScrollInput();
			#else
			if (CitroG.mouse.wheel != 0)
			{
				scrollY = clampScroll(scrollY - CitroG.mouse.wheel * 20);
				listGroup.y = -scrollY;
			}
			#end
		}

		handleInputFocus();
		handleTextControlKeys();

		if (controls.BACK)
		{
			MultiPlayer.instance.off("connected", null);
			GameState.switchState(new MenuState());
		}
	}

	private function handleInputFocus():Void
	{
		if (currentTab != MULTIPLAYER)
			return;

		var pressed:Bool = CitroG.mouse.justPressed;
		var pointerX:Float = CitroG.mouse.screenX;
		var pointerY:Float = CitroG.mouse.screenY;

		#if mobile
		var touch = CitroG.touches.getFirst();
		if (touch != null && touch.justPressed)
		{
			pressed = true;
			pointerX = touch.screenX;
			pointerY = touch.screenY;
		}
		#end

		if (!pressed) return;

		// These are HUD labels (screen-space), so test their screen rectangles
		// directly instead of CitroText.overlapsPoint(), which can use camera/world
		// coordinates and miss taps on scaled mobile displays.
		if (hitInput(nameInput, pointerX, pointerY))
			setActiveInput(nameInput);
		else if (hitInput(roomInput, pointerX, pointerY))
			setActiveInput(roomInput);
		else if (hitInput(chatInput, pointerX, pointerY))
			setActiveInput(chatInput);
		else if (activeInput != null)
			setActiveInput(null);
	}

	private function hitInput(field:TextInputField, x:Float, y:Float):Bool
	{
		if (field == null || field.display == null || !field.display.visible) return false;
		var bounds = field.display.getScreenBounds();
		return x >= bounds.x - 12 && x <= bounds.right + 12
			&& y >= bounds.y - 12 && y <= bounds.bottom + 12;
	}

	private function setActiveInput(field:TextInputField):Void
	{
		if (activeInput != null)
			activeInput.unfocus();

		activeInput = field;

		if (nativeTextInput != null)
		{
			nativeTextInput.visible = field != null;
			if (field == null)
			{
				if (citro.backend.CitroApplication.current.stage.focus == nativeTextInput)
					citro.backend.CitroApplication.current.stage.focus = null;
			}
			else
			{
				nativeTextInput.text = field.value;
				nativeTextInput.maxChars = field.maxLength;
				nativeTextInput.displayAsPassword = field.placeholder == "Password";
				nativeTextInput.x = field.display.x;
				nativeTextInput.y = field.display.y;
				nativeTextInput.width = Math.max(160, field.display.width);
				nativeTextInput.height = Math.max(36, field.display.height);
				field.focus();

				// Assigning stage.focus to a real INPUT CitroTextField triggers the
				// native soft keyboard on Android and iOS.
				citro.backend.CitroApplication.current.stage.focus = nativeTextInput;
				#if mobile
				// Explicitly request the platform keyboard; setting stage.focus
				// alone does not open it on every Android/iOS OpenFL target.
				nativeTextInput.requestSoftKeyboard();
				#end
			}
		}
		else if (activeInput != null)
			activeInput.focus();
	}

	private function onNativeTextChanged(event:CitroEvent):Void
	{
		if (activeInput == null || nativeTextInput == null) return;
		var text = nativeTextInput.text;
		if (text.length > activeInput.maxLength)
		{
			text = text.substr(0, activeInput.maxLength);
			nativeTextInput.text = text;
			nativeTextInput.setSelection(text.length, text.length);
		}
		activeInput.value = text;
		activeInput.refreshFromNative();
	}

	private function onNativeKeyDown(event:CitroKeyboardEvent):Void
	{
		if (activeInput == null) return;
		if (event.keyCode == 13)
		{
			activeInput.handleEnter();
			if (activeInput == chatInput) nativeTextInput.text = "";
		}
		if (event.keyCode == 27)
			setActiveInput(null);
	}

	private function handleTextControlKeys():Void
	{
		if (activeInput == null)
			return;

		if (CitroG.keys.justPressed.BACKSPACE)
			activeInput.handleBackspace();

		if (CitroG.keys.justPressed.ENTER)
			activeInput.handleEnter();

		if (CitroG.keys.justPressed.ESCAPE)
			setActiveInput(null);
	}

	#if (js || sys)
	private function onTextInput(event:CitroTextEvent):Void
	{
		if (activeInput != null)
			activeInput.handleChar(event.text);
	}
	#end

	#if mobile
	private function handleScrollInput():Void
	{
		var touch = CitroG.touches.getFirst();
		if (touch == null) return;

		if (touch.justPressed)
		{
			lastTouchY = touch.screenY;
		}
		else if (touch.pressed)
		{
			var delta = lastTouchY - touch.screenY;
			scrollY = clampScroll(scrollY + delta);
			listGroup.y = -scrollY;
			lastTouchY = touch.screenY;
		}
	}
	#end

	private function clampScroll(value:Float):Float
	{
		return Math.max(0, Math.min(maxScroll, value));
	}

	override public function destroy():Void
	{
		#if (js || sys)
		citro.backend.CitroApplication.current.stage.removeEventListener(CitroTextEvent.TEXT_INPUT, onTextInput);
		#end
		if (nativeTextInput != null)
		{
			nativeTextInput.removeEventListener(Event.CHANGE, onNativeTextChanged);
			nativeTextInput.removeEventListener(CitroKeyboardEvent.KEY_DOWN, onNativeKeyDown);
			if (nativeTextInput.parent != null) nativeTextInput.parent.removeChild(nativeTextInput);
			nativeTextInput = null;
		}
		super.destroy();
	}
}























