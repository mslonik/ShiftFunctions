/*
	Purpose:		Connection of ShiftFunctions.ahk with InputHookManager: a small helper program which reads the keyboard once for several programs.
	Description:	ShiftFunctions does not read, block or send keys itself then, it only decides what has to be changed. Rules (F_OKD, F_OKU) are the same as without it.
				An ordinary letter goes directly to the screen. Only the letter pressed after tapped Shift is held back until ShiftFunctions answers.
				It is used if "UseInputHookManager=1" is set in the configuration (.ini) file. To change it: Tray menu → Use InputHookManager.
	License:		GNU GPL v.3. The folder InputHookManager is a copy of https://github.com/mslonik/InputHookManager, license MIT.
	Notes:		Not to be run alone, it is included by ShiftFunctions.ahk. Save this file as UTF-8 with BOM.
*/
#Requires AutoHotkey v2.0
#Include %A_ScriptDir%\InputHookManager\InputHookClient.ahk

class T_ManagerInput	;stands for InputHook: the same methods and properties
{
	__New(InputLevel, OutputLevel)
	{
		this.InputLevel	:= InputLevel
	,	this.Client 		:= T_InputHookClient("ShiftFunctions", 1, {Char: F_ManagerChar, KeyDown: F_ManagerKeyDown, KeyUp: F_ManagerKeyUp, Forget: F_ManagerForget, Lost: F_ManagerForget, Problem: F_ManagerProblem}, InputLevel)
	,	this.Client.IsPaused := true
		this.Client.WatchKeys(OutputLevel)
	}
	Start()
	{
		this.Client.IsPaused := false
	}
	Stop()
	{
		this.Client.Catch(false)
		this.Client.IsPaused := true
	}
	InProgress => !this.Client.IsPaused
	MinSendLevel
	{
		get => this.InputLevel
		set => this.Client.SetLevel(this.InputLevel := Value)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ManagerKeyDown(VK, SC, IsPhysical)
{
	F_OKD("", VK, SC)
	F_UpdateCatch()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ManagerKeyUp(VK, SC)
{
	F_OKU("", VK, SC)
	F_UpdateCatch()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ManagerForget()	;mouse click or another window: the last letter is not before the cursor any more
{
	global	;assume-global mode of operation

	F_FlagReset()
	v_Char		:= ""
,	v_WhatWasDown	:= ""	;otherwise Shift released after Shift + click would be treated as tapped
	F_UpdateCatch()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ManagerProblem(Text)
{
	SetTimer(() => F_MsgBox(c_MB_I_Exclamation, A_ScriptName, Text . "`n`n" . "You can switch it off: Tray menu, Use InputHookManager."), -10)	;the window must not stop the function which has called it
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ManagerChar(Char, IsMenu)	;the only thing to do here: a character after tapped Shift. Everything else is already on the screen
{
	global	;assume-global mode of operation
	local	IsShiftTapped	:= (f_SPA) and (f_Capital) and (!f_LShift) and (!f_RShift)	;SPA = Shift Pressed Alone
		,	NewChar 		:= Char
		,	Keys			:= ""

	Critical("On")
	if (IsShiftTapped)
	{
		Switch Char
		{
			Case "`n", "`r":	Keys := "+{Enter}"
			Case "`t":		Keys := "+{Tab}"
			Case Chr(27):		;Esc cancels
			Default:			NewChar := F_WithShift(Char)
		}
		f_SPA := false
		if (Keys != "") or !(NewChar == Char)
			if (F_ChangeText(1, NewChar, Keys) != 1)	;it was not possible, e.g. the cursor was moved in the meantime
				NewChar := Char
	}
	v_Char		:= Char = Chr(27) ? "" : NewChar	;it can be changed into diacritic
,	v_CLCounter	:= c_CLReset	;only taps one after another are counted. A character which was held back is not reported by F_OKD
	Critical("Off")
	F_UpdateCatch()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_UpdateCatch()	;Shift was tapped: the next character has to wait for F_ManagerChar
{
	global	;assume-global mode of operation

	F_Catch((f_SPA) and (f_Capital) and (!f_LShift) and (!f_RShift))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Catch(State)
{
	global	;assume-global mode of operation

	if (IsObject(o_TestSpy))
		o_TestSpy.Catch := State
	else if (IsObject(v_InputH)) and (v_InputH.InProgress)
		v_InputH.Client.Catch(State ? true : false)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ChangeText(Back, Text, Keys := "")	;replace the last characters on the screen; Keys: what has to be pressed if it is not the same as Text. Returns 1 if it was done
{
	global	;assume-global mode of operation

	if (IsObject(o_TestSpy))
		return o_TestSpy.OnChange(Back, Text, Keys)
	return v_InputH.Client.Change(Back, Text, Keys)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_WithShift(Char)	;what the same key gives together with Shift, e.g. a → A, 1 → !. It depends on the keyboard layout of the active window
{
	local	Layout := 0, Key := 0, State := Buffer(256, 0), Text := Buffer(20, 0), Count := 0

	if (IsAlpha(Char))	;CapsLock is already taken into account, and Shift reverses it
		return IsUpper(Char) ? StrLower(Char) : StrUpper(Char)
	if (StrLen(Char) != 1)
		return Char
	Layout := DllCall("GetKeyboardLayout", "UInt", DllCall("GetWindowThreadProcessId", "Ptr", DllCall("GetForegroundWindow", "Ptr"), "Ptr", 0, "UInt"), "Ptr")
	if (!Layout)	;e.g. console window
		Layout := DllCall("GetKeyboardLayout", "UInt", 0, "Ptr")
	Key := DllCall("VkKeyScanExW", "UShort", Ord(Char), "Ptr", Layout, "Short")	;low byte: key; 0x100 = Shift, 0x200 = Ctrl, 0x400 = Alt
	if (Key = -1) or (Key & 0x100)	;there is no such key, or Shift was already used
		return Char
	NumPut("UChar", 0x80, State, 0x10)
	if (Key & 0x200)
		NumPut("UChar", 0x80, State, 0x11)
	if (Key & 0x400)
		NumPut("UChar", 0x80, State, 0x12)
	NumPut("UChar", F_IsCapsLockOn() ? 1 : 0, State, 0x14)
	Count := DllCall("ToUnicodeEx", "UInt", Key & 0xFF, "UInt", 0, "Ptr", State, "Ptr", Text, "Int", 8, "UInt", 4, "Ptr", Layout)	;4: state of the keyboard is not changed
	return Count > 0 ? StrGet(Text, Count, "UTF-16") : Char	;dead key gives nothing yet
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ToggleManager(*)	;Tray menu. The script is restarted, because its own keyboard hook has to be installed as the last one
{
	global	;assume-global mode of operation
	local	Status := !f_UseManager

	try
		IniWrite(Status ? 1 : 0, v_ConfigIni, "Global", "UseInputHookManager")
	catch
	{
		F_MsgBox(c_MB_I_Exclamation, A_ScriptName, "Problem with saving parameter" . A_Space . "UseInputHookManager" . A_Space . "to the file" . "`n" . v_ConfigIni)
		return
	}
	F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, (Status ? "InputHookManager will read the keyboard for this application. Letters go directly to the screen, and only then they are changed if necessary."
		: "This application will read the keyboard itself, as before.") . "`n`n" . A_ScriptName . A_Space . "will be restarted!")
	F_Restart()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Restart()	;with the same configuration file and switches
{
	global	;assume-global mode of operation
	local	param := "", Line := A_IsCompiled ? '"' . A_ScriptFullPath . '" /force' : '"' . A_AhkPath . '" /force "' . A_ScriptFullPath . '"'

	Line .= ' "' . v_ConfigIni . '"'
	for param in A_Args
		if (!InStr(param, ".ini", false))
			Line .= ' "' . param . '"'
	if (IsObject(o_TestSpy))
		o_TestSpy.Restarted := Line
	else
	{
		Run(Line, A_ScriptDir)
		F_Exit(0)
	}
}
