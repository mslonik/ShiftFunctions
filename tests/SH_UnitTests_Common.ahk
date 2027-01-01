/*
	Purpose:		Common part of unit tests: runner, recorder of output (T_Spy) and helper functions.
	Notes:		Not to be run alone. It is included by SH_UnitTests.ahk and SH_UnitTests_Gui.ahk.
*/
#Requires AutoHotkey v2.0

; - - - - - - - - - - - - - - TEST FRAMEWORK - - - - - - - - - - - - - -
class T_Spy	;records output of ShiftFunctions.ahk
{
	Sent			:= ""		;everything what was sent, except of the additional "Shift Up"
	ShiftUps		:= ""
	Levels		:= ""		;SendLevel used for each Send
	Messages		:= []
	HookDuringBox	:= ""		;state of InputHook for each message
	Exits		:= []
	Suspended		:= false		;hotstrings and hotkeys are switched off, because an excluded program is active
	Answer		:= "Yes"		;answer to Yes / No questions
	FileToSelect	:= ""		;result of file selection window, empty = cancelled
	CapsLock		:= false
	FileToSave	:= ""		;result of file saving window, empty = cancelled

	OnSend(Text, Level)
	{
		if (InStr(Text, "Shift Up}"))
			this.ShiftUps .= Text
		else
			this.Sent .= Text
		this.Levels .= Level
	}
	OnMsgBox(Text)
	{
		global v_InputH
		this.Messages.Push(Text)
		this.HookDuringBox .= (IsObject(v_InputH) and v_InputH.InProgress) ? 1 : 0
		return this.Answer
	}
	Changes		:= ""		;InputHookManager: orders to change the text, "back|text|keys"
	ChangeResult	:= 1
	Catch		:= false		;InputHookManager: the next character is held back
	Restarted		:= ""
	OnChange(Back, Text, Keys)
	{
		this.Changes .= Back . "|" . Text . "|" . Keys . " "
		return this.ChangeResult
	}
	OnExit(Code)
	{
		this.Exits.Push(Code)
	}
}

class T_FakeHook	;stands for InputHook, so tests do not touch the real keyboard
{
	InProgress	:= false
	MinSendLevel	:= 0
	Start()
	{
		this.InProgress := true
	}
	Stop()
	{
		this.InProgress := false
	}
}

T_RunAll()
{
	global
	local Source := FileRead(A_ScriptFullPath), Pos := 1, M := "", Name, Start, Passed := 0, Failed := 0, Report := "", Line, e

	while (Pos := RegExMatch(Source, "`am)^(Test_\w+)\(\)", &M, Pos))
	{
		Pos += M.Len[0]
		Name := M[1]
		T_Checks := 0
		Start := A_TickCount
		T_SetUp()
		try
			%Name%()
		catch as e
			T_Failures.Push("error: " . e.Message . " " . e.Extra . " (" . e.What . ", line " . e.Line . ")")
		T_TearDown()
		if (T_Checks = 0)	;protection against tests which only seem to pass
			T_Failures.Push("nothing was checked")
		if (T_Failures.Length = 0)
		{
			Passed++
			Report .= "ok    " . Name . " (" . A_TickCount - Start . " ms)`n"
		}
		else
		{
			Failed++
			Report .= "FAIL  " . Name . " (" . A_TickCount - Start . " ms)`n"
			for Line in T_Failures
				Report .= "         " . Line . "`n"
		}
	}
	if (Passed + Failed = 0)
	{
		Failed := 1
		Report .= "FAIL  no tests were found in this file`n"
	}
	try DirDelete(T_Dir, true)
	Report .= "`nPassed: " . Passed . ", failed: " . Failed . "`n"
	try
		FileAppend(Report, "*", "UTF-8")
	catch	;no console: started by double click
		MsgBox(Report, A_ScriptName, Failed ? 48 : 64)
	ExitApp(Failed)
}

T_OnError(e, Mode)	;error outside of a test, e.g. in a function called by timer: finish instead of waiting for user
{
	try FileAppend("FAIL  unexpected error: " . e.Message . " " . e.Extra . " (" . e.What . ", line " . e.Line . " of " . e.File . ")`n", "*", "UTF-8")
	catch
		return 0	;no console: show standard window
	ExitApp(1)
}

T_SetUp()
{
	global
	T_Failures	:= []
	o_TestSpy		:= T_Spy()
	F_SetDefaults()
	v_InputH		:= T_FakeHook()
	A_Args		:= []
	SendLevel(0)
	DirCreate(T_Dir)
	SetWorkingDir(T_Dir)
}

