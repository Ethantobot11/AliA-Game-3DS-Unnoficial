package mobile.controls;

import citro.backend.ICitroInput;

interface IMobileControls
{
	public var buttonLeft:TouchButton;
	public var buttonUp:TouchButton;
	public var buttonRight:TouchButton;
	public var buttonDown:TouchButton;
	
	public var buttonExtra:TouchButton;
	public var buttonExtra2:TouchButton;
	
	public var instance:MobileInputManager;
	public var onButtonDown:ICitroInput<TouchButton->Void>;
	public var onButtonUp:ICitroInput<TouchButton->Void>;
}























