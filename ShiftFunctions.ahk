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
#SingleInstance, 	force			; Only one instance of this script may run at a time!
#NoEnv  							; Recommended for performance and compatibility with future AutoHotkey releases.
#Warn  	     					; Enable warnings to assist with detecting common errors.
#Requires, 		AutoHotkey v1.1.34+ ; Displays an error and quits if a version requirement is not met.
#KeyHistory, 		150				; For debugging purposes.
#LTrim							; Omits spaces and tabs at the beginning of each line. This is primarily used to allow the continuation section to be indented. Also, this option may be turned on for multiple continuation sections by specifying #LTrim on a line by itself. #LTrim is positional: it affects all continuation sections physically beneath it.

FileEncoding, 		UTF-8			; Sets the default encoding for FileRead, FileReadLine, Loop Read, FileAppend, and FileOpen(). Unicode UTF-16, little endian byte order (BMP of ISO 10646). Useful for .ini files which by default are coded as UTF-16. https://docs.microsoft.com/pl-pl/windows/win32/intl/code-page-identifiers?redirectedfrom=MSDN
SetBatchLines, 	-1				; -1 = never sleep (i.e. have the script run at maximum speed).
SendMode,			Input			; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir, 	%A_ScriptDir%		; Ensures a consistent starting directory.
;Testing: Alt+Tab, , asdf Shift+Home, Ąsi

; - - - - - - - - - - - - - - - - Executable section, beginning - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
AppVersion			:= "1.3.19"
;@Ahk2Exe-Let 				U_AppVersion=%A_PriorLine~U)^(.+"){1}(.+)".*$~$2% ; Keep these lines together
;Overrides the custom EXE icon used for compilation
;@Ahk2Exe-SetCopyright 		GNU GPL 3.x
;@Ahk2Exe-SetDescription 	Shift pushed and released after some letters replaces them with Polish diacritics.
;@Ahk2Exe-SetProductName 	Original script name: %A_ScriptName%
;@Ahk2Exe-SetCompanyName  	http://mslonik.pl
;@Ahk2Exe-SetFileVersion 	%U_AppVersion%
;@Ahk2Exe-SetVersion 		%U_AppVersion%
;@Ahk2Exe-SetMainIcon		imageres_122.ico 		;c:\Windows\System32\imageres.dll 

FileInstall, LICENSE, 			LICENSE, 			false	;false = not overwrite if already exists	
FileInstall, ShiftFunctions.ahk, 	ShiftFunctions.ahk, false	;false = not overwrite if already exists
FileInstall, Czech.ini, 			Czech.ini,		false	;false = not overwrite if already exists
FileInstall, German1.ini, 		German1.ini,		false	;false = not overwrite if already exists
FileInstall, German2.ini, 		German2.ini,		false	;false = not overwrite if already exists
FileInstall, Norwegian.ini,		Norwegian.ini,		false	;false = not overwrite if already exists
FileInstall, Polish.ini, 		Polish.ini, 		false	;false = not overwrite if already exists
FileInstall, Slovakian1.ini,		Slovakian1.ini,	false	;false = not overwrite if already exists
FileInstall, Slovakian2.ini,		Slovakian2.ini,	false	;false = not overwrite if already exists
FileInstall, README.md, 			README.md,		false	;false = not overwrite if already exists
; - - - - - - - - - - - - - - - - Executable section, end - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

o_TestSpy := ""			;set only by SH_UnitTests.ahk: object which records output instead of sending it
F_SetDefaults()			;set all global variables to their default values
F_CheckDuplicates()		;check if there are running .ahk or .exe copies of this script in paraller
F_Startup()				;read configuration, prepare Tray menu and start InputHook
;end of initialization section

; - - - - - - - - - - - - - - GLOBAL HOTSTRINGS: BEGINNING- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
:*:sfhelp/::		;stands for: Shift functions help
	F_Help()
return

:*:sfsave/::
	F_Save()
return

:*:sfreload/::		;stands for: Shift functions reload (synonym of restart)
:*:sfrestart/::     ;stands for: Shift functions restart (synonym of reload)
	F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, A_ScriptName . A_Space . "will be restarted!")
	Reload
return

:*:sfstop/::
:*:sfquit/::
:*:sfexit/::
	F_TrayTip("exits with code" . A_Space . "0")
	F_Exit(0)
return

:*:sfswitch/::
:*:sftoggle/:: 
	F_Toggle()
return

:*:sfstatus/::
:*:sfstate/::
	F_Status()
return

:*:sfenable/::
	F_sfendis(WhatToDo := true)
return

:*:sfdisable/::
	F_sfendis(WhatToDo := false)
return

:*:sfdtoggle/::
	F_sfparamToggleH(WhichVariable := "f_Diacritics", FunctionName := "Diacritics")
return

:*:sfddisable/::
	F_sfparamendis(WhatNext := false, WhichVariable := "f_Diacritics", FunctionName := "Diacritics")
return

:*:sfdenable/::
	F_sfparamendis(WhatNext := true, WhichVariable := "f_Diacritics", FunctionName := "Diacritics")
return

:*:sfctoggle/::
	F_sfparamToggleH(WhichVariable := "f_Capital", FunctionName := "Capital")
return

:*:sfcdisable/::
	F_sfparamendis(WhatNext := false, WhichVariable := "f_Capital", FunctionName := "Capital")
return

:*:sfcenable/::
	F_sfparamendis(WhatNext := true, WhichVariable := "f_Capital", FunctionName := "Capital")
return

:*:sfltoggle/::
	F_sfparamToggleH(WhichVariable := "f_CapsLock", FunctionName := "CapsLock")
return

:*:sfldisable/::
	F_sfparamendis(WhatNext := false, WhichVariable := "f_CapsLock", FunctionName := "CapsLock")
return

:*:sflenable/::
	F_sfparamendis(WhatNext := true, WhichVariable := "f_CapsLock", FunctionName := "CapsLock")
