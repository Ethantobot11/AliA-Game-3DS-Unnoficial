#if !macro
#if DISCORD_ALLOWED
import data.debug.DiscordRPC;
#end

#if ELLAWY_ALLOWED
import citro.backend.*;
import scripts.*;
#end

#if ACHIEVEMENTS_ALLOWED
import data.backend.Achievements;
#end

#if mobile
import mobile.StorageUtil;
import mobile.TouchUtil;

import mobile.controls.MobileControls;
import mobile.controls.IMobileControls;
import mobile.controls.TouchPad;
import mobile.controls.TouchButton;
import mobile.controls.CustomDPad;

import mobile.data.MobileInputID;
import mobile.data.MobileData;
import mobile.data.MobileInputManager;
#end

#if sys
import data.debug.io.AFile as File;
import data.debug.io.AFileSystem as FileSystem;
#end
  
#if android
import android.content.Context as AndroidContext;
import android.widget.Toast as AndroidToast;
import android.os.Environment as AndroidEnvironment;
import android.Permissions as AndroidPermissions;
import android.Settings as AndroidSettings;
import android.Tools as AndroidTools;
import android.os.Build.VERSION as AndroidVersion;
import android.os.Build.VERSION_CODES as AndroidVersionCode;
import android.os.BatteryManager as AndroidBatteryManager;
#end

#if sys
import sys.*;
import sys.io.*;
#elseif js
import js.html.*;
#end

import data.controls.Controls;
import data.controls.InputFormatter;

import data.backend.Paths;
import data.backend.CoolUtil;
import data.objects.CustomFadeTransition;
import data.backend.GameState;
import data.backend.GameSubState;
import data.backend.ClientPrefs;
import data.backend.Mods;

import data.objects.BGSprite;
// import citro.backend.CitroAssets as CitroAssets;
import states.PlayState;

using StringTools;
#end























