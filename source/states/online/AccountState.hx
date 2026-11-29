package states.online;

import citro.CitroG;
import citro.backend.CitroTimer;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroText; 
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import haxe3ds.applet.SWKBD.SWKBDHandler;
import haxe3ds.applet.SWKBD.SWKBDType;
import haxe3ds.applet.SWKBD.SWKBDPasswordMode;
import haxe3ds.applet.SWKBD.SWKBDValidInputHandler;

import data.backend.GameState;
import data.controls.Controls;
import states.options.OptionsState;

@:headerInclude("3ds.h")
class AccountState extends GameState
{
	var controls(get, never):Controls;
	inline function get_controls() return Controls.instance;

	var username:String = "";
	var password:String = "";
	var activeField:Int = 0; // 0 = username, 1 = password

	var usernameBox:CitroSprite;
	var passwordBox:CitroSprite;
	var usernameText:CitroText;
	var passwordText:CitroText;
	var statusText:CitroText;
	var loginBtn:CitroSprite;
	var registerBtn:CitroSprite;
	var busy:Bool = false;

	public function new() super();

	override public function create()
	{
		super.create();
		Network.ensureSockets();

		if (CitroG.sound.currentMusic == null || !CitroG.sound.currentMusic.isPlaying)
			CitroG.sound.playMusic("romfs:/assets/music/menus/menu.cwav", 1.0, true);

		var bg = new CitroSprite(0, 0);
		bg.loadGraphic("romfs:/assets/images/menus/background.t3x");
		bg.bottom = false;
		add(bg);

		var title = new CitroText(0, 30, "ACCOUNT");
		title.alignment = Align.CENTER;
		title.scale.set(0.8, 0.8);
		title.color = 0xFFFFFFFF;
		title.bottom = false;
		add(title);

		statusText = new CitroText(0, 110, "Login or register for Ali-A Online");
		statusText.alignment = Align.CENTER;
		statusText.scale.set(0.45, 0.45);
		statusText.color = 0xFFFFFF00;
		statusText.bottom = false;
		add(statusText);

		var bottomBg = new CitroSprite(0, 0);
		bottomBg.makeGraphic(CitroG.BOTTOM_WIDTH, CitroG.HEIGHT, 0xFF101722);
		bottomBg.bottom = true;
		add(bottomBg);

		usernameBox = new CitroSprite(20, 30);
		usernameBox.makeGraphic(280, 32, 0xFF29445F);
		usernameBox.bottom = true;
		add(usernameBox);

		usernameText = new CitroText(28, 38, "");
		usernameText.scale.set(0.45, 0.45);
		usernameText.bottom = true;
		add(usernameText);

		passwordBox = new CitroSprite(20, 76);
		passwordBox.makeGraphic(280, 32, 0xFF172332);
		passwordBox.bottom = true;
		add(passwordBox);

		passwordText = new CitroText(28, 84, "");
		passwordText.scale.set(0.45, 0.45);
		passwordText.bottom = true;
		add(passwordText);

		loginBtn = new CitroSprite(20, 130);
		loginBtn.makeGraphic(135, 34, 0xFF30445B);
		loginBtn.bottom = true;
		add(loginBtn);
		var loginLabel = new CitroText(52, 138, "LOGIN");
		loginLabel.scale.set(0.5, 0.5);
		loginLabel.color = 0xFFFFFFFF;
		loginLabel.bottom = true;
		add(loginLabel);

		registerBtn = new CitroSprite(165, 130);
		registerBtn.makeGraphic(135, 34, 0xFF30445B);
		registerBtn.bottom = true;
		add(registerBtn);
		var registerLabel = new CitroText(185, 138, "REGISTER");
		registerLabel.scale.set(0.5, 0.5);
		registerLabel.color = 0xFFFFFFFF;
		registerLabel.bottom = true;
		add(registerLabel);

		var hint = new CitroText(8, 210, "A Edit field  X Login  Y Register  B Back");
		hint.scale.set(0.35, 0.35);
		hint.color = 0xFF9EADC2;
		hint.bottom = true;
		add(hint);

		refreshFields();
	}

