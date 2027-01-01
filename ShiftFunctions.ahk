/* 
 	Author:      	Maciej Słojewski (🐘, mslonik, http://mslonik.pl)
 	Purpose:     	Use Shift key(s) for various purposes.
 	Description: 	3 functions:
				Shift: Diacritics, when Shift key is pressed and released after character which has diacritic representation, that letter is replaced with diacritic character.
				Shift: Capital, when Shift is pressed and released before character, that character is replaced with capital character.
				Shift: CapsLock, when Shift is pressed and released three times, CapsLock is toggled.
 	License:     	GNU GPL v.3
	Notes:		Run this script as the first one, before any Hotstring definition (static or dynamic). Thanks to that the on InputHook stack the `ShiftFunction` will be the last one which processes any characters entered by user.
				Save this file as UTF-8 with BOM.
				To cancel Shift behaviour press either Control, Esc, Backspace or both Shift keys at once.
*/
#Requires AutoHotkey v2.0		; Displays an error and quits if a version requirement is not met.
#SingleInstance Force			; Only one instance of this script may run at a time!
#Warn						; Enable warnings to assist with detecting common errors.

KeyHistory(150)				; For debugging purposes.
FileEncoding("UTF-8")			; Sets the default encoding for FileRead, Loop Read, FileAppend, and FileOpen().
SendMode("Input")				; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir(A_ScriptDir)		; Ensures a consistent starting directory.
;Testing: Alt+Tab, , asdf Shift+Home, Ąsi

; - - - - - - - - - - - - - - - - Executable section, beginning - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
AppVersion			:= "2.3.0"
;@Ahk2Exe-Let 				U_AppVersion=%A_PriorLine~U)^(.+"){1}(.+)".*$~$2% ; Keep these lines together
;Overrides the custom EXE icon used for compilation
;@Ahk2Exe-SetCopyright 		GNU GPL 3.x
;@Ahk2Exe-SetDescription 	Shift pushed and released after some letters replaces them with Polish diacritics.
;@Ahk2Exe-SetProductName 	Original script name: %A_ScriptName%
;@Ahk2Exe-SetCompanyName  	http://mslonik.pl
;@Ahk2Exe-SetFileVersion 	%U_AppVersion%
;@Ahk2Exe-SetVersion 		%U_AppVersion%
;@Ahk2Exe-AddResource InputHookManager\InputHookManager.ahk, INPUTHOOKMANAGER.AHK
;the icon is taken from Windows by the position of the Tray menu "Convert to executable (.exe)", see F_ConvertToExe

if (!FileExist("LICENSE"))	;do not overwrite if already exists
	FileInstall("LICENSE", "LICENSE")
if (!FileExist("ShiftFunctions.ahk"))	;do not overwrite if already exists
	FileInstall("ShiftFunctions.ahk", "ShiftFunctions.ahk")
if (!FileExist("ShiftFunctions_Gui.ahk"))	;do not overwrite if already exists
	FileInstall("ShiftFunctions_Gui.ahk", "ShiftFunctions_Gui.ahk")
if (!FileExist("ShiftFunctions_Manager.ahk"))	;do not overwrite if already exists
	FileInstall("ShiftFunctions_Manager.ahk", "ShiftFunctions_Manager.ahk")
if (!FileExist("ShiftFunctions_Excluded.ahk"))	;do not overwrite if already exists
	FileInstall("ShiftFunctions_Excluded.ahk", "ShiftFunctions_Excluded.ahk")
if (!FileExist("ExcludedPrograms.ahk"))	;do not overwrite if already exists
	FileInstall("ExcludedPrograms.ahk", "ExcludedPrograms.ahk")
if (!FileExist("ConvertToExe.ahk"))	;do not overwrite if already exists
	FileInstall("ConvertToExe.ahk", "ConvertToExe.ahk")
if (!DirExist("InputHookManager"))
	DirCreate("InputHookManager")
if (!FileExist("InputHookManager\InputHookManager.ahk"))	;do not overwrite if already exists
	FileInstall("InputHookManager\InputHookManager.ahk", "InputHookManager\InputHookManager.ahk")
if (!FileExist("InputHookManager\InputHookClient.ahk"))	;do not overwrite if already exists
	FileInstall("InputHookManager\InputHookClient.ahk", "InputHookManager\InputHookClient.ahk")
if (!FileExist("README.md"))	;do not overwrite if already exists
	FileInstall("README.md", "README.md")
; - - - - - - - - - - - - - - - - Executable section, end - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

o_TestSpy := ""			;set only by SH_UnitTests.ahk: object which records output instead of sending it
F_SetDefaults()			;set all global variables to their default values
F_CheckDuplicates()		;check if there are running .ahk or .exe copies of this script in paraller
F_Startup()				;read configuration, prepare Tray menu and start InputHook
;end of initialization section

; - - - - - - - - - - - - - - GLOBAL HOTSTRINGS: BEGINNING- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
:*:sfhelp/::
:*:sfsave/::
:*:sfconfig/::
:*:sfreload/::
:*:sfrestart/::
:*:sfstop/::
:*:sfquit/::
:*:sfexit/::
:*:sfswitch/::
:*:sftoggle/::
:*:sfstatus/::
:*:sfstate/::
:*:sfenable/::
:*:sfdisable/::
:*:sfdtoggle/::
:*:sfddisable/::
:*:sfdenable/::
:*:sfctoggle/::
:*:sfcdisable/::
:*:sfcenable/::
:*:sfltoggle/::
:*:sfldisable/::
:*:sflenable/::
F_Hotstring(ThisHotkey)	;one function for all hotstrings, so SH_UnitTests.ahk can call it, too
{
	Switch StrReplace(ThisHotkey, ":*:"), false
	{
		Case "sfhelp/":			F_Help()
		Case "sfsave/":			F_Save()
		Case "sfconfig/":			F_GuiOpenCurrent()
		Case "sfreload/", "sfrestart/":
			F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, A_ScriptName . A_Space . "will be restarted!")
			Reload()
		Case "sfstop/", "sfquit/", "sfexit/":
			F_TrayTip("exits with code" . A_Space . "0")
			F_Exit(0)
		Case "sfswitch/", "sftoggle/":	F_Toggle()
		Case "sfstatus/", "sfstate/":		F_Status()
		Case "sfenable/":			F_sfendis(true)
		Case "sfdisable/":			F_sfendis(false)
		Case "sfdtoggle/":			F_sfparamToggleH("f_Diacritics", "Diacritics")
		Case "sfddisable/":			F_sfparamendis(false, "f_Diacritics", "Diacritics")
		Case "sfdenable/":			F_sfparamendis(true, "f_Diacritics", "Diacritics")
		Case "sfctoggle/":			F_sfparamToggleH("f_Capital", "Capital")
		Case "sfcdisable/":			F_sfparamendis(false, "f_Capital", "Capital")
		Case "sfcenable/":			F_sfparamendis(true, "f_Capital", "Capital")
		Case "sfltoggle/":			F_sfparamToggleH("f_CapsLock", "CapsLock")
		Case "sfldisable/":			F_sfparamendis(false, "f_CapsLock", "CapsLock")
		Case "sflenable/":			F_sfparamendis(true, "f_CapsLock", "CapsLock")
	}
}
; - - - - - - - - - - - - - - GLOBAL HOTSTRINGS: END- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

