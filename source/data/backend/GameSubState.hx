package data.backend;

import citro.state.CitroSubState;
import citro.object.CitroCamera;
import citro.backend.CitroDestroyUtil;
import citro.CitroG;

class GameSubState extends CitroSubState
{
	public static var instance:GameSubState;

	public function new()
	{
		instance = this;
        #if mobile
		controls.isInSubstate = true;
        #end
		super();
	}
	private var controls(get, never):Controls;

	inline function get_controls():Controls
		return data.controls.Controls.instance;

    #if mobile
	public var touchPad:TouchPad;
	public var touchPadCam:CitroCamera;
	
	public var customDPad:CustomDPad;
	public var customDPadCam:CitroCamera;
	
	public var mobileControls:IMobileControls;
	public var mobileControlsCam:CitroCamera;

	public function addTouchPad(DPad:String, Action:String)
	{
		touchPad = new TouchPad(DPad, Action);
		add(touchPad);
	}

	public function addTouchPadCamera(defaultDrawTarget:Bool = false):Void
	{
		if (touchPad != null)
		{
			touchPadCam = new CitroCamera();
			touchPadCam.bgColor.alpha = 0;
			CitroG.cameras.add(touchPadCam, defaultDrawTarget);
			touchPad.cameras = [touchPadCam];
		}
	}

	public function addCustomDPad(DPad:String, Action:String):Void
	{
		customDPad = new CustomDPad(DPad, Action);
		// customDPad.visible = true;
		add(customDPad);
	}

	public function addCustomDPadCam(defaultDrawTarget:Bool = false):Void
	{
		if (customDPad != null)
		{
			customDPadCam = new CitroCamera();
			customDPadCam.bgColor.alpha = 0;
			CitroG.cameras.add(customDPadCam, defaultDrawTarget);
			customDPad.cameras = [customDPadCam];
		}
	}

	public function removeCustomDPad()
	{
		if (customDPad != null)
		{
			remove(customDPad);
			customDPad = CitroDestroyUtil.destroy(customDPad);
		}

		if(customDPadCam != null)
		{
			CitroG.cameras.remove(customDPadCam);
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

		if(touchPadCam != null)
		{
			CitroG.cameras.remove(touchPadCam);
			touchPadCam = CitroDestroyUtil.destroy(touchPadCam);
		}
	}

	public function addMobileControls(defaultDrawTarget:Bool = false):Void
	{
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
				mobileControls = new mobile.controls.CustomDPad('EXITE', 'FULL');
				isCustomDPad = true;
		}

		if (!isCustomDPad && mobileControls != null && mobileControls.instance != null)
		{
			mobileControls.instance = MobileData.setButtonsColors(mobileControls.instance);
		}
	
		mobileControlsCam = new CitroCamera();
		mobileControlsCam.bgColor.alpha = 0;
		CitroG.cameras.add(mobileControlsCam, defaultDrawTarget);
	
		mobileControls.instance.cameras = [mobileControlsCam];
		mobileControls.instance.visible = false;
		add(mobileControls.instance);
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
			CitroG.cameras.remove(mobileControlsCam);
			mobileControlsCam = CitroDestroyUtil.destroy(mobileControlsCam);
		}
	}
    #end

	override function destroy()
	{
        #if mobile
		controls.isInSubstate = false;
		removeTouchPad();
		removeCustomDPad();
		removeMobileControls();
        #end
		
		super.destroy();
	}

	override function update(elapsed:Float)
	{

		super.update(elapsed);
	}
}