return
; - - - - - - - - - - - - - - GLOBAL HOTSTRINGS: END- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

; - - - - - - - - - - - - - - GLOBAL HOTKEYS: BEGINNING- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
~LButton::	;not sure if this is necessary, but is should also not spoil anything
~RButton::
~MButton::
	F_FlagReset()
	v_Char := ""	;necessary for the scenario: user's text string is finished with potential diacritic letter, user clicks somewhere and then <shift d><shift u> produces diacritic. It should not.
return

~+WheelUp::	;scrolling with shift pressed down, e.g. in draw.io application; unfortunatelly I don't know how to make it possible with touchpad and "two fingers" scrolling on ThinkPad laptops.
~+WheelDown::
	v_CLCounter := -1	;it will be incremented by +1 to 0 by function F_CapsLock
return
; - - - - - - - - - - - - - - GLOBAL HOTKEYS: END- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

; - - - - - - - - - - - - - - DEFINITIONS OF FUNCTIONS: BEGINNING- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SetDefaults()	;default values of all global variables; called also by SH_UnitTests.ahk before each test
{
	global	;assume-global mode of operation

	v_Char 			:= ""	;global variable, character pressed (main area of keyboard)
,	f_Char			:= false	;global flag, set when printable character was pressed down (and not yet released).
,	f_AChar			:= false	;global flag, set when artificial (hook) key is pressed down (and not yet released).
,	f_SPA 			:= false	;global flag, set when any Shift key (left or right) was Pressed Alone.
,	f_ShiftDown		:= false	;global flag, set by F_OKD when any Shift key is pressed
,	f_ControlPressed	:= false	;global flag, set when any Control key (left or right) was pressed.
,	f_AltPressed		:= false	;global flag, set when any Alt key (left or right) was pressed.
,	f_WinPressed		:= false	;global flag, set when any Windows key (left or right) was pressed.
,	f_AOK_Down		:= false	;global flag AOK = Any Other Key
,	f_ShiftFunctions	:= true	;global flag, state of InputHook
,	f_Capital			:= true	;global flag: enable / disable function Shift Capital
,	f_Diacritics		:= true	;global flag: enable / disable function Shift Diacritics
,	f_CapsLock		:= true	;global flag: enable / disable function Shift CapsLock
,	c_MB_I_AsteriskInfo	:= 64	;global constant: used for MessageBox functions to show Info icon with single sound
,	c_MB_I_Exclamation	:= 48	;global constant: MsgBox icon
,	c_MB_B_YesNo		:= 4		;global constant: MsgBox button, Yes / No
,	a_BaseKey 		:= []	;global array: ordinary letters and capital ordinary letters
,	a_Diacritic		:= []	;global array: diacritic letters and capital diacritic letters
,	v_InputH			:= ""	;global object, InputHook
,	v_OpenWindows		:= 0		;global variable, how many windows of this script (MsgBox, file selection) wait for user
,	v_ConfigIni		:= ""	;global variable, stores filename of current Config.ini, e.g. Polish.ini.
,	v_Undo			:= ""	;global variable, stores last character pressed by user before F_Diacritic or F_Capital were in action
,	v_CLCounter 		:= 0		;global variable, CapsLock counter
,	c_CLReset			:= 0		;global constant: CapsLock counter reset 
,	c_OutputSL		:= 1		;global constant: value for SendLevel, which is feedback for other scripts
,	c_NominalSL		:= 0		;global constant: nominal / default value for SendLevel
,	f_LShift			:= false	;global flag, set when Left Shift is pressed down
,	f_RShift			:= false	;global flag, set when Right Shift is pressed down
,	c_InputSL			:= 2		;global constant: default value for InputHook (MinSendLevel)
,	f_SDCD			:= false	;global flag: Shift (S) is down (D) and Character (C) is down (D)
,	v_WhatWasDown		:= ""	;global variable, name of key which was pressed down
,	f_WasReset		:= false	;global flag: Shift key memory reset (to reset v_CLCounter)
,	f_ShiftTimeout		:= false	;global flag: timer is running
,	c_Buffer			:= {}	;global character object buffer
,	v_SleepValue		:= 0		;global value for sleep in F_OCD
,	c_TimeDS			:= 100	;global time to elapse before double shift in miliseconds
,	f_IfCapsLock		:= F_IsCapsLockOn()	;global toggle state of CapsLock 
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_Startup()
{
	global	;assume-global mode of operation

	F_InputArguments()		;choose configuration (.ini) file
	F_ReadIni()			;read configuration (.ini) file
	F_ApplySwitches()		;command line switches are more important than .ini file
	F_InitiateInputHook()	;InputHook and Tray menu are the last ones, because they depend on configuration
	F_MenuTray()			;initialize Tray menu
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
; Wrappers: the only places where this script acts on the outside world. SH_UnitTests.ahk sets o_TestSpy to record these actions instead of performing them.
F_SendText(Text)
{
	global	;assume-global mode of operation

	SendLevel, % c_OutputSL	;each thread starts with the default value, so change made from Tray menu has to be applied here
	if (IsObject(o_TestSpy))
		o_TestSpy.OnSend(Text, A_SendLevel)
	else
		Send, % Text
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
F_MsgBox(Options, Title, Text)	;returns "Yes" or "No" if there are such buttons
{
	global	;assume-global mode of operation
	local	Answer := ""

	F_PauseInput()
	if (IsObject(o_TestSpy))
		Answer := o_TestSpy.OnMsgBox(Text)
	else
	{
		MsgBox, % Options, % Title, % Text
		IfMsgBox, Yes
			Answer := "Yes"
		IfMsgBox, No
			Answer := "No"
	}
	F_ResumeInput()
	return Answer
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_TrayTip(Text)
{
	global	;assume-global mode of operation

	if (!IsObject(o_TestSpy))
		TrayTip, % A_ScriptName, % Text, 5, 1
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_Sound(FileName)
{
	global	;assume-global mode of operation

	if (!IsObject(o_TestSpy))
		SoundPlay, % FileName
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_Exit(Code)
{
	global	;assume-global mode of operation

	if (IsObject(o_TestSpy))
		o_TestSpy.OnExit(Code)
	else
		ExitApp, % Code
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_SelectFile()	;returns full path or empty string if user cancelled
{
	global	;assume-global mode of operation
	local	FileName := ""

	if (IsObject(o_TestSpy))
		return o_TestSpy.FileToSelect
	F_PauseInput()
	FileSelectFile, FileName, , % A_ScriptDir, % A_ScriptName . A_Space . "Select one *.ini file:", *.ini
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
		SetCapsLockState, % State
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_CheckDuplicates()	;Checks if second instance of script or executable isn't running
{
	global	;assume-global mode of operation
	local	IfExistSF_exe 	:= false
		,	IfExistSF_ahk 	:= false
		,	ScriptNoExt	:= SubStr(A_ScriptName, 1, -4)
		,	PID			:= DllCall("GetCurrentProcessId")

	Process, Exist, ShiftFunctions.exe	
	if (ErrorLevel != 0) and (ErrorLevel != PID)	;name of the process is returned in ErrorLevel variable if it is different than 0
		IfExistSF_exe := true
	IfExistSF_ahk := F_IsScriptRunning("ShiftFunctions.ahk")	;name of the process is AutoHotkey*.exe, so it cannot be found by "Process, Exist"

	if (IfExistSF_exe) or (IfExistSF_ahk)
	{
		F_MsgBox(c_MB_I_Exclamation, A_ScriptName
			, "Second running instance of " . A_Space . ScriptNoExt . " detected:" . "`n"
			. (IfExistSF_exe ? ScriptNoExt . ".exe" : ScriptNoExt . ".ahk"))
	}	
	; OutputDebug, % "IfExistSF_exe:" . IfExistSF_exe . A_Space . "IfExistSF_ahk:" . IfExistSF_ahk . "`n"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_IsScriptRunning(ScriptName)	;checks if not compiled script is running as another process. On purpose not assume-global because of the pseudo-array.
{
	DetectHiddenWindows, On	;main window of a script is hidden
	WinGet, Window, List, ahk_class AutoHotkey
	Loop, %Window%
	{
		WinGetTitle, Title, % "ahk_id" . Window%A_Index%
		WinGet, WindowPID, PID, % "ahk_id" . Window%A_Index%
		if (InStr(Title, "\" . ScriptName . " - AutoHotkey")) and (WindowPID != DllCall("GetCurrentProcessId"))
			return true
	}
	return false
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_Save()
{
	global	;assume-globa mode of operation

	; OutputDebug, % "v_ConfigIni:" . A_Space . v_ConfigIni . A_Space . "f_ShiftFunctions:" . A_Space . f_ShiftFunctions .  "`n"
	IniWrite, % f_ShiftFunctions, 	% v_ConfigIni, Global, OverallStatus
	if (ErrorLevel)
		F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "Problem with saving parameter" . A_Space . "overall status" . A_Space . "to the file" . "`n"
			. v_ConfigIni)
	IniWrite, % f_Capital, 			% v_ConfigIni, Global, ShiftCapital
	if (ErrorLevel)
		F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "Problem with saving parameter" . A_Space . "shift capital" . A_Space . "to the file" . "`n"
			. v_ConfigIni)
	IniWrite, % f_Diacritics, 		% v_ConfigIni, Global, ShiftDiacritics
	if (ErrorLevel)
		F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "Problem with saving parameter" . A_Space . "shift diacritics" . A_Space . "to the file" . "`n"
			. v_ConfigIni)
	IniWrite, % f_CapsLock, 			% v_ConfigIni, Global, ShiftCapsLock
	if (ErrorLevel)
		F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "Problem with saving parameter" . A_Space . "shift capslock" . A_Space . "to the file" . "`n"
			. v_ConfigIni)

	F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "Your settings is saved to" . "`n`n"
		. v_ConfigIni . "`n`n"
		. "Overall status:"		. A_Tab . (f_ShiftFunctions 	? "enabled" : "disabled") . "`n"
		. "Shift Capital:"		. A_Tab . (f_Capital		? "enabled" : "disabled") . "`n"
		. "Shift Diacritics"	. A_Tab . (f_Diacritics		? "enabled" : "disabled") . "`n"
		. "Shift CapsLock"		. A_Tab . (f_CapsLock		? "enabled" : "disabled") . "`n")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Help()
{
	global	;assume-globa mode of operation
	F_MsgBox(c_MB_I_AsteriskInfo, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . "information", "Application hotstrings" . "." . A_Space . "All of them are ""immediate execute"" (*)" . "`n"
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
F_sfparamToggle(ItemName, ItemPos, MenuName)
{
	global	;assume-globa mode of operation

	Switch ItemPos
	{
		Case 3:
			f_Capital := !f_Capital
			if (f_Capital)	;function can work only if InputHook is running
				F_SetOverallStatus(true)
			F_MenuRefresh()
			F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "function Shift" . A_Space . "Capital" . ":"  . A_Tab . (f_Capital ? "ENABLED" : "DISABLED"))
		Case 4:
			f_Diacritics := !f_Diacritics
			if (f_Diacritics)	;function can work only if InputHook is running
				F_SetOverallStatus(true)
			F_MenuRefresh()
			F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "function Shift" . A_Space . "Diacritics" . ":"  . A_Tab . (f_Diacritics ? "ENABLED" : "DISABLED"))
		Case 5:
			f_CapsLock := !f_CapsLock
			if (f_CapsLock)	;function can work only if InputHook is running
				F_SetOverallStatus(true)
			F_MenuRefresh()
			F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName, "function Shift" . A_Space . "CapsLock" . ":"  . A_Tab . (f_CapsLock ? "ENABLED" : "DISABLED"))
	}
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

	%WhichVariable% := WhatNext
	if (WhatNext)	;function can work only if InputHook is running
		F_SetOverallStatus(true)
	F_MenuRefresh()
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
		. "function Shift CapsLock:" . A_Tab . 		(f_CapsLock ? "ENABLED" : "DISABLED"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Toggle()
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
F_Capital()
; F_Capital(ByRef v_Char)
{
	global	;assume-global mode of operation
	; OutputDebug, % A_ThisFunc . A_Space . "B" . A_Space . "v_Char:" . v_Char . "`n"
	Switch v_Char
	{
		Case "``":
			F_SendText("~")
		Case "1":
			F_SendText("{!}")
		Case "2":
			F_SendText("@")
		Case "3":
			F_SendText("{#}")
		Case "4":
			F_SendText("$")
		Case "5":
			F_SendText("%")
		Case "6":
			F_SendText("{^}")
		Case "7":
			F_SendText("&")
		Case "8":
			F_SendText("*")
		Case "9":
			F_SendText("(")
		Case "0":
			F_SendText(")")
		Case "-":
			F_SendText("_")
		Case "=":
			F_SendText("{+}")
		Case "[":
			F_SendText("{{}")	;alternative: SendRaw, `b{
		Case "]":
			F_SendText("{}}")	;alternative: SendRaw, `b}
		Case "\":
			F_SendText("|")
		Case ";":
			F_SendText(":")
		Case "'":
			F_SendText("""")
		Case ",":
			F_SendText("<")
		Case ".":
			F_SendText(">")
		Case "/":
			F_SendText("?")
		Default:
			; OutputDebug, % "v_Char:" . v_Char . "|" . "`n"
			v_Char := Format("{:U}", v_Char)
			F_SendText(v_Char)
	}
	F_FlagReset()
	v_CLCounter 	:= c_CLReset
	; OutputDebug, % A_ThisFunc . A_Space . "v_Char:" . v_Char .  "E" . "`n"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_MenuTray()
{
	global	;assume-global mode of operation
	
	Menu, Tray, Icon, imageres.dll, 123     ; this line will turn the H icon into a small red a letter-looking thing.
    	Menu, Tray, Add, 		% A_ScriptName . A_Space . "status:" . A_Tab . 	(f_ShiftFunctions ? "ENABLED" : "DISABLED"), F_Toggle
    	Menu, Tray, Default, 	% A_ScriptName . A_Space . "status:" . A_Tab . 	(f_ShiftFunctions ? "ENABLED" : "DISABLED")
    	Menu, Tray, Add ; To add a menu separator line, omit all three parameters. To put your menu items on top of the standard menu items (after adding your own menu items) run Menu, Tray, NoStandard followed by Menu, Tray, Standard.
	Menu, Tray, Add, 		% "function Shift Capital:" . A_Tab . 			(f_Capital ? "ENABLED" : "DISABLED"),		F_sfparamToggle
	Menu, Tray, Add, 		% "function Shift Diacritics:" . A_Tab . 		(f_Diacritics ? "ENABLED" : "DISABLED"),	F_sfparamToggle
	Menu, Tray, Add, 		% "function Shift CapsLock:" . A_Tab . 			(f_CapsLock ? "ENABLED" : "DISABLED"),		F_sfparamToggle
	Menu, Tray, Add
	Menu, MinSendLevelSubm,	Add, 0,																		F_SetMinSendLevel
	Menu, MinSendLevelSubm,	Add, 1,																		F_SetMinSendLevel
	Menu, MinSendLevelSubm,	Add, 2,																		F_SetMinSendLevel
	Menu, MinSendLevelSubm,	Add, 3,																		F_SetMinSendLevel
	Menu, Tray, 			Add,	% "Input (MinSendLevel) value",												:MinSendLevelSubm
	Menu, MinSendLevelSubm, 	Check, 	% c_InputSL
	Menu, SendLevelSumbmenu,	Add, 0,																		F_SetSendLevel
	Menu, SendLevelSumbmenu,	Add, 1,																		F_SetSendLevel
	Menu, SendLevelSumbmenu,	Add, 2,																		F_SetSendLevel
	Menu, SendLevelSumbmenu,	Add, 3,																		F_SetSendLevel
	Menu, Tray,		 	Add, % "Output (SendLevel) value",													:SendLevelSumbmenu
	Menu, SendLevelSumbmenu, Check, 	% c_OutputSL
	Menu, Tray, Add
	Menu, Tray, Add,		% "loaded .ini file" . A_Tab .				v_ConfigIni,							F_ChangeConfig
	Menu, Tray, Add,		Hotstrings,																	F_Help
	Menu, Tray, Add,		Save configuration to current .ini file,											F_Save
	Menu, Tray, Add, 		About…,																		F_About
    	Menu, Tray, Add ; To add a menu separator line, omit all three parameters. To put your menu items on top of the standard menu items (after adding your own menu items) run Menu, Tray, NoStandard followed by Menu, Tray, Standard.
    	Menu, Tray, NoStandard
    	Menu, Tray, Standard
	Menu, Tray, Add,		Reload,																		F_Reload
    	Menu, Tray, Tip, % A_ScriptName ; Changes the tray icon's tooltip.
	F_MenuRefresh()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_MenuRefresh()	;show current state of variables in Tray menu. Menu items are found by position (n&), so position must be updated here if order in F_MenuTray is changed.
{
	global	;assume-global mode of operation
	local	FileName := ""

	SplitPath, v_ConfigIni, FileName
	Menu, Tray, Rename, 1&,	% A_ScriptName . A_Space . "status:" . A_Tab . 	(f_ShiftFunctions ? "ENABLED" : "DISABLED")
	Menu, Tray, Rename, 3&,	% "function Shift Capital:" . A_Tab . 			(f_Capital ? "ENABLED" : "DISABLED")
	Menu, Tray, Rename, 4&,	% "function Shift Diacritics:" . A_Tab . 		(f_Diacritics ? "ENABLED" : "DISABLED")
	Menu, Tray, Rename, 5&,	% "function Shift CapsLock:" . A_Tab . 			(f_CapsLock ? "ENABLED" : "DISABLED")
	Menu, Tray, Rename, 10&,	% "loaded .ini file" . A_Tab . FileName
	Loop, 4		;number of positions within both submenus
	{
		Menu, SendLevelSumbmenu,	% (A_Index - 1 = c_OutputSL) ? "Check" : "UnCheck", % A_Index - 1
		Menu, MinSendLevelSubm,	% (A_Index - 1 = c_InputSL) ? "Check" : "UnCheck", % A_Index - 1
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_SetSendLevel(ItemName)
{
	global	;assume-global mode of operation
	
	Loop, 4		;number of positions within the SendLevelSumbmenu
	{
		if (A_Index - 1 = ItemName)
		{
			Menu, SendLevelSumbmenu, Check, 	% A_Index - 1
			c_OutputSL := A_Index - 1
			IniWrite, % c_OutputSL, 	% v_ConfigIni, Global, SendLevel
		}
		else
			Menu, SendLevelSumbmenu, UnCheck, 	% A_Index - 1
	}
	SendLevel, % c_OutputSL
	; OutputDebug, % "c_OutputSL:" . c_OutputSL . A_Space . "SendLevel:" . A_SendLevel . "`n"

	if (c_OutputSL >= c_InputSL)
		F_OutputEqualInputWarn()
}	
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SetMinSendLevel(ItemName)
{
	global	;assume-global mode of operation

	Loop, 4		;number of positions within the SendLevelSumbmenu
	{
		if (A_Index - 1 = ItemName)
		{
			Menu, MinSendLevelSubm, Check, 	% A_Index - 1
			c_InputSL 			:= A_Index - 1
		,	v_InputH.MinSendLevel 	:= c_InputSL
			IniWrite, % c_InputSL, 	% v_ConfigIni, Global, MinSendLevel
		}
		else
			Menu, MinSendLevelSubm, UnCheck, 	% A_Index - 1
	}
	v_InputH.MinSendLevel 	:= c_InputSL	
	; OutputDebug, % "c_InputSL:" . c_InputSL . A_Space . "MinSendLevel:" . v_InputH.MinSendLevel . "`n"
	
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
F_ChangeConfig()	;from Tray menu, when application is already running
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
	v_ConfigIni := FileName
	F_ReadIni()
	v_InputH.MinSendLevel := c_InputSL
	F_SetOverallStatus(f_ShiftFunctions)
	F_MenuRefresh()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_CountDiacritics(FileName)	;number of sections [Diacritic1], [Diacritic2]…
{
	Counter := 0
	Loop, Read, % FileName
		if (InStr(A_LoopReadLine, "[Diacritic"))
			Counter++
	return Counter
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_About()
{
	global	;assume-global mode of operation
	F_MsgBox(c_MB_I_AsteriskInfo, A_ScriptName
		, "`n`n"
		. "
	( RTrim0 ; Turns off the omission of spaces and tabs from the end of each line.
	Author:      	Maciej Słojewski (🐘, mslonik, http://mslonik.pl)
	Purpose:     	Use Shift key(s) for various purposes.
	Version:		
	)" . AppVersion . "`n`n"
	. "
	(
	Description: 	3 functions:

	Shift: Diacritics, when Shift key is pressed and released after character which has diacritic representation, that letter is replaced with diacritic character.

	Shift: Capital, when Shift is pressed and released before character, that character is replaced with capital character.

	Shift: CapsLock, when Shift is pressed and released three times, CapsLock is toggled.

	License:     	GNU GPL v.3
	Notes:		Run this script as the first one, before any Hotstring definition (static or dynamic). Save this file as UTF-8 with BOM. To cancel Shift behaviour press either Control, Esc or even Backspace.
	)")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Empty()	;dummy function useful for test purposes
{}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_InitiateInputHook()	;why InputHook: to process triggerstring tips.
{
	global	;assume-global mode of operation

	; OutputDebug, % "c_InputSL:" . c_InputSL . "`n"
	v_InputH 				:= InputHook("L0 E")	;I3 to not feed back this script; V to show pressed keys; L0 as only last char is analysed
,	v_InputH.MinSendLevel 	:= c_InputSL
,	v_InputH.OnChar 		:= Func("F_OCD")
,	v_InputH.OnKeyDown		:= Func("F_OKD")
,	v_InputH.OnKeyUp 		:= Func("F_OKU")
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
F_ShiftTimeout()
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
		SetTimer, F_ShiftTimeout, Off
		f_ShiftTimeout := false
	,	f_WasReset	:= true
	,	v_Char		:= ""
		F_Sound("*16")	;future: add option to choose behavior (play sound or not, how long to play sound, what sound) and to define time to wait for reset scenario
		; OutputDebug, % "concurrent" . "`n"
	}
	else
	{
		; OutputDebug, % "Before SetTimer" . "`n"
		SetTimer, F_ShiftTimeout, % "-" . TtElapse	;start timer, one time only
		f_ShiftTimeout := true					;timer is running
		; OutputDebug, % "After SetTimer" . A_Space . "f_ShiftTimeout:" . f_ShiftTimeout . "`n"
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_OKD(ih, VK, SC)	;On Key Down. This function is run as the first one. If character is pressed, then the order is: F_OKD → F_OCD → F_OKU.
{
	global		;assume-global mode of operation
	Critical, On	;This function starts as the first one (prior to "On Character Down"), but unfortunately can be interrupted by it. To prevent it Critical command is applied.

	v_WhatWasDown 	:= GetKeyName(Format("vk{:x}sc{:x}", VK, SC)) 
	; OutputDebug, % A_ThisFunc . A_Space . "v_WhatWasDown:" . v_WhatWasDown . A_Space . "B" . "`n"
	
	if (f_WinPressed) and (A_PriorKey = "l")	;This condition is valid only after unlocking of Windows (# + L to lock). There is phenomena that after unlocking F_OCD is inactive untill mouse is clicked or Windows key is pressed. Don't know why it is so, but this conditions solves the issue.
	{
		v_Char 		:= A_PriorKey		;OutputDebug, % "Exception!" . "`n"
		F_FlagReset()
	}	

	Switch v_WhatWasDown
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
		Case "LControl", "RControl":
			f_ControlPressed 	:= true
		,	f_AOK_Down		:= true	;Any Other Key	
		Case "LAlt", "RAlt":
			f_AltPressed 		:= true
		,	f_AOK_Down		:= true	;Any Other Key	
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
		Default:
			f_Char 		:= true
		,	f_ShiftDown 	:= false
		,	f_ShiftUp		:= false	
	}
	; OutputDebug, % A_ThisFunc . A_Space . v_WhatWasDown . A_Space . "E" . "`n"
	Critical, Off
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_OCD(ih, Char)	;On Character Down; this function can interrupt "On Key Down"
{	;This function detects only "characters" according to AutoHotkey rules, no: modifiers (Shifts, Controls, Alts, Windows), function keys, Backspace, PgUp, PgDn, Ins, Home, Del, End ; yes: Esc, Space, Enter, Tab and all aphanumeric keys. How keyboard works: some keys have two layer meaning, where Shift is used to call another character from another layer. Example: basic layer 3, shift layer #. Another example: Ins and Shift+Ins do not produce character, but act differently; Shift + Ins must be preserved.
	global	;assume-global mode of operation
	Critical, On
	local 	f_IfShiftDown	:= GetKeyState("Shift","P")		;if <shift> is down physically
		,	f_IfCapsLock	:= F_IsCapsLockOn()	;if CapsLock is "on"
		,	IsAlpha 		:= true

	if (f_RShift) or (f_LShift) ;if previous function (F_OKD) detected pressed shift (left or right)  
		f_IfShiftDown	:= true
	Sleep, % v_SleepValue	; sleep is always required after GetKeyState if there is more than one script running which touches keyboard hooks.
	v_Char := Char	;local variable to global variable
	; OutputDebug, % A_ThisFunc . A_Space . "v_Char:" . v_Char . "`n"
	if v_Char is Alpha
		IsAlpha := true
	else
		IsAlpha := false

	if (f_IfCapsLock)	;if CapsLock is "on"
	{
		SetStoreCapsLockMode, Off	;This is the only way which I know to stop CapsLock LED stop flashing on time of writing capital letters. 
		if v_Char is Alpha	;alphabetic character
		{
			if (!f_IfShiftDown) and (!f_SPA or !f_Capital)	;SPA = Shift Pressed Alone; if function Shift Capital is disabled, Shift Pressed Alone has no meaning; if CapsLock is on and shift is not pressed before or is not pressed currently.
			{
				F_CapitalUnicode()	;trick: because "SetStoreCapsLockMode" influences Send (small letters are inverted), the Unicode characters are sended out. 
				Critical, Off
				return
			}	

			if (f_IfShiftDown)	;if Shift is pressed down 
			{
				F_SmallUnicode()	;trick: because "SetStoreCapsLockMode" influences Send (small letters are inverted), the Unicode characters are sended out. 
				Critical, Off
				return
			}	

			if (f_Capital) 
				and (f_SPA)	;SPA = Shift Pressed Alone
			{
				F_SmallUnicode()	;trick: because "SetStoreCapsLockMode" influences Send (small letters are inverted), the Unicode characters are sended out. 
				f_SPA := false
				Critical, Off
				return
			}
		}
		else	;not alphabetic character
		{
			F_SendNotAlphaChar(f_IfShiftDown)
			Critical, Off
			return
		}	
		
	}
	else	;CapsLock is off
	{
		; OutputDebug, % "CapsLock is off" . "`n"
		if v_Char is Alpha
		{
			if (!f_IfShiftDown) and (!f_SPA or !f_Capital)	;SPA = Shift Pressed Alone; if function Shift Capital is disabled, Shift Pressed Alone has no meaning
			{
				F_SendText(v_Char)
				; OutputDebug, % "(!f_IfShiftDown) and (!f_SPA):" . v_Char . "`n"
				Critical, Off
				return
			}	
			if (f_IfShiftDown)	;logic must be reversed if Shift key is pressed.
			{
				F_SendText("+" . v_Char)
				; OutputDebug, % "f_IfShiftDown:" . v_Char . "`n"
				Critical, Off
				return
			}	
			if (f_Capital) 
				and (f_SPA)	;SPA = Shift Pressed Alone
			{
				F_SendText("+" . v_Char)
				f_SPA := false
			,	v_Char := Format("{:U}", v_Char)	;convert v_Char to capital letter
				; OutputDebug, % "f_Capital:" . v_Char . "`n"
				Critical, Off
				return
			}
		}	
		else	;not alphabetic character
		{
			F_SendNotAlphaChar(f_IfShiftDown)
			Critical, Off
			return
		}	  
	}
	; OutputDebug, % A_ThisFunc . A_Space . v_Char . A_Space . "E" . "`n"
	Critical, Off
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SmallUnicode()
{
	global	;assume-global mode of operation

	Switch v_Char				;This is the only way which I know to get rid of blinking CapsLock
	{	;Blind: •SetStoreCapsLockMode is ignored; that is, the state of CapsLock is not changed.
		Case "A":	F_SendText("{U+0061}")	;a
		Case "B":	F_SendText("{U+0062}")	;b
		Case "C":	F_SendText("{U+0063}")	;c
		Case "D":	F_SendText("{U+0064}")	;d
		Case "E":	F_SendText("{U+0065}")	;e
		Case "F":	F_SendText("{U+0066}")	;f
		Case "G":	F_SendText("{U+0067}")	;g
		Case "H":	F_SendText("{U+0068}")	;h
		Case "I":	F_SendText("{U+0069}")	;i
		Case "J":	F_SendText("{U+006a}")	;j
		Case "K":	F_SendText("{U+006b}")	;k
		Case "L":	F_SendText("{U+006c}")	;l
		Case "M":	F_SendText("{U+006d}")	;m
		Case "N":	F_SendText("{U+006e}")	;n
		Case "O":	F_SendText("{U+006f}")	;o
		Case "P":	F_SendText("{U+0070}")	;p
		Case "Q":	F_SendText("{U+0071}")	;q
		Case "R":	F_SendText("{U+0072}")	;r
		Case "S":	F_SendText("{U+0073}")	;s
		Case "T":	F_SendText("{U+0074}")	;t
		Case "U":	F_SendText("{U+0075}")	;u
		Case "V":	F_SendText("{U+0076}")	;v
		Case "W":	F_SendText("{U+0077}")	;w
		Case "X":	F_SendText("{U+0078}")	;x
		Case "Y":	F_SendText("{U+0079}")	;y
		Case "Z":	F_SendText("{U+007a}")	;z
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CapitalUnicode()
{
	global	;assume-global mode of operation

	Switch v_Char				;This is the only way which I know to get rid of blinking CapsLock
	{	;Blind: •SetStoreCapsLockMode is ignored; that is, the state of CapsLock is not changed.
		Case "A":	F_SendText("{U+0041}")	;A
		Case "B":	F_SendText("{U+0042}")	;B
		Case "C":	F_SendText("{U+0043}")	;C
		Case "D":	F_SendText("{U+0044}")	;D
		Case "E":	F_SendText("{U+0045}")	;E
		Case "F":	F_SendText("{U+0046}")	;F
		Case "G":	F_SendText("{U+0047}")	;G
		Case "H":	F_SendText("{U+0048}")	;H
		Case "I":	F_SendText("{U+0049}")	;I
		Case "J":	F_SendText("{U+004a}")	;J
		Case "K":	F_SendText("{U+004b}")	;K
		Case "L":	F_SendText("{U+004c}")	;L
		Case "M":	F_SendText("{U+004d}")	;M
		Case "N":	F_SendText("{U+004e}")	;N
		Case "O":	F_SendText("{U+004f}")	;O
		Case "P":	F_SendText("{U+0050}")	;P
		Case "Q":	F_SendText("{U+0051}")	;Q
		Case "R":	F_SendText("{U+0052}")	;R
		Case "S":	F_SendText("{U+0053}")	;S
		Case "T":	F_SendText("{U+0054}")	;T
		Case "U":	F_SendText("{U+0055}")	;U
		Case "V":	F_SendText("{U+0056}")	;V
		Case "W":	F_SendText("{U+0057}")	;W
		Case "X":	F_SendText("{U+0058}")	;X
		Case "Y":	F_SendText("{U+0059}")	;Y
		Case "Z":	F_SendText("{U+005a}")	;Z
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SendNotAlphaChar(f_IfShiftDown)
{ 
	global	;assume-global mode of operation
	local	Key := v_Char
		,	IsSpecial := InStr("{}^!+#", v_Char)	;characters which have special meaning for Send. On some keyboards they are entered without Shift, e.g. "#" and "+" on German one.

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
	Critical, On	;in order to protect against situation when after diacritic capital letter is entered from nowhere.
	; OutputDebug, % A_ThisFunc . A_Space . "B" . "`n"
	local	WhatWasUp := GetKeyName(Format("vk{:x}sc{:x}", VK, SC))
	
	if (f_WasReset)
	{
		if (WhatWasUp = "LShift") or (WhatWasUp = "RShift")
		{
			v_WhatWasDown 	:= ""	
		,	f_WasReset 	:= false
		}
	}

	; OutputDebug, % A_ThisFunc . A_Space . "f_AOK_Down:" . f_AOK_Down . "`n"
	if ((WhatWasUp = "LShift") or (WhatWasUp = "RShift"))
		and (WhatWasUp = v_WhatWasDown)
		and (!f_AOK_Down)	;Any Other Key
	{
		f_SPA 	:= true	;Shift key (left or right) was Pressed Alone. When set, can be used together with next key press. Therefore it cannot be cleared before next key is pressed.
		; OutputDebug, % "f_SPA:" . f_SPA . A_Space . "v_Char:" . v_Char . "`n"
	}
	else
	{
		f_SPA 		:= false
	,	v_CLCounter 	:= c_CLReset
	}	
	if (WhatWasUp = "LShift")
	{
		f_LShift := false
		F_SendText("{Blind}{LShift Up}")	;additional safety feature to prevent "auto-capitalization" 
	}	
	if (WhatWasUp = "RShift")
	{
		f_RShift := false
		F_SendText("{Blind}{RShift Up}") ;additional safety feature to prevent "auto-capitalization" 
	}	

	if (f_Diacritics)
		and (f_SPA)
		and (v_Char)
		{
			; OutputDebug, % "v_Char:" . v_Char . "`n"
			F_Diacritics()
		}

	if (f_CapsLock)
		and (f_SPA)	;Shift key (left or right) was Pressed Alone.
			F_CapsLock(WhatWasUp)
	
	if (WhatWasUp = "LControl") or (WhatWasUp =  "RControl")
		or (WhatWasUp = "LAlt") or (WhatWasUp = "RAlt")
		or (WhatWasUp = "LWin") or (WhatWasUp = "RWin")
			f_AOK_Down		:= false	;Any Other Key

	if (WhatWasUp = "LWin") or (WhatWasUp = "RWin")
		f_WinPressed	:= false	;after Win + L this event is not received, so exception in F_OKD still works

	; OutputDebug, % A_ThisFunc . A_Space . WhatWasUp .  A_Space . "E" . "`n"
	Critical, Off		
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_FlagReset()
{
	global	;assume-global mode of operation
	f_Char			:= false
,	f_ControlPressed 	:= false
,	f_SPA			:= false
,	f_RShift 			:= false
,	f_LShift 			:= false
,	f_WinPressed 		:= false
,	f_AltPressed 		:= false
,	f_AOK_Down		:= false
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CapsLock(WhatWasUp)
{
	global	;assume-global mode of operation
	local	CLLimit 	:= 3
		,	CapsLockState := false
	; OutputDebug, % A_ThisFunc .  "`n"
	if (WhatWasUp = "LShift") or (WhatWasUp = "RShift")
	{
		if (WhatWasUp = "LShift") and (f_RShift)	;concurrent pressing of both shifts is not recorder as single shift press
			return
		if (WhatWasUp = "RShift") and (f_LShift)
			return
		v_CLCounter++
	}
	else
	{
		v_CLCounter := c_CLReset
		return
	}
	; OutputDebug, % "CLCounter:" . A_Space . v_CLCounter . "`n"
	if (v_CLCounter = CLLimit)
	{
		if (f_IfCapsLock)
		{
			F_SetCapsLock(false)
			f_IfCapsLock := false
		}
		else
		{
			F_SetCapsLock(true)
			f_IfCapsLock := true
		}	
		; SetCapsLockState, % !GetKeyState("CapsLock", "T") 
		; Sleep, % v_SleepValue		;sleep is required by function GetKeyState to correctly update: "Systems with unusual keyboard drivers might be slow to update the state of their keys". Surprisingly 1 ms seems to be ok.
		F_Sound("*48")		;standard system sound, exclamation
		v_CLCounter	:= c_CLReset
	,	f_SPA 		:= false	;Shift Pressed Alone
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Diacritics()
; F_Diacritics(ByRef v_Char)
{
	global	;assume-global mode of operation
	; OutputDebug, % A_ThisFunc . A_Space . "v_Char:" . v_Char . A_Space . "B" . "`n"
	local	index := 0
		,	value := ""

	for index, value in a_BaseKey
		if (value == v_Char)	;Case sensitive comparison
		{
			F_SendText("{BS}" . a_Diacritic[index])
			; F_DiacriticOutput(a_Diacritic[index])
			v_Undo 	:= v_Char
		,	f_SPA 	:= false	;Shift Pressed Alone
		,	v_Char 	:= ""
			; OutputDebug, % A_ThisFunc . A_Space . "a_Diacritic[index]:" . a_Diacritic[index] . A_Space . "E" . "`n"
			break
		}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_InputArguments()
{
	global	;assume-global mode of operation
	local	n := 0, param := "", IniParam := "", Counter := 0, FileTemp := "", Answer := ""

	for n, param in A_Args
		if (InStr(param, ".ini", false))
			IniParam := param

	if (IniParam = "")
	{
		if (FileExist("*.ini"))
			Loop, Files, *.ini
			{
				Counter++
				if (Counter = 1)
					FileTemp := A_LoopFileName
			}
		if (Counter = 0)
		{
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
				. A_ScriptDir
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
		v_ConfigIni := IniParam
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

	F_Validate_IniParam(c_OutputSL, 		v_ConfigIni, "Global", "SendLevel")
	F_Validate_IniParam(c_InputSL, 		v_ConfigIni, "Global", "MinSendLevel")
	if (c_OutputSL >= c_InputSL)
		F_OutputEqualInputWarn()

	F_Validate_IniParam(f_ShiftFunctions, 	v_ConfigIni, "Global", "OverallStatus")
	F_Validate_IniParam(f_Capital, 		v_ConfigIni, "Global", "ShiftCapital")
	F_Validate_IniParam(f_Diacritics, 		v_ConfigIni, "Global", "ShiftDiacritics")
	F_Validate_IniParam(f_CapsLock, 		v_ConfigIni, "Global", "ShiftCapsLock")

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
	Loop, %DiacriticSectionCounter%
    	{
		F_AddDiacritic("Diacritic" . A_Index, "BaseKey", "Diacritic")
		F_AddDiacritic("Diacritic" . A_Index, "ShiftBaseKey", "ShiftDiacritic")
	}
	F_FlagReset()
	SplitPath, v_ConfigIni, Temp
	F_TrayTip("is starting with" . A_Space . Temp)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_AddDiacritic(Section, KeyParameter, DiacriticParameter)	;pair without values is skipped, e.g. "q" → "@" in German1.ini has no capital version
{
	global	;assume-global mode of operation
	local	Key := "", Diacritic := ""

	IniRead, Key, 		% v_ConfigIni, % Section, % KeyParameter, 		% A_Space	;A_Space = empty default value
	IniRead, Diacritic, % v_ConfigIni, % Section, % DiacriticParameter, 	% A_Space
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
F_Reload()
{
	if A_IsCompiled
	    Run "%A_ScriptFullPath%" /force
	else
	    Run "%A_AhkPath%" /force "%A_ScriptFullPath%"
	ExitApp
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Read_IniParam(ByRef IniParam, IniFilename, Section, Parameter)
{
	global	;assume-global mode
	local	temp := ""

	IniRead, temp, % IniFilename, % Section, % Parameter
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
F_Validate_IniParam(ByRef IniParam, IniFilename, Section, Parameter)
{
	global	;assume-global mode of operation
	local	temp := ""

	temp := F_Read_IniParam(IniParam, IniFilename, Section, Parameter)
	if (temp = "ERROR") or (temp = "")
	{
		IniWrite, % IniParam, % IniFilename, % Section, % Parameter
		if (ErrorLevel)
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