T_TearDown()
{
	global
	if (IsObject(v_InputH))	;F_SetDefaults called by a test clears it
		v_InputH.Stop()
	if (IsObject(o_GuiPick))
		o_GuiPick.Destroy()
	if (IsObject(o_Gui))
		o_Gui.Destroy()
	if (IsObject(o_ExWindow))
		F_GuiExcludedClose()
	SetTimer(F_CheckTitle, 0)
	SetTimer(F_ShiftTimerElapsed, 0)
	SetWorkingDir(A_ScriptDir)
	try DirDelete(T_Dir . "\configuration", true)
	try FileDelete(T_Dir . "\*.*")	;only files; removing of the whole folder takes 0.5 s, so it is done once, at the end
}

T_Eq(Actual, Expected, What)
{
	global T_Failures, T_Checks
	T_Checks++
	if !(Actual == Expected)
		T_Failures.Push(What . ": expected [" . Expected . "], got [" . Actual . "]")
}

T_Has(Text, Part, What)
{
	global T_Failures, T_Checks
	T_Checks++
	if (!InStr(Text, Part, true))
		T_Failures.Push(What . ": [" . Part . "] not found in [" . SubStr(Text, 1, 200) . "]")
}

T_Down(Key)
{
	F_OKD("", GetKeyVK(Key), GetKeySC(Key))
}

T_Up(Key)
{
	F_OKU("", GetKeyVK(Key), GetKeySC(Key))
}

T_MDown(Key)	;the same keys as they come from InputHookManager
{
	F_ManagerKeyDown(GetKeyVK(Key), GetKeySC(Key), 1)
}

T_MUp(Key)
{
	F_ManagerKeyUp(GetKeyVK(Key), GetKeySC(Key))
}

T_MTap(Key)
{
	T_MDown(Key), T_MUp(Key)
}

T_MType(Key, Char := "", IsHeld := false)	;if the character is held back, InputHookManager reports only the character
{
	if (!IsHeld)
		T_MDown(Key)
	F_ManagerChar(Char = "" ? Key : Char, false)
	if (!IsHeld)
		T_MUp(Key)
}

T_Tap(Key)	;key which does not produce a character
{
	T_Down(Key)
	T_Up(Key)
}

T_Type(Key, Char := "")	;the same order as for InputHook: key down, character, key up
{
	T_Down(Key)
	F_OCD("", Char = "" ? Key : Char)
	T_Up(Key)
}

T_Hotstring(Name)
{
	F_Hotstring(":*:" . Name)
}

T_Polish()	;two diacritics are enough for tests
{
	global
	a_BaseKey		:= ["a", "A", "l", "L"]
	a_Diacritic	:= ["{U+0105}", "{U+0104}", "{U+0142}", "{U+0141}"]
}

T_Ini(Name, Settings := "", Diacritic := true)	;create .ini file, return its full path
{
	Defaults := {OverallStatus: 1, ShiftCapital: 1, ShiftDiacritics: 1, ShiftCapsLock: 1, SendLevel: 1, MinSendLevel: 2}
	Text := "[Global]`n"
	if (IsObject(Settings))
		for Key, Value in Settings.OwnProps()
			Defaults.%Key% := Value
	for Key, Value in Defaults.OwnProps()
		Text .= Key . "=" . Value . "`n"
	if (Diacritic)
		Text .= "[Diacritic1]`nBaseKey=a`nDiacritic={U+0105}`nShiftBaseKey=A`nShiftDiacritic={U+0104}`n"
	FileAppend(Text, T_Dir . "\" . Name, "UTF-8-RAW")	;without BOM, otherwise the first section is not recognized by Windows
	return T_Dir . "\" . Name
}

T_IniValue(File, Key, Section := "Global")
{
	return IniRead(File, Section, Key, "ERROR")
}

T_MenuText(Position)	;text of the Tray menu item
{
	Text := Buffer(1000, 0)
	DllCall("GetMenuStringW", "Ptr", A_TrayMenu.Handle, "UInt", Position - 1, "Ptr", Text, "Int", 400, "UInt", 0x400)
	return StrGet(Text, "UTF-16")
}

T_Menu()	;states displayed in Tray menu: overall, Capital, Diacritics, CapsLock, e.g. "1111"
{
	Result := ""
	for Position in [1, 3, 4, 5]
		Result .= InStr(T_MenuText(Position), "`tENABLED") ? 1 : InStr(T_MenuText(Position), "`tDISABLED") ? 0 : "?"
	return Result
}

T_IsChecked(SubMenu, Position)
{
	return (DllCall("GetMenuState", "Ptr", SubMenu.Handle, "UInt", Position - 1, "UInt", 0x400, "UInt") & 8) ? 1 : 0
}