	function refreshFields():Void
	{
		usernameBox.color = activeField == 0 ? 0xFF29445F : 0xFF172332;
		passwordBox.color = activeField == 1 ? 0xFF29445F : 0xFF172332;
		usernameText.text = username.length > 0 ? username : "Username or Email";
		usernameText.color = username.length > 0 ? 0xFFFFFFFF : 0xFF8795A5;
		var masked = "";
		for (i in 0...password.length) masked += "*";
		passwordText.text = password.length > 0 ? masked : "Password";
		passwordText.color = password.length > 0 ? 0xFFFFFFFF : 0xFF8795A5;
	}

	function openKeyboard():Void
	{
		var kbd = new SWKBDHandler(SWKBDType.NORMAL, 1, 64);
		kbd.hintText = activeField == 0 ? "Username or Email" : "Password";
		kbd.initialText = activeField == 0 ? username : password;
		kbd.predictiveInput = false;
		if (activeField == 1) kbd.passwordMode = SWKBDPasswordMode.HIDE;

		var result:String = kbd.display(); // Blocking: OS keyboard takes over until closed
		if (activeField == 0) username = result;
		else password = result;
		refreshFields();
	}

	function onLogin():Void
	{
		if (busy) return;
		if (username.length == 0 || password.length == 0)
		{
			statusText.text = "Please fill in all fields.";
			statusText.color = 0xFFFF4040;
			return;
		}
		busy = true;
		statusText.text = "Logging in...";
		statusText.color = 0xFFFFFF00;
		Network.postJson("https://alia-server.onrender.com/api/login",
			{identifier: username, password: password}, onDataLoaded, onDataError);
		busy = false;
	}

	function onRegister():Void
	{
		if (busy) return;
		if (username.length == 0 || password.length == 0)
		{
			statusText.text = "Please fill in all fields.";
			statusText.color = 0xFFFF4040;
			return;
		}
		busy = true;
		statusText.text = "Registering...";
		statusText.color = 0xFFFFFF00;
		Network.postJson("https://alia-server.onrender.com/api/register",
			{username: username, password: password, email: username + "@example.com", phone: ""}, onDataLoaded, onDataError);
		busy = false;
	}

	function onDataLoaded(data:Dynamic):Void
	{
		if (data.success == true)
		{
			var uname = data.username != null ? data.username : username;
			statusText.text = "Success! Welcome, " + uname;
			statusText.color = 0xFF00FF00;
			CitroG.save.data.loggedInUser = uname;
			CitroG.save.flush();
			CitroTimer.start(1.5, function() GameState.switchState(new OptionsState()), 1);
		}
		else
		{
			statusText.text = data.error != null ? Std.string(data.error) : "Failed.";
			statusText.color = 0xFFFF4040;
		}
	}

	function onDataError(reason:String):Void
	{
		statusText.text = "Network error: " + reason;
		statusText.color = 0xFFFF4040;
	}

	override public function update(delta:Int)
	{
		super.update(delta);
		if (busy) return;

		if (controls.UI_UP_P || controls.UI_DOWN_P)
		{
			activeField = activeField == 0 ? 1 : 0;
			refreshFields();
		}
		if (controls.ACCEPT) openKeyboard();
		if (HID.keyPressed(HIDKey.X)) onLogin();
		if (HID.keyPressed(HIDKey.Y)) onRegister();

		if (HID.keyPressed(HIDKey.TOUCH))
		{
			if (CitroG.isTouching(usernameBox)) { activeField = 0; refreshFields(); openKeyboard(); }
			else if (CitroG.isTouching(passwordBox)) { activeField = 1; refreshFields(); openKeyboard(); }
			else if (CitroG.isTouching(loginBtn)) onLogin();
			else if (CitroG.isTouching(registerBtn)) onRegister();
		}

		if (controls.BACK)
		{
			CitroG.sound.play("romfs:/assets/music/sounds/cancel_sound.cwav");
			GameState.switchState(new OptionsState());
		}
	}
}