; - - - - - - - - - - - - - - GLOBAL HOTKEYS: BEGINNING- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
~LButton::	;not sure if this is necessary, but is should also not spoil anything
~RButton::
~MButton::
{
	global v_Char
	F_FlagReset()
	v_Char := ""	;necessary for the scenario: user's text string is finished with potential diacritic letter, user clicks somewhere and then <shift d><shift u> produces diacritic. It should not.
}

~+WheelUp::	;scrolling with shift pressed down, e.g. in draw.io application; unfortunatelly I don't know how to make it possible with touchpad and "two fingers" scrolling on ThinkPad laptops.
~+WheelDown::
{
	global v_CLCounter
	v_CLCounter := -1	;it will be incremented by +1 to 0 by function F_CountShiftTaps
}
; - - - - - - - - - - - - - - GLOBAL HOTKEYS: END- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

#Include ShiftFunctions_Gui.ahk	;configuration window
#Include ShiftFunctions_Manager.ahk	;connection with InputHookManager
#Include ShiftFunctions_Excluded.ahk	;programs in which everything is paused; it includes ExcludedPrograms.ahk
#Include ConvertToExe.ahk	;Tray menu, Convert to executable (.exe)

; - - - - - - - - - - - - - - DEFINITIONS OF FUNCTIONS: BEGINNING- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SetDefaults()	;default values of all global variables; called also by SH_UnitTests.ahk before each test
{
	global	;assume-global mode of operation

	v_Char 			:= ""	;global variable, character pressed (main area of keyboard)
,	f_SPA 			:= false	;global flag, set when any Shift key (left or right) was Pressed Alone.
,	f_WinPressed		:= false	;global flag, set when any Windows key (left or right) was pressed.
,	f_AOK_Down		:= false	;global flag AOK = Any Other Key
,	f_ShiftFunctions	:= true	;global flag, state of InputHook
,	f_Capital			:= true	;global flag: enable / disable function Shift Capital
,	f_Diacritics		:= true	;global flag: enable / disable function Shift Diacritics
,	f_CapsLock		:= true	;global flag: enable / disable function Shift CapsLock
,	c_MB_I_AsteriskInfo	:= 64	;global constant: used for MessageBox functions to show Info icon with single sound
,	c_MB_I_Exclamation	:= 48	;global constant: MsgBox icon
,	a_BaseKey 		:= []	;global array: ordinary letters and capital ordinary letters
,	a_Diacritic		:= []	;global array: diacritic letters and capital diacritic letters
,	v_InputH			:= ""	;global object, InputHook
,	o_Gui			:= ""	;global object, configuration window; the next ones are described in ShiftFunctions_Gui.ahk
,	o_GuiC			:= ""	;global object, controls of configuration window
,	o_GuiConfig		:= ""
,	v_GuiRow			:= 0
,	v_GuiFile			:= ""	;edited file, "" = new one
,	v_GuiText			:= ""	;content of the edited file
,	v_GuiSaved		:= ""	;content of the file if it would be saved without changes made by user
,	v_GuiEncoding		:= ""
,	v_GuiLastKey		:= ""
,	v_GuiLastDia		:= ""
,	o_GuiPick			:= ""	;global object, window with characters
,	o_GuiPickC		:= ""
,	v_GuiPickField		:= ""	;"Dia" or "DiaS"
,	f_GuiPaused		:= false	;global flag, set when Shift functions are paused by active configuration window
,	v_OpenWindows		:= 0		;global variable, how many windows of this script (MsgBox, file selection) wait for user; an active excluded program counts, too
,	o_Excluded		:= T_ExcludedPrograms()	;global object, rules for excluded programs, see ShiftFunctions_Excluded.ahk
,	o_ExWindow		:= ""	;global object, window "Excluded programs"
,	f_ProgramPaused	:= false	;global flag, set when an excluded program is active
,	o_MenuSendLevel	:= ""	;global object, submenu of Tray menu
,	o_MenuMinSendLevel	:= ""	;global object, submenu of Tray menu
,	v_ConfigIni		:= ""	;global variable, stores filename of current Config.ini, e.g. Polish.ini.
,	v_CLCounter 		:= 0		;global variable, CapsLock counter
,	c_CLReset			:= 0		;global constant: CapsLock counter reset 
,	c_OutputSL		:= 1		;global constant: value for SendLevel, which is feedback for other scripts
,	f_LShift			:= false	;global flag, set when Left Shift is pressed down
,	f_RShift			:= false	;global flag, set when Right Shift is pressed down
,	c_InputSL			:= 2		;global constant: default value for InputHook (MinSendLevel)
,	v_WhatWasDown		:= ""	;global variable, name of key which was pressed down
,	f_WasReset		:= false	;global flag: Shift key memory reset (to reset v_CLCounter)
,	f_ShiftTimeout		:= false	;global flag: timer is running
,	v_SleepValue		:= 0		;global value for sleep in F_OCD
,	c_TimeDS			:= 100	;global time to elapse before double shift in miliseconds
,	f_UseManager		:= false	;global flag: the keyboard is read by InputHookManager, see ShiftFunctions_Manager.ahk
,	f_IfCapsLock		:= F_IsCapsLockOn()	;global toggle state of CapsLock 
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_Startup()
{
	global	;assume-global mode of operation

	F_InputArguments()		;choose configuration (.ini) file
	F_ReadIni()			;read configuration (.ini) file
	f_UseManager := IniRead(v_ConfigIni, "Global", "UseInputHookManager", 0) = "1"	;read only here, because a change requires restart
	F_ApplySwitches()		;command line switches are more important than .ini file
	F_InitiateInputHook()	;InputHook and Tray menu are the last ones, because they depend on configuration
	F_MenuTray()			;initialize Tray menu
	F_StartExcluded()		;programs in which everything is paused
	OnMessage(DllCall("RegisterWindowMessage", "Str", "ShiftFunctions_LastCharacter", "UInt"), F_SetLastCharacter)	;for other scripts, see ReadMe
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
; Wrappers: the only places where this script acts on the outside world. SH_UnitTests.ahk sets o_TestSpy to record these actions instead of performing them.
F_SendText(Text)
{
	global	;assume-global mode of operation

	SendLevel(c_OutputSL)	;each thread starts with the default value, so change made from Tray menu has to be applied here
	if (IsObject(o_TestSpy))
		o_TestSpy.OnSend(Text, A_SendLevel)
	else
		Send(Text)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_PauseInput()	;InputHook blocks characters and its functions are not called when window of this script waits for user, so e.g. Enter and Space would be lost
{
	global	;assume-global mode of operation

	v_OpenWindows++
	if (IsObject(v_InputH))	;not yet available on time of start
		v_InputH.Stop()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_ResumeInput()
{
	global	;assume-global mode of operation

	v_OpenWindows--
	F_FlagReset()			;keys pressed or released in the meantime are not known
	v_Char		:= ""
,	f_IfCapsLock	:= F_IsCapsLockOn()
	if (v_OpenWindows = 0) and (f_ShiftFunctions) and (IsObject(v_InputH))
		v_InputH.Start()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_MsgBox(Options, Title, Text)	;returns name of the pressed button, e.g. "Yes" or "No"
{
	global	;assume-global mode of operation
	local	Answer := ""

	F_PauseInput()
	if (IsObject(o_TestSpy))
		Answer := o_TestSpy.OnMsgBox(Text)
	else
	{
		if (IsObject(o_Gui))
			o_Gui.Opt("+OwnDialogs")
		Answer := MsgBox(Text, Title, Options)
	}
	F_ResumeInput()
	return Answer
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_TrayTip(Text)
{
	global	;assume-global mode of operation

	if (!IsObject(o_TestSpy))
		TrayTip(Text, A_ScriptName, 1)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_Sound(FileName)
{
	global	;assume-global mode of operation

	if (!IsObject(o_TestSpy))
		try SoundPlay(FileName)	;lack of sound is not a reason to show an error
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_Exit(Code)
{
	global	;assume-global mode of operation

	if (IsObject(o_TestSpy))
		o_TestSpy.OnExit(Code)
	else
		ExitApp(Code)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_SelectFile()	;returns full path or empty string if user cancelled
{
	global	;assume-global mode of operation
	local	FileName := ""

	if (IsObject(o_TestSpy))
		return o_TestSpy.FileToSelect
	F_PauseInput()
	if (IsObject(o_Gui))
		o_Gui.Opt("+OwnDialogs")
	FileName := FileSelect(, F_ConfigFolder(), A_ScriptName . A_Space . "Select one *.ini file:", "Configuration files (*.ini)")
	F_ResumeInput()
	return FileName
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_ConfigFolder()	;where the windows for choosing and saving of configuration (.ini) files are opened: subfolder "configuration", unless there are own .ini files next to the application
{
	return A_WorkingDir . (DirExist("configuration") and !FileExist("*.ini") ? "\configuration" : "")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_SelectSaveFile()	;returns full path or empty string if user cancelled
{
	global	;assume-global mode of operation
	local	FileName := ""

	if (IsObject(o_TestSpy))
		return o_TestSpy.FileToSave
	F_PauseInput()
	if (IsObject(o_Gui))
		o_Gui.Opt("+OwnDialogs")
	FileName := FileSelect("S", F_ConfigFolder() . "\MyConfiguration.ini", A_ScriptName . A_Space . "Save configuration as:", "Configuration files (*.ini)")
	F_ResumeInput()
	return FileName
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_IsCapsLockOn()
{
	global	;assume-global mode of operation

	return IsObject(o_TestSpy) ? o_TestSpy.CapsLock : GetKeyState("CapsLock", "T")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_SetCapsLock(State)
{
	global	;assume-global mode of operation

	if (IsObject(o_TestSpy))
		o_TestSpy.CapsLock := State
	else
		SetCapsLockState(State)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_CheckDuplicates()	;Checks if second instance of script or executable isn't running
{
	global	;assume-global mode of operation
	local	IfExistSF_exe 	:= F_IsExeRunning("ShiftFunctions.exe")
		,	IfExistSF_ahk 	:= F_IsScriptRunning("ShiftFunctions.ahk")	;name of the process is AutoHotkey*.exe, so it cannot be found by ProcessExist
		,	ScriptNoExt	:= SubStr(A_ScriptName, 1, -4)

	if (IfExistSF_exe) or (IfExistSF_ahk)
		F_MsgBox(c_MB_I_Exclamation, A_ScriptName
			, "Second running instance of " . A_Space . ScriptNoExt . " detected:" . "`n"
			. (IfExistSF_exe ? ScriptNoExt . ".exe" : ScriptNoExt . ".ahk"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_IsExeRunning(ExeName)	;checks if another process of the executable is running. InputHookManager which was started from the same file does not count
{
	Previous	:= DetectHiddenWindows(true)	;main window of a script is hidden
	Found	:= false
	for Window in WinGetList("ahk_class AutoHotkey ahk_exe" . A_Space . ExeName)
		try	;window could be closed in the meantime
			if (WinGetPID(Window) != ProcessExist()) and (!InStr(WinGetTitle(Window), "InputHookManager"))
				Found := true
	DetectHiddenWindows(Previous)
	return Found
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_IsScriptRunning(ScriptName)	;checks if not compiled script is running as another process
{
	Previous	:= DetectHiddenWindows(true)	;main window of a script is hidden
	Found	:= false
	for Window in WinGetList("ahk_class AutoHotkey")
		try	;window could be closed in the meantime
			if (InStr(WinGetTitle(Window), "\" . ScriptName . " - AutoHotkey")) and (WinGetPID(Window) != ProcessExist())
				Found := true
	DetectHiddenWindows(Previous)
	return Found
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_Save(*)
{
	global	;assume-global mode of operation

	F_SaveParam(f_ShiftFunctions,	"OverallStatus",	"overall status")
	F_SaveParam(f_Capital,		"ShiftCapital",	"shift capital")
	F_SaveParam(f_Diacritics,	"ShiftDiacritics",	"shift diacritics")
	F_SaveParam(f_CapsLock,		"ShiftCapsLock",	"shift capslock")

	F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "Your settings is saved to" . "`n`n"
		. v_ConfigIni . "`n`n"
		. "Overall status:"		. A_Tab . (f_ShiftFunctions 	? "enabled" : "disabled") . "`n"
		. "Shift Capital:"		. A_Tab . (f_Capital		? "enabled" : "disabled") . "`n"
		. "Shift Diacritics"	. A_Tab . (f_Diacritics		? "enabled" : "disabled") . "`n"
		. "Shift CapsLock"		. A_Tab . (f_CapsLock		? "enabled" : "disabled") . "`n")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_SaveParam(Value, Parameter, Description)
{
	global	;assume-global mode of operation

	try
		IniWrite(Value, v_ConfigIni, "Global", Parameter)
	catch
		F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "Problem with saving parameter" . A_Space . Description . A_Space . "to the file" . "`n"
			. v_ConfigIni)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Help(*)
{
	global	;assume-globa mode of operation
	F_MsgBox(c_MB_I_AsteriskInfo, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . "information", "Application hotstrings" . "." . A_Space . "All of them are `"immediate execute`" (*)" . "`n"
		. "and active anywhere in operating system (any window)"						. "`n"
		. "`n`n"
		. "sfhelp/" . A_Tab . A_Tab . 	"shows this message"					 	. "`n"
		. "sfrestart/" . A_Tab . A_Tab .	"reload" 	. A_Space . "application"		 	. "`n"
		. "sfreload/" . A_Tab . A_Tab	. 	"reload" 	. A_Space . "application"		 	. "`n"
		. "sfstop/" . A_Tab . A_Tab .		"exit"	. A_Space . "application"			. "`n"
		. "sfquit/" . A_Tab . A_Tab .		"exit" 	. A_Space . "application"			. "`n"
		. "sfexit/" . A_Tab . A_Tab .		"exit" 	. A_Space . "application"			. "`n"
		. "sfswitch/" . A_Tab . A_Tab .	"toggle"	. A_Space . "shift standalone"		. "`n"
		. "sftoggle/" . A_Tab . A_Tab .	"toggle"	. A_Space . "shift standalone"		. "`n"
		. "sfstatus/" . A_Tab . A_Tab .	"status"	. A_Space . "application"			. "`n"
		. "sfstate/" . A_Tab . A_Tab .	"status"	. A_Space . "application"			. "`n"
		. "sfenable/" . A_Tab . A_Tab .	"enable"	. A_Space . "application"			. "`n"
		. "sfdisable/" . A_Tab . 		"disable"	. A_Space . "application"			. "`n"
		. "sfddisable/" . A_Tab .		"disable" . A_Space . "shift diacritic"			. "`n"
		. "sfdenable/" . A_Tab .			"enable"	. A_Space . "shift diacritic"			. "`n"
		. "sfdtoggle/" . A_Tab .			"toggle"	. A_Space . "shift diacritic"			. "`n"
		. "sfcdisable/" . A_Tab .		"disable"	. A_Space . "shift capital"			. "`n"
		. "sfcenable/" . A_Tab .			"enable"	. A_Space . "shift capital"			. "`n"
		. "sfctoggle/" . A_Tab .			"toggle" 	. A_Space . "shift capital"			. "`n"
		. "sfldisable/" . A_Tab .		"disable" . A_Space . "shift CapsLock"			. "`n"
		. "sflenable/" . A_Tab .			"enable"	. A_Space . "shift CapsLock"			. "`n"
		. "sfltoggle/" . A_Tab .			"toggle"	. A_Space . "shift CapsLock"			. "`n"
		. "sfsave/" . A_Tab . A_Tab .		"save"	. A_Space . "configuration to file"		. "`n"
		. "sfconfig/" . A_Tab . A_Tab .	"open"	. A_Space . "configuration window"		. "`n"
		. "`n`n"
		. "To cancel immediately Shift behaviour just hit either Control, Esc, Backspace.")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SetOverallStatus(Status)	;the only place where overall status and InputHook are switched together
{
	global	;assume-global mode of operation

	f_ShiftFunctions := Status
	if (Status) and (v_OpenWindows = 0)	;otherwise it is started by F_ResumeInput
		v_InputH.Start()
	else
		v_InputH.Stop()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_sfendis(WhatToDo)
{
	global	;assume-globa mode of operation

	F_SetOverallStatus(WhatToDo)
	if (WhatToDo) and (!f_Capital) and (!f_Diacritics) and (!f_CapsLock)	;otherwise application would be enabled, but without any working function
		f_Capital := f_Diacritics := f_CapsLock := true

	F_MenuRefresh()
	F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, A_ScriptName . A_Space . "is" . A_Space . (WhatToDo ? "ENABLED" : "DISABLED") . ".")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_sfparamToggle(ItemName, ItemPos, *)	;Tray menu, positions 3, 4 and 5
{
	global	;assume-global mode of operation
	local	FunctionName	:= ["Capital", "Diacritics", "CapsLock"][ItemPos - 2]
		,	Status		:= !f_%FunctionName%

	F_SetFunction("f_" . FunctionName, Status)
	F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "function Shift" . A_Space . FunctionName . ":"  . A_Tab . (Status ? "ENABLED" : "DISABLED"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_SetFunction(WhichVariable, Status)
{
	global	;assume-global mode of operation

	%WhichVariable% := Status
	if (Status)	;function can work only if InputHook is running
		F_SetOverallStatus(true)
	F_MenuRefresh()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_sfparamToggleH(WhichVariable, FunctionName)
{
	global	;assume-globa mode of operation

	F_sfparamendis(!%WhichVariable%, WhichVariable, FunctionName)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_sfparamendis(WhatNext, WhichVariable, FunctionName)
{
	global	;assume-globa mode of operation

	F_SetFunction(WhichVariable, WhatNext)
	F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, FunctionName . A_Space . "is" . A_Space . (%WhichVariable% ? "ENABLED" : "DISABLED"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Status()
{
	global	;assume-globa mode of operation
	F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "Current status is" . A_Space . (v_InputH.InProgress ? "ENABLED" : "DISABLED")
		. "`n`n"
		. "function Shift Capital:" . A_Tab . 		(f_Capital ? "ENABLED" : "DISABLED") 		. "`n"
		. "function Shift Diacritics:" . A_Tab . 	(f_Diacritics ? "ENABLED" : "DISABLED") 	. "`n"
		. "function Shift CapsLock:" . A_Tab . 		(f_CapsLock ? "ENABLED" : "DISABLED")		. "`n`n"
		. "The keyboard is read by" . A_Space . 	(f_UseManager ? "InputHookManager" : "this application") . ".")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Toggle(*)
{
	global	;assume-globa mode of operation
	
	f_ShiftFunctions 	:= !f_ShiftFunctions
,	f_Capital			:= f_ShiftFunctions
,	f_Diacritics		:= f_ShiftFunctions
,	f_CapsLock		:= f_ShiftFunctions
	F_SetOverallStatus(f_ShiftFunctions)
	F_MenuRefresh()
	F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, A_ScriptName . A_Space . "is" . A_Space . (f_ShiftFunctions ? "ENABLED" : "DISABLED") . ".")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_MenuTray()
{
	global	;assume-global mode of operation

	TraySetIcon("imageres.dll", 123)	;this line will turn the H icon into a small red a letter-looking thing.
	o_MenuMinSendLevel	:= Menu()
,	o_MenuSendLevel	:= Menu()
	Loop 4
	{
		o_MenuMinSendLevel.Add(String(A_Index - 1), F_SetMinSendLevel)
		o_MenuSendLevel.Add(String(A_Index - 1), F_SetSendLevel)
	}

	A_TrayMenu.Delete()			;standard items are added again below, after own items; the last one of them is Exit
	A_TrayMenu.Add("status", 		F_Toggle)			;texts of items no. 1, 3, 4, 5 and 10 are set by F_MenuRefresh
	A_TrayMenu.Default := "status"
	A_TrayMenu.Add()
	A_TrayMenu.Add("Capital", 		F_sfparamToggle)
	A_TrayMenu.Add("Diacritics", 		F_sfparamToggle)
	A_TrayMenu.Add("CapsLock", 		F_sfparamToggle)
	A_TrayMenu.Add()
	A_TrayMenu.Add("Input (MinSendLevel) value",	o_MenuMinSendLevel)
	A_TrayMenu.Add("Output (SendLevel) value",	o_MenuSendLevel)
	A_TrayMenu.Add()
	A_TrayMenu.Add("loaded .ini file",	F_ChangeConfig)
	A_TrayMenu.Add("Configuration…", 	F_GuiOpenCurrent)
	A_TrayMenu.Add("Hotstrings", 		F_Help)
	A_TrayMenu.Add("Save configuration to current .ini file", F_Save)
	A_TrayMenu.Add("Use InputHookManager",	F_ToggleManager)
	A_TrayMenu.Add("Excluded programs…",	F_GuiExcluded)
	A_TrayMenu.Add("Convert to executable (.exe)", F_ConvertToExe)
	if (A_IsCompiled)
		A_TrayMenu.Disable("Convert to executable (.exe)")
	A_TrayMenu.Add("About…", 		F_About)
	A_TrayMenu.Add("Reload", 		F_Reload)
	A_TrayMenu.Add()
	A_TrayMenu.AddStandard()
	A_IconTip := A_ScriptName		;changes the tray icon's tooltip
	F_MenuRefresh()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_MenuRefresh()	;show current state of variables in Tray menu. Menu items are found by position (n&), so position must be updated here if order in F_MenuTray is changed.
{
	global	;assume-global mode of operation
	local	FileName := ""

	SplitPath(v_ConfigIni, &FileName)
	A_TrayMenu.Rename("1&",	A_ScriptName . A_Space . "status:" . A_Tab . 	(f_ShiftFunctions ? "ENABLED" : "DISABLED"))
	A_TrayMenu.Rename("3&",	"function Shift Capital:" . A_Tab . 		(f_Capital ? "ENABLED" : "DISABLED"))
	A_TrayMenu.Rename("4&",	"function Shift Diacritics:" . A_Tab . 		(f_Diacritics ? "ENABLED" : "DISABLED"))
	A_TrayMenu.Rename("5&",	"function Shift CapsLock:" . A_Tab . 		(f_CapsLock ? "ENABLED" : "DISABLED"))
	A_TrayMenu.Rename("10&",	"loaded .ini file" . A_Tab . FileName)
	if (f_UseManager)
		A_TrayMenu.Check("Use InputHookManager")
	F_CheckLevel(o_MenuSendLevel, c_OutputSL)
	F_CheckLevel(o_MenuMinSendLevel, c_InputSL)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_ConvertToExe(*)
{
	T_ConvertToExe.Start(F_ConvertSay, {Icon: "imageres.dll", IconNumber: 123, Note: "On another computer run it from a separate folder: it unpacks its source files and examples of configuration there."})	;the same icon as in F_MenuTray
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_ConvertSay(Text, Kind)
{
	global	;assume-global mode of operation

	if (Kind = "Progress")
		return F_TrayTip(Text)
	return F_MsgBox(Kind = "Question" ? 4 + 32 : Kind = "Problem" ? c_MB_I_Exclamation : c_MB_I_AsteriskInfo, A_ScriptName, Text)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_CheckLevel(SubMenu, Level)	;the first position of the submenu is level 0
{
	Loop 4
		if (A_Index - 1 = Level)
			SubMenu.Check(A_Index . "&")
		else
			SubMenu.Uncheck(A_Index . "&")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_SetSendLevel(ItemName, *)
{
	global	;assume-global mode of operation

	c_OutputSL := Integer(ItemName)
	if (f_UseManager)
		v_InputH.Client.WatchKeys(c_OutputSL)
	F_MenuRefresh()
	try IniWrite(c_OutputSL, v_ConfigIni, "Global", "SendLevel")

	if (c_OutputSL >= c_InputSL)
		F_OutputEqualInputWarn()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SetMinSendLevel(ItemName, *)
{
	global	;assume-global mode of operation

	c_InputSL := Integer(ItemName)
	v_InputH.MinSendLevel := c_InputSL
	F_MenuRefresh()
	try IniWrite(c_InputSL, v_ConfigIni, "Global", "MinSendLevel")

	if (c_OutputSL >= c_InputSL)
		F_OutputEqualInputWarn()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SelectConfig()	;on time of start, when configuration file is necessary to continue
{
	global	;assume-global mode of operation

	v_ConfigIni := F_SelectFile()
	if (v_ConfigIni = "")
		{
			F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "Exiting with error code 1 (no .ini file specified or found).")
			F_TrayTip("exits with code" . A_Space . "1")
			F_Exit(1)
			return
		}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_ChangeConfig(*)	;from Tray menu, when application is already running
{
	global	;assume-global mode of operation
	local	FileName := F_SelectFile()

	if (FileName = "")	;user cancelled
		return
	if (F_CountDiacritics(FileName) = 0)
	{
		F_MsgBox(c_MB_I_Exclamation, A_ScriptName, "The" . A_Space . FileName . A_Space . "do not contain any valid section. Current configuration is still in use.")
		return
	}
	F_LoadConfig(FileName)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_LoadConfig(FileName)	;use another configuration file, when application is already running
{
	global	;assume-global mode of operation

	v_ConfigIni := FileName
	if (!IsObject(v_InputH))	;application is just starting, the file will be read by F_Startup
		return
	F_ReadIni()
	v_InputH.MinSendLevel := c_InputSL
	F_SetOverallStatus(f_ShiftFunctions)
	F_MenuRefresh()
	F_StartExcluded()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_CountDiacritics(FileName)	;number of sections [Diacritic1], [Diacritic2]…
{
	Counter := 0
	if (!FileExist(FileName))
		return 0
	Loop Read, FileName
		if (InStr(A_LoopReadLine, "[Diacritic"))
			Counter++
	return Counter
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_About(*)
{
	global	;assume-global mode of operation
	F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName
		, "Author:" . A_Tab . A_Tab . "Maciej Słojewski (🐘, mslonik, http://mslonik.pl)" . "`n"
		. "Purpose:" . A_Tab . A_Tab . "Use Shift key(s) for various purposes." . "`n"
		. "Version:" . A_Tab . A_Tab . AppVersion . "`n`n"
		. "Description:" . A_Tab . "3 functions:" . "`n`n"
		. "Shift: Diacritics, when Shift key is pressed and released after character which has diacritic representation, that letter is replaced with diacritic character." . "`n`n"
		. "Shift: Capital, when Shift is pressed and released before character, that character is replaced with capital character." . "`n`n"
		. "Shift: CapsLock, when Shift is pressed and released three times, CapsLock is toggled." . "`n`n"
		. "License:" . A_Tab . A_Tab . "GNU GPL v.3" . "`n"
		. "Notes:" . A_Tab . A_Tab . "Run this script as the first one, before any Hotstring definition (static or dynamic). Save this file as UTF-8 with BOM. To cancel Shift behaviour press either Control, Esc or even Backspace.")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_InitiateInputHook()	;why InputHook: to process triggerstring tips.
{
	global	;assume-global mode of operation

	if (f_UseManager)
	{
		v_InputH := T_ManagerInput(c_InputSL, c_OutputSL)
		if (f_ShiftFunctions)
			v_InputH.Start()
		OnExit((*) => (v_InputH.Client.Close(), 0))
		v_InputH.Client.Connect(3000)
		return
	}
	; OutputDebug, % "c_InputSL:" . c_InputSL . "`n"
	v_InputH 				:= InputHook("L0 E")	;I3 to not feed back this script; V to show pressed keys; L0 as only last char is analysed
,	v_InputH.MinSendLevel 	:= c_InputSL
,	v_InputH.OnChar 		:= F_OCD
,	v_InputH.OnKeyDown		:= F_OKD
,	v_InputH.OnKeyUp 		:= F_OKU
,	v_InputH.VisibleText 	:= false				;all 3x parameters: VisibleText (true), VisibleNonText (true), BackspaceIsUndo(true) are equal to InputHook("V"); it means there is no suppression at all
,	v_InputH.VisibleNonText	:= true				;VisibleNonText is passed on to the active window. For example: ->, <-, end, home etc.
,	v_InputH.BackspaceIsUndo	:= false				;by default it is true
	v_InputH.KeyOpt("{All}", "N")
	if (f_ShiftFunctions)
		v_InputH.Start()
	else
		v_InputH.Stop()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShiftTimerElapsed()
{
	global		;assume-global mode of operation

	f_ShiftTimeout 	:= false
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckIfTimeElapsed(TtElapse)	;argument in miliseconds
{
	global		;assume-global mode of operation

	if (f_ShiftTimeout)	and (f_RShift) and (f_LShift) ;if timer is running and both shifts are down
	{
		F_FlagReset()
		SetTimer(F_ShiftTimerElapsed, 0)
		f_ShiftTimeout := false
	,	f_WasReset	:= true
	,	v_Char		:= ""
		F_Sound("*16")	;future: add option to choose behavior (play sound or not, how long to play sound, what sound) and to define time to wait for reset scenario
		; OutputDebug, % "concurrent" . "`n"
	}
	else
	{
		; OutputDebug, % "Before SetTimer" . "`n"
		SetTimer(F_ShiftTimerElapsed, -TtElapse)	;start timer, one time only
		f_ShiftTimeout := true					;timer is running
		; OutputDebug, % "After SetTimer" . A_Space . "f_ShiftTimeout:" . f_ShiftTimeout . "`n"
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_OKD(ih, VK, SC)	;On Key Down. This function is run as the first one. If character is pressed, then the order is: F_OKD → F_OCD → F_OKU.
{
	global		;assume-global mode of operation
	Critical("On")	;This function starts as the first one (prior to "On Character Down"), but unfortunately can be interrupted by it. To prevent it Critical command is applied.

	local	Previous := v_WhatWasDown

	v_WhatWasDown 	:= GetKeyName(Format("vk{:x}sc{:x}", VK, SC)) 
	if ((v_WhatWasDown = "LShift" and f_LShift) or (v_WhatWasDown = "RShift" and f_RShift)) and (Previous != v_WhatWasDown)	;This Shift is still held and another key was pressed in the meantime: AutoHotkey presses Shift again after it has written a text. It is not a tap
	{
		v_WhatWasDown := Previous
		Critical("Off")
		return
	}
	; OutputDebug, % A_ThisFunc . A_Space . "v_WhatWasDown:" . v_WhatWasDown . A_Space . "B" . "`n"
	
	if (f_WinPressed) and (A_PriorKey = "l")	;This condition is valid only after unlocking of Windows (# + L to lock). There is phenomena that after unlocking F_OCD is inactive untill mouse is clicked or Windows key is pressed. Don't know why it is so, but this conditions solves the issue.
	{
		v_Char 		:= A_PriorKey		;OutputDebug, % "Exception!" . "`n"
		F_FlagReset()
	}	

	if (v_WhatWasDown != "LShift") and (v_WhatWasDown != "RShift")
		v_CLCounter 	:= c_CLReset	;only taps one after another are counted

	Switch v_WhatWasDown, false
	{
		Case "LShift":
			; OutputDebug, % "f_LShift:" . f_LShift . "`n"
			f_LShift		:= true
			F_CheckIfTimeElapsed(c_TimeDS)	;by default: 100 ms
			; OutputDebug, % "f_LShift:" . f_LShift . "`n"
		Case "RShift":
			; OutputDebug, % "f_RShift:" . f_RShift . "`n"
			f_RShift		:= true
			F_CheckIfTimeElapsed(c_TimeDS)	;by default: 100 ms
			; OutputDebug, % "f_RShift:" . f_RShift . "`n"
		Case "LControl", "RControl", "LAlt", "RAlt":
			f_AOK_Down		:= true	;Any Other Key	
		Case "LWin", "RWin":
			f_WinPressed 		:= true
		,	f_AOK_Down		:= true	;Any Other Key
		Case "Escape", "Up", "Down", "Left", "Right", "Enter", "Backspace", "PgUp", "PgDn", "Insert", "Home", "Delete", "End":	;13x , max. 20. This line is necessary to prohibit the following scenario: <shell><BS><BS><shift d><shift u> -> shł
			v_Char := ""
		Case "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12":	;12x, max. 20. This line is necessary to prohibit the following scenario: <shell><BS><BS><shift d><shift u> -> shł
			v_Char := ""
		Case "CapsLock":
			f_IfCapsLock	:= !F_IsCapsLockOn()	;if CapsLock toggle state is changed. It's unclear to me why I must logically inverse it, opposite to what I've found in documentation.
			; OutputDebug, % "f_IfCapsLock:" . f_IfCapsLock . "`n" 
	}
	; OutputDebug, % A_ThisFunc . A_Space . v_WhatWasDown . A_Space . "E" . "`n"
	Critical("Off")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_OCD(ih, Char)	;On Character Down; this function can interrupt "On Key Down"
{	;This function detects only "characters" according to AutoHotkey rules, no: modifiers (Shifts, Controls, Alts, Windows), function keys, Backspace, PgUp, PgDn, Ins, Home, Del, End ; yes: Esc, Space, Enter, Tab and all aphanumeric keys. How keyboard works: some keys have two layer meaning, where Shift is used to call another character from another layer. Example: basic layer 3, shift layer #. Another example: Ins and Shift+Ins do not produce character, but act differently; Shift + Ins must be preserved.
	global	;assume-global mode of operation
	Critical("On")
	local 	IsShiftDown	:= GetKeyState("Shift","P") or f_LShift or f_RShift	;Shift is down physically or it was detected by previous function (F_OKD)
		,	IsShiftTapped	:= (!IsShiftDown) and (f_SPA) and (f_Capital)		;SPA = Shift Pressed Alone; if function Shift Capital is disabled, it has no meaning
		,	IsCapsLock	:= F_IsCapsLockOn()

	Sleep(v_SleepValue)	; sleep is always required after GetKeyState if there is more than one script running which touches keyboard hooks.
	v_Char := Char	;local variable to global variable
	if (IsCapsLock)
		SetStoreCapsLockMode(false)	;This is the only way which I know to stop CapsLock LED stop flashing on time of writing capital letters. 

	if (!IsAlpha(v_Char))
		F_SendNotAlphaChar(IsShiftDown)
	else
	{
		if (IsCapsLock)	;Shift reverses CapsLock. Trick: because "SetStoreCapsLockMode" influences Send (small letters are inverted), the Unicode characters are sended out.
			F_SendUnicode(!(IsShiftDown or IsShiftTapped))
		else if (IsUpper(v_Char)) and (!IsShiftDown) and (!IsShiftTapped)	;sent by another script without Shift, so Shift must not be sent, too: it could change also the next letter
			F_SendUnicode(true)
		else
			F_SendText((IsShiftDown or IsShiftTapped ? "+" : "") . v_Char)

		if (IsShiftTapped)
		{
			f_SPA := false
		,	v_Char := IsCapsLock ? StrLower(v_Char) : StrUpper(v_Char)	;the same letter which was sent, it can be changed into diacritic
		}
	}
	Critical("Off")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SendUnicode(IsCapital)	;send letter v_Char as Unicode character; this way it does not depend on CapsLock and its LED does not blink
{
	global	;assume-global mode of operation

	F_SendText(Format("{{}U+{:04x}{}}", Ord(IsCapital ? StrUpper(v_Char) : StrLower(v_Char))))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SetLastCharacter(NewChar, OldChar, *)	;message of another script, e.g. Hotstrings: OldChar (the last typed character, 0 = not known) was replaced on the screen by a text which ends with NewChar
{
	global	;assume-global mode of operation

	if (f_UseManager)	;the next key comes after this message
	{
		v_Char := Chr(NewChar)
		return
	}
	if (OldChar != 0) and !(v_Char == Chr(OldChar))	;the next character was typed in the meantime
		return
	v_Char := Chr(NewChar)
	if (f_SPA) and (f_Diacritics)	;Shift was already tapped, when the other script was still writing
		F_SendDiacritic()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SendNotAlphaChar(f_IfShiftDown)
{ 
	global	;assume-global mode of operation
	local	Key := v_Char
		,	IsSpecial := (v_Char != "") and InStr("{}^!+#", v_Char)	;characters which have special meaning for Send. On some keyboards they are entered without Shift, e.g. "#" and "+" on German one.

	if (IsSpecial)
		Key := "{" . v_Char . "}"

	;Blind: •SetStoreCapsLockMode is ignored; that is, the state of CapsLock is not changed.
	if (f_IfShiftDown)
		F_SendText("{Blind}" . (IsSpecial ? "" : "+") . Key)
	else if (f_SPA) and (f_Capital)
	{
		F_SendText("{Blind}" . "+" . Key)
		f_SPA := false
	,	v_CLCounter 	:= c_CLReset
	}
	else
		F_SendText("{Blind}" . Key)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_OKU(ih, VK, SC)	;On Key Up
{

	global	;assume-global mode of operation
	Critical("On")	;in order to protect against situation when after diacritic capital letter is entered from nowhere.
	; OutputDebug, % A_ThisFunc . A_Space . "B" . "`n"
	local	WhatWasUp := GetKeyName(Format("vk{:x}sc{:x}", VK, SC))
		,	IsShiftUp := (WhatWasUp = "LShift") or (WhatWasUp = "RShift")
		,	IsShiftLast := (v_WhatWasDown = "LShift") or (v_WhatWasDown = "RShift")	;Shift was pressed as the last one
	
	if (f_WasReset)
	{
		if (WhatWasUp = "LShift") or (WhatWasUp = "RShift")
		{
			v_WhatWasDown 	:= ""	
		,	f_WasReset 	:= false
		}
	}

	; OutputDebug, % A_ThisFunc . A_Space . "f_AOK_Down:" . f_AOK_Down . "`n"
	if (IsShiftUp)
		and (WhatWasUp = v_WhatWasDown)
		and (!f_AOK_Down)	;Any Other Key
	{
		f_SPA 	:= true	;Shift key (left or right) was Pressed Alone. When set, can be used together with next key press. Therefore it cannot be cleared before next key is pressed.
		; OutputDebug, % "f_SPA:" . f_SPA . A_Space . "v_Char:" . v_Char . "`n"
	}
	else if (IsShiftUp) or (!IsShiftLast)	;otherwise it is a key which was pressed before Shift and is released later (fast typing): it does not cancel the tap
	{
		f_SPA 		:= false
	,	v_CLCounter 	:= c_CLReset
	}	
	if (WhatWasUp = "LShift")
	{
		f_LShift := false
		if (!f_UseManager)
			F_SendText("{Blind}{LShift Up}")	;additional safety feature to prevent "auto-capitalization" 
	}	
	if (WhatWasUp = "RShift")
	{
		f_RShift := false
		if (!f_UseManager)
			F_SendText("{Blind}{RShift Up}") ;additional safety feature to prevent "auto-capitalization" 
	}	

	if (IsShiftUp)
		and (f_Diacritics)
		and (f_SPA)
		and (v_Char)
		{
			; OutputDebug, % "v_Char:" . v_Char . "`n"
			F_SendDiacritic()
		}

	if (IsShiftUp)
		and (f_CapsLock)
		and (f_SPA)	;Shift key (left or right) was Pressed Alone.
			F_CountShiftTaps()
	
	if (WhatWasUp = "LControl") or (WhatWasUp =  "RControl")
		or (WhatWasUp = "LAlt") or (WhatWasUp = "RAlt")
		or (WhatWasUp = "LWin") or (WhatWasUp = "RWin")
			f_AOK_Down		:= false	;Any Other Key

	if (WhatWasUp = "LWin") or (WhatWasUp = "RWin")
		f_WinPressed	:= false	;after Win + L this event is not received, so exception in F_OKD still works

	; OutputDebug, % A_ThisFunc . A_Space . WhatWasUp .  A_Space . "E" . "`n"
	Critical("Off")		
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_FlagReset()
{
	global	;assume-global mode of operation
	f_SPA			:= false
,	f_RShift 			:= false
,	f_LShift 			:= false
,	f_WinPressed 		:= false
,	f_AOK_Down		:= false
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CountShiftTaps()	;called when Shift was pressed alone and released
{
	global	;assume-global mode of operation
	local	CLLimit 	:= 3

	if (f_LShift) or (f_RShift)	;the other Shift is still down; concurrent pressing of both shifts is not recorded as single shift press
		return
	v_CLCounter++
	if (v_CLCounter = CLLimit)
	{
		f_IfCapsLock := !f_IfCapsLock
		F_SetCapsLock(f_IfCapsLock)
		F_Sound("*48")		;standard system sound, exclamation
		v_CLCounter	:= c_CLReset
	,	f_SPA 		:= false	;Shift Pressed Alone
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SendDiacritic()
{
	global	;assume-global mode of operation
	; OutputDebug, % A_ThisFunc . A_Space . "v_Char:" . v_Char . A_Space . "B" . "`n"
	local	index := 0
		,	value := ""

	for index, value in a_BaseKey
		if (value == v_Char)	;Case sensitive comparison
		{
			if (f_UseManager)
				F_ChangeText(1, F_GuiDecode(a_Diacritic[index]))
			else
				F_SendText("{BS}" . a_Diacritic[index])
			; F_DiacriticOutput(a_Diacritic[index])
			f_SPA 	:= false	;Shift Pressed Alone
		,	v_Char 	:= ""
			; OutputDebug, % A_ThisFunc . A_Space . "a_Diacritic[index]:" . a_Diacritic[index] . A_Space . "E" . "`n"
			break
		}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_UnpackIniFiles()	;examples of configuration are packed only into executable; returns false if there are none
{
	if (!A_IsCompiled)
		return false
	if (!DirExist("configuration"))
		DirCreate("configuration")
	FileInstall("configuration\Czech.ini", "configuration\Czech.ini")
	FileInstall("configuration\German1.ini", "configuration\German1.ini")
	FileInstall("configuration\German2.ini", "configuration\German2.ini")
	FileInstall("configuration\Norwegian.ini", "configuration\Norwegian.ini")
	FileInstall("configuration\Polish.ini", "configuration\Polish.ini")
	FileInstall("configuration\Slovakian1.ini", "configuration\Slovakian1.ini")
	FileInstall("configuration\Slovakian2.ini", "configuration\Slovakian2.ini")
	return true
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_InputArguments()
{
	global	;assume-global mode of operation
	local	n := 0, param := "", IniParam := "", Counter := 0, FileTemp := "", Answer := "", Folder := ""

	for n, param in A_Args
		if (InStr(param, ".ini", false))
			IniParam := param

	if (IniParam = "")
	{
		for Folder in ["", "configuration\"]	;next to the application and in the subfolder
			Loop Files, Folder . "*.ini"
			{
				Counter++
				if (Counter = 1)
					FileTemp := Folder . A_LoopFileName
			}
		if (Counter = 0)
		{
			if (F_MsgBox(c_MB_I_AsteriskInfo + 4, A_ScriptName, "There is no configuration (.ini) file in the folder:"
				. "`n`n"
				. A_WorkingDir
				. "`n`n"
				. "Would you like to create it now in the configuration window?") = "Yes")
			{
				F_GuiStart()
				if (v_ConfigIni != "")
					return
			}
			else if (F_UnpackIniFiles())
			{
				F_SelectConfig()	;one of examples
				return
			}
			F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "No .ini file is specified and no .ini files are found within application directory."
				. "`n`n"
				. "Exiting with error code 1 (no .ini file specified or found).")
			F_TrayTip("exits with code" . A_Space . "1")
			F_Exit(1)
			return
		}
		if (Counter = 1)
		{
			v_ConfigIni := FileTemp
			F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "Only one .ini file was found and application will read in configuration from that file:"
			. "`n`n"
			. v_ConfigIni)
			return
		}
		if (Counter > 1)
		{
			Answer := F_MsgBox(c_MB_I_AsteriskInfo + 4, A_ScriptName, "More than one .ini file was found in the following folder:"
				. "`n`n"
				. F_ConfigFolder()
				. "`n`n"
				. "Would you like to choose one of the .ini files manually now?")
			if (Answer = "No")
			{
				F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "Exiting with error code 1 (no .ini file specified or found).")
				F_TrayTip("exits with code" . A_Space . "1")
				F_Exit(1)
				return
			}
			if (Answer = "Yes")
				F_SelectConfig()
		}
	}	
	else
	{
		v_ConfigIni := (!FileExist(IniParam)) and (FileExist("configuration\" . IniParam)) ? "configuration\" . IniParam : IniParam	;e.g. "Polish.ini" from a shortcut which was made before the subfolder existed
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ApplySwitches()	;command line switches
{
	global	;assume-global mode of operation
	local	n := 0, param := ""

	for n, param in A_Args
	{
		if (InStr(param, "-scdisable", false))
			f_Capital := false

		if (InStr(param, "-sddisable", false))
			f_Diacritics := false

		if (InStr(param, "-sldisable", false))
			f_CapsLock := false
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_OutputEqualInputWarn()
{
	global	;assume-global mode of operation

	F_MsgBox(c_MB_I_Exclamation, A_ScriptName, "The output level (SendLevel) is equal or higher than input level (MinSendLevel)." . "`n"
	. "As a consequence this script will process characters in never ending self-loop." . "`n"
	. "No characters will be displayed on screen." . "`n"
	. "The input level (MinSendlevel) should be at least 1 level higher than output level (SendLevel)" . "`n"
	. "Change configuration settings from Tray menu." . "`n`n"
	. "You have been warned." . "`n`n"
	. "Output level (SendLevel)" . ":" . A_Space . c_OutputSL . "`n"
	. "Input level (MinSendLevel)" . ":" . A_Space . c_InputSL)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ReadIni()		;process Config.ini parameters
{
	global	;assume-global mode of operation
	local 	DiacriticSectionCounter 	:= 0
		,	Temp 				:= ""

	F_Validate_IniParam(&c_OutputSL, 		v_ConfigIni, "Global", "SendLevel")
	F_Validate_IniParam(&c_InputSL, 		v_ConfigIni, "Global", "MinSendLevel")
	if (c_OutputSL >= c_InputSL)
		F_OutputEqualInputWarn()

	F_Validate_IniParam(&f_ShiftFunctions, 	v_ConfigIni, "Global", "OverallStatus")
	F_Validate_IniParam(&f_Capital, 		v_ConfigIni, "Global", "ShiftCapital")
	F_Validate_IniParam(&f_Diacritics, 		v_ConfigIni, "Global", "ShiftDiacritics")
	F_Validate_IniParam(&f_CapsLock, 		v_ConfigIni, "Global", "ShiftCapsLock")

	DiacriticSectionCounter := F_CountDiacritics(v_ConfigIni)
	if (DiacriticSectionCounter = 0)
	{
		F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "The" . A_Space . v_ConfigIni . A_Space . "do not contain any valid section. Exiting with error code 2 (no recognized .ini file section).")
		F_TrayTip("exits with code" . A_Space . "2")
		F_Exit(2)
		return
	}
	
	a_BaseKey		:= []	;function can be called again for another file
,	a_Diacritic	:= []
	Loop DiacriticSectionCounter
    	{
		F_AddDiacritic("Diacritic" . A_Index, "BaseKey", "Diacritic")
		F_AddDiacritic("Diacritic" . A_Index, "ShiftBaseKey", "ShiftDiacritic")
	}
	F_LoadExcluded()
	F_FlagReset()
	SplitPath(v_ConfigIni, &Temp)
	F_TrayTip("is starting with" . A_Space . Temp)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_AddDiacritic(Section, KeyParameter, DiacriticParameter)	;pair without values is skipped, e.g. "q" → "@" in German1.ini has no capital version
{
	global	;assume-global mode of operation
	local	Key 		:= F_GuiDecode(IniRead(v_ConfigIni, Section, KeyParameter, ""))	;key which is not ASCII is written as a code, e.g. {U+00F6}
		,	Diacritic := IniRead(v_ConfigIni, Section, DiacriticParameter, "")

	if (Key != "") and (Diacritic != "")
	{
		a_BaseKey.Push(Key)
		a_Diacritic.Push(Diacritic)
	}
	else if (Diacritic != "")	;key without diacritic is correct, it is just not used
		F_MsgBox(c_MB_I_Exclamation, A_ScriptName, "Incomplete section" . A_Space . "[" . Section . "]" . A_Space . "of the file" . "`n"
			. v_ConfigIni . "`n`n"
			. "Parameter" . A_Space . KeyParameter . A_Space . "is missing or has no value, so" . A_Space . DiacriticParameter . A_Space . "will be ignored.")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Reload(*)
{
	if (A_IsCompiled)
		Run('"' . A_ScriptFullPath . '" /force')
	else
		Run('"' . A_AhkPath . '" /force "' . A_ScriptFullPath . '"')
	ExitApp()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Read_IniParam(&IniParam, IniFilename, Section, Parameter)
{
	global	;assume-global mode
	local	temp := ""

	temp := IniRead(IniFilename, Section, Parameter, "ERROR")
	if (temp != "ERROR") and (temp != "")
	{
		IniParam := temp
		return "correct"
	}	

	if (temp = "ERROR")
	{
		F_MsgBox(c_MB_I_Exclamation, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . "information"
			, "Problem with reading parameter" . A_Space . Parameter . A_Space . "from the file" . "`n"
			. IniFilename . "`n`n"
			. "ERROR was read" . "`n"
			. "Parameter is missing within Config.ini or file is corrupted.")
		return "ERROR"
	}
	if (temp = "")
	{
		F_MsgBox(c_MB_I_Exclamation, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . "information"
			, "Problem with reading parameter" . A_Space . Parameter . A_Space . "from the file" . "`n"
			. IniFilename . "`n`n"
			. "Parameter has no value.")
		return ""
	}	
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Validate_IniParam(&IniParam, IniFilename, Section, Parameter)
{
	global	;assume-global mode of operation
	local	temp := "", Written := false

	temp := F_Read_IniParam(&IniParam, IniFilename, Section, Parameter)
	if (temp = "ERROR") or (temp = "")
	{
		try
		{
			IniWrite(IniParam, IniFilename, Section, Parameter)
			Written := true
		}
		catch
			Written := false
		if (!Written)
		{
			F_MsgBox(c_MB_I_Exclamation, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . "error"
				, "Problem with writing parameter" . A_Space . Parameter . A_Space . "to the file" . "`n"
				. IniFilename . "`n`n"
				. "Non-existing or corrupted file."
				. "The following default value" . "`n`n"
				. IniParam . "`n"
				. "will be used.")
		}
		else
			F_MsgBox(c_MB_I_AsteriskInfo, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . "information"
				, "Default value of" . A_Space . Parameter . A_Space . "was written to the file" . "`n"
				. IniFilename . "`n`n"
				. "The following default value" . "`n`n"
				. IniParam . "`n"
				. "will be used.")
	}
}	
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -