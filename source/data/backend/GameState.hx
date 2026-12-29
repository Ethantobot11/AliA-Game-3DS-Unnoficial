package data.backend;

import citro.backend.CitroUIState;
import citro.backend.CitroTransitionableState;
import citro.state.CitroState;
import citro.backend.CitroDestroyUtil;
import citro.object.CitroCamera;
import citro.CitroG;

class GameState extends CitroUIState
{
	public var controls(get, never):Controls;
	private function get_controls()
	{
		return data.controls.Controls.instance;
	}

	#if mobile
	public var touchPad:TouchPad;
	public var touchPadCam:CitroCamera;

	public var customDPad:CustomDPad;
	public var customDPadCam:CitroCamera;

	public var mobileControls:IMobileControls;
	public var mobileControlsCam:CitroCamera;

	public function addTouchPad(DPad:String, Action:String)
	{
		if (touchPad != null) return;

		touchPad = new TouchPad(DPad, Action);
		add(touchPad);
	}

	public function addTouchPadCamera(defaultDrawTarget:Bool = false):Void
	{
		if (touchPad == null || touchPadCam != null) return;

		touchPadCam = createOverlayCamera(defaultDrawTarget);
		touchPad.cameras = [touchPadCam];
	}

	public function addCustomDPad(DPad:String, Action:String):Void
	{
		if (customDPad != null) return;

		customDPad = new CustomDPad(DPad, Action);
		// customDPad.visible = true;
		add(customDPad);
	}

	public function addCustomDPadCam(defaultDrawTarget:Bool = false):Void
	{
		if (customDPad == null || customDPadCam != null) return;

		customDPadCam = createOverlayCamera(defaultDrawTarget);
		customDPad.cameras = [customDPadCam];
	}

	public function addMobileControls(defaultDrawTarget:Bool = false):Void
	{
		if (mobileControls != null) return;

		var isCustomDPad:Bool = false;

		switch (MobileData.mode)
		{
			case 0:
				mobileControls = new TouchPad('RIGHT_FULL', 'NONE');
			case 1:
				mobileControls = new TouchPad('LEFT_FULL', 'NONE');
			case 2:
				mobileControls = MobileData.getTouchPadCustom(new TouchPad('RIGHT_FULL', 'NONE'));
			case 3:
				mobileControls = new CustomDPad('EXITE', 'FULL');
				isCustomDPad = true;
			default:
				mobileControls = new TouchPad('RIGHT_FULL', 'NONE');
		}

		if (mobileControls == null || mobileControls.instance == null) return;

		if (!isCustomDPad)
		{
			mobileControls.instance = MobileData.setButtonsColors(mobileControls.instance);
		}

		mobileControlsCam = createOverlayCamera(defaultDrawTarget);

		mobileControls.instance.cameras = [mobileControlsCam];
		mobileControls.instance.visible = false;
		add(mobileControls.instance);
	}

	public function removeCustomDPad()
	{
		if (customDPad != null)
		{
			remove(customDPad);
			customDPad = CitroDestroyUtil.destroy(customDPad);
		}

		if (touchPadCam != null)
		{
			CitroCameras.remove(customDPadCam);
			customDPadCam = CitroDestroyUtil.destroy(customDPadCam);
		}
	}

	public function removeTouchPad()
	{
		if (touchPad != null)
		{
			remove(touchPad);
			touchPad = CitroDestroyUtil.destroy(touchPad);
		}

		if (touchPadCam != null)
		{
			CitroCameras.remove(touchPadCam);
			touchPadCam = CitroDestroyUtil.destroy(touchPadCam);
		}
	}

	public function removeMobileControls()
	{
		if (mobileControls != null)
		{
			remove(mobileControls.instance);
			mobileControls.instance = CitroDestroyUtil.destroy(mobileControls.instance);
			mobileControls = null;
		}

		if (mobileControlsCam != null)
		{
			CitroCameras.remove(mobileControlsCam);
			mobileControlsCam = CitroDestroyUtil.destroy(mobileControlsCam);
		}
	}

	private function createOverlayCamera(defaultDrawTarget:Bool):CitroCamera
	{
		var cam:CitroCamera = new CitroCamera();
		cam.bgColor.alpha = 0;
		CitroCameras.add(cam, defaultDrawTarget);
		return cam;
	}
	#end

	override function destroy()
	{
		#if mobile
		removeTouchPad();
		removeMobileControls();
		removeCustomDPad();
		#end
		super.destroy();
	}

	override function create()
	{
		var skip:Bool = CitroTransitionableState.skipNextTransOut;

		super.create();

		if (!skip)
		{
			openSubState(new CustomFadeTransition(0.6, true));
		}

		CitroTransitionableState.skipNextTransOut = false;
		timePassedOnState = 0;
	}

	public static var timePassedOnState:Float = 0;

	override function update(elapsed:Float)
	{
		timePassedOnState += elapsed;
		if(CitroG.save.data != null) CitroG.save.data.fullscreen = CitroG.fullscreen;
		super.update(elapsed);
	}

	public static function switchState(nextState:CitroState = null)
	{
		if (nextState == null) nextState = CitroG.state;

		if (nextState == CitroG.state)
		{
			resetState();
			return;
		}

		if (CitroTransitionableState.skipNextTransIn)
			CitroG.switchState(nextState);
		else
			startTransition(nextState);

		CitroTransitionableState.skipNextTransIn = false;
	}

	public static function resetState()
	{
		if (CitroTransitionableState.skipNextTransIn)
			CitroG.resetState();
		else
			startTransition();

		CitroTransitionableState.skipNextTransIn = false;
	}

	public static function startTransition(nextState:CitroState = null)
	{
		if (nextState == null) nextState = CitroG.state;

		CitroG.state.openSubState(new CustomFadeTransition(0.6, false));

		if (nextState == CitroG.state)
			CustomFadeTransition.finishCallback = function() CitroG.resetState();
		else
			CustomFadeTransition.finishCallback = function() CitroG.switchState(nextState);
	}

	public static function getState():GameState
	{
		return Std.downcast(CitroG.state, GameState);
	}
}























