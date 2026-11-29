#if !macro

import ellawy.*;
import bin.*;

// ==== Citro engine ====
import citro.CitroG;
import citro.CitroGame;
import citro.backend.CitroTimer;
import citro.backend.CitroColor;
import citro.object.CitroObject;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroGroup;
import citro.object.CitroAnimate;
import citro.object.CitroCamera;
import citro.object.CitroText;
import citro.state.CitroState;
import citro.state.CitroSubState;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import data.backend.Paths;
import data.backend.CoolUtil;
import data.backend.ClientPrefs;
import data.backend.GameState;
import data.backend.GameSubState;
import data.backend.Mods;
import data.controls.Controls;

#if ACHIEVEMENTS_ALLOWED
import data.backend.Achievements;
#end
#if sys
import sys.*;
import sys.io.*;
#end

using StringTools;
@:headerInclude("3ds.h")
#end