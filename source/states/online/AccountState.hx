package states.online;

import citro.backend.CitroTimer;
import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.backend.CitroButton;
import citro.backend.CitroColor;
import citro.backend.CitroAxes;
import citro.backend.CitroEvent;
import citro.backend.CitroTextEvent;

import data.backend.GameState;
import states.online.OnlineState;
import states.options.OptionsState;

class AccountState extends GameState
{
    var usernameInput:TextInputField;
    var passwordInput:TextInputField;
    var activeInput:TextInputField;
    var statusText:CitroText;

    public function new()
    {
        super();
    }

    override public function create()
    {
        super.create();

        var bg:CitroSprite = new CitroSprite(0, 0).loadGraphic(Paths.image('menus/background'));
        add(bg);

        var titleText = new CitroText(0, 40, 0, "ACCOUNT", 32);
        titleText.screenCenter(CitroAxes.X);
        add(titleText);

        var inputWidth = 300;
        var centerX = (CitroG.width - inputWidth) / 2;

        usernameInput = new TextInputField(centerX - 5, 120, inputWidth, "Username or Email");
        add(usernameInput.display);

        passwordInput = new TextInputField(centerX - 5, 180, inputWidth, "Password");
        add(passwordInput.display);

        var loginBtn = new CitroButton(CitroG.width / 2 - 90, 240, "Login", onLogin);
        // loginBtn.setGraphicSize(Std.int(loginBtn.width * 1.2), Std.int(loginBtn.height * 1.3));
        loginBtn.updateHitbox();
        add(loginBtn);

        var registerBtn = new CitroButton(CitroG.width / 2 + 10, 240, "Register", onRegister);
        // registerBtn.setGraphicSize(Std.int(loginBtn.width * 1.2), Std.int(loginBtn.height * 1.3));
        registerBtn.updateHitbox();
        add(registerBtn);

        statusText = new CitroText(0, 360, CitroG.width, "", 16);
        statusText.alignment = CENTER;
        statusText.color = CitroColor.YELLOW;
        add(statusText);

        #if mobile
        addCustomDPad('NONE', 'BACK');
        addCustomDPadCam();
        #end

        #if (js || sys)
        citro.backend.CitroApplication.current.stage.addEventListener(CitroTextEvent.TEXT_INPUT, onTextInput);
        #end
    }

    function onLogin()
    {
        if (usernameInput.value.length == 0 || passwordInput.value.length == 0)
        {
            statusText.text = "Please fill in all fields.";
            statusText.color = CitroColor.RED;
            return;
        }

        statusText.text = "Logging in...";
        statusText.color = CitroColor.YELLOW;

        var payload = {
            identifier: usernameInput.value,
            password: passwordInput.value
        };

        sendPostRequest("https://alia-server.onrender.com/api/login", payload, onDataLoaded, onDataError);
    }

    function onRegister()
    {
        if (usernameInput.value.length == 0 || passwordInput.value.length == 0)
        {
            statusText.text = "Please fill in all fields.";
            statusText.color = CitroColor.RED;
            return;
        }

        statusText.text = "Registering...";
        statusText.color = CitroColor.YELLOW;

        var payload = {
            username: usernameInput.value,
            password: passwordInput.value,
            email: usernameInput.value + "@example.com",
            phone: ""
        };

        sendPostRequest("https://alia-server.onrender.com/api/register", payload, onDataLoaded, onDataError);
    }

    function onDataLoaded(data:Dynamic)
    {
        if (data.success)
        {
            var uname = data.username != null ? data.username : usernameInput.value;
            statusText.text = "Success! Welcome, " + uname;
            statusText.color = CitroColor.LIME;
            CitroG.save.data.loggedInUser = uname;
            CitroG.save.flush();
            new citro.backend.CitroTimer().start(1.5, function(tmr:citro.backend.CitroTimer) {
                CitroG.switchState(new OptionsState());
            });
        }
        else
        {
            statusText.text = data.error != null ? data.error : "Failed.";
            statusText.color = CitroColor.RED;
        }
    }

    function onDataError(reason:String)
    {
        statusText.text = "Network error: " + reason;
        statusText.color = CitroColor.RED;
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);

        if (CitroG.sound.music == null)
			      CitroG.sound.playMusic(Paths.music('menus/menu'));

        if (CitroG.mouse.justPressed)
        {
            if (usernameInput.display.overlapsPoint(CitroG.mouse.getPosition()))
                setActiveInput(usernameInput);
            else if (passwordInput.display.overlapsPoint(CitroG.mouse.getPosition()))
                setActiveInput(passwordInput);
            else
                setActiveInput(null);
        }

        handleTextControlKeys();

        if (controls.BACK) {
            CitroG.sound.play(Paths.sound('cancel_sound'));
            CitroG.switchState(new OptionsState());
        }
    }

    function setActiveInput(field:TextInputField):Void
    {
        if (activeInput != null)
            activeInput.unfocus();

        activeInput = field;

        if (activeInput != null)
            activeInput.focus();
    }

    function handleTextControlKeys():Void
    {
        if (activeInput == null)
            return;

        if (CitroG.keys.justPressed.BACKSPACE)
            activeInput.handleBackspace();

        if (CitroG.keys.justPressed.ENTER)
        {
            if (activeInput == passwordInput)
                onLogin();
        }

        if (CitroG.keys.justPressed.ESCAPE)
            setActiveInput(null);
    }

    #if (js || sys)
    function onTextInput(event:CitroTextEvent):Void
    {
        if (activeInput != null)
            activeInput.handleChar(event.text);
    }
    #end

    override public function destroy():Void
    {
        #if (js || sys)
        citro.backend.CitroApplication.current.stage.removeEventListener(CitroTextEvent.TEXT_INPUT, onTextInput);
        #end
        super.destroy();
    }

    function sendPostRequest(url:String, payload:Dynamic, onSuccess:Dynamic->Void, onError:String->Void)
    {
        var req = new haxe.Http(url);
        req.addHeader("Content-Type", "application/json");
        req.setPostData(haxe.Json.stringify(payload));
        req.onData = function(data:String) {
            try {
                var json = haxe.Json.parse(data);
                onSuccess(json);
            } catch(e:Dynamic) {
                onError("Invalid response");
            }
        };
        
        req.onError = function(error:String) {
            onError(error);
        };
        req.request(true);
    }
}
























