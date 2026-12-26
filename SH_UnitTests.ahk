/*
	Purpose:		Unit tests of ShiftFunctions.ahk (Test Driven Development).
	How to run:	Double click this file (summary is shown in a window) or from command line:
				"C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe" /ErrorStdOut SH_UnitTests.ahk | more
	Exit code:	Number of failed tests, 0 = everything is fine.
	How it works:	ShiftFunctions.ahk is included at the end, so its functions are real, but its initialization is never run.
				The object o_TestSpy records everything what would be sent, displayed or closed. No key is really pressed.
	New test:		Add function Test_Something() without parameters. It is found and run automatically. First see it fail, then change ShiftFunctions.ahk.
	Not covered:	F_Reload() and hotstrings sfreload/, sfrestart/ (they restart the process), real keyboard hook. See TESTS.md.
	Notes:		Save this file as UTF-8 with BOM. Don't type during the test run (it takes a few seconds).
*/
#Requires AutoHotkey v2.0
#SingleInstance Force
FileEncoding("UTF-8")

AppVersion	:= "test"
o_TestSpy		:= ""
T_Failures	:= []	;failures of the current test
T_Checks		:= 0		;number of checks done by the current test
T_Dir		:= A_Temp . "\SH_UnitTests_" . DllCall("GetCurrentProcessId")
OnError(T_OnError)
T_RunAll()
ExitApp()	;never reached, T_RunAll exits

; - - - - - - - - - - - - - - TEST FRAMEWORK - - - - - - - - - - - - - -
class T_Spy	;records output of ShiftFunctions.ahk
{
	Sent			:= ""		;everything what was sent, except of the additional "Shift Up"
	ShiftUps		:= ""
	Levels		:= ""		;SendLevel used for each Send
	Messages		:= []
	HookDuringBox	:= ""		;state of InputHook for each message
	Exits		:= []
	Answer		:= "Yes"		;answer to Yes / No questions
	FileToSelect	:= ""		;result of file selection window, empty = cancelled
	CapsLock		:= false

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
	SetTimer(F_ShiftTimerElapsed, 0)
	SetWorkingDir(A_ScriptDir)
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

; - - - - - - - - - - - - - - F_OCD: LETTERS - - - - - - - - - - - - - -
Test_Letter_NoShift()
{
	global
	T_Type("a")
	T_Eq(o_TestSpy.Sent, "a", "sent")
}

Test_Letter_ShiftHeld()
{
	global
	T_Down("LShift")
	T_Type("a", "A")
	T_Up("LShift")
	T_Eq(o_TestSpy.Sent, "+A", "sent")
	T_Eq(f_SPA, 0, "shift was not pressed alone")
}

Test_Letter_ShiftTapped()
{
	global
	T_Tap("LShift")
	T_Type("a")
	T_Type("a")
	T_Eq(o_TestSpy.Sent, "+aa", "only the first letter is capital")
}

Test_Letter_RightShiftTapped()
{
	global
	T_Tap("RShift")
	T_Type("a")
	T_Eq(o_TestSpy.Sent, "+a", "sent")
}

Test_Letter_CapsLock()
{
	global
	o_TestSpy.CapsLock := true
	T_Type("a", "A")
	T_Eq(o_TestSpy.Sent, "{U+0041}", "sent")
}

Test_Letter_CapsLock_ShiftHeld()
{
	global
	o_TestSpy.CapsLock := true
	T_Down("LShift")
	T_Type("a", "a")
	T_Up("LShift")
	T_Eq(o_TestSpy.Sent, "{U+0061}", "sent")
}

Test_Letter_CapsLock_ShiftTapped()
{
	global
	o_TestSpy.CapsLock := true
	T_Tap("LShift")
	T_Type("a", "A")
	T_Eq(o_TestSpy.Sent, "{U+0061}", "sent")
}

Test_Letter_CapitalDisabled_ShiftTapped()	;plan no. 1
{
	global
	f_Capital := false
	T_Tap("LShift")
	T_Type("a")
	T_Eq(o_TestSpy.Sent, "a", "letter must not be lost")
}

Test_Letter_CapitalDisabled_CapsLock_ShiftTapped()	;plan no. 1
{
	global
	f_Capital := false
	o_TestSpy.CapsLock := true
	T_Tap("LShift")
	T_Type("a", "A")
	T_Eq(o_TestSpy.Sent, "{U+0041}", "letter must not be lost")
}

Test_Letter_CapitalDisabled_ShiftHeld()
{
	global
	f_Capital := false
	T_Down("LShift")
	T_Type("a", "A")
	T_Up("LShift")
	T_Eq(o_TestSpy.Sent, "+A", "ordinary Shift still works")
}

Test_CapitalUnicode_AllLetters()
{
	global
	local Expected := ""
	Loop 26
	{
		v_Char := Chr(96 + A_Index)	;small letters on purpose: Switch must ignore case
		F_CapitalUnicode()
		Expected .= Format("{{}U+{:04x}{}}", 64 + A_Index)
	}
	T_Eq(o_TestSpy.Sent, Expected, "A-Z")
}

Test_SmallUnicode_AllLetters()
{
	global
	local Expected := ""
	Loop 26
	{
		v_Char := Chr(96 + A_Index)
		F_SmallUnicode()
		Expected .= Format("{{}U+{:04x}{}}", 96 + A_Index)
	}
	T_Eq(o_TestSpy.Sent, Expected, "a-z")
}

; - - - - - - - - - - - - - - F_SendNotAlphaChar: OTHER CHARACTERS - - - - - - - - - - - - - -
Test_Digit_NoShift()
{
	global
	T_Type("1")
	T_Eq(o_TestSpy.Sent, "{Blind}1", "sent")
}

Test_Digit_ShiftHeld()
{
	global
	T_Down("LShift")
	T_Type("1", "!")
	T_Up("LShift")
	T_Eq(o_TestSpy.Sent, "{Blind}{!}", "sent")
}

Test_Digit_ShiftTapped()
{
	global
	T_Tap("LShift")
	T_Type("1")
	T_Type("1")
	T_Eq(o_TestSpy.Sent, "{Blind}+1{Blind}1", "only the first one is shifted")
}

Test_Digit_CapitalDisabled_ShiftTapped()	;plan no. 2
{
	global
	f_Capital := false
	T_Tap("LShift")
	T_Type("1")
	T_Eq(o_TestSpy.Sent, "{Blind}1", "digit must not be shifted")
}

Test_Digit_CapsLock()
{
	global
	o_TestSpy.CapsLock := true
	T_Type("1")
	T_Eq(o_TestSpy.Sent, "{Blind}1", "CapsLock does not influence digits")
}

Test_SpecialCharacters_ShiftHeld()
{
	global
	local i, Char
	for i, Char in ["{", "}", "^", "!", "+", "#"]
	{
		v_Char := Char
		F_SendNotAlphaChar(true)
	}
	T_Eq(o_TestSpy.Sent, "{Blind}{{}{Blind}{}}{Blind}{^}{Blind}{!}{Blind}{+}{Blind}{#}", "sent")
}

Test_SpecialCharacters_NoShift()	;no. 15: e.g. "#" and "+" are entered without Shift on German keyboard, "{" with AltGr
{
	global
	local i, Char
	for i, Char in ["{", "}", "^", "!", "+", "#"]
	{
		v_Char := Char
		F_SendNotAlphaChar(false)
	}
	T_Eq(o_TestSpy.Sent, "{Blind}{{}{Blind}{}}{Blind}{^}{Blind}{!}{Blind}{+}{Blind}{#}", "sent")
}

Test_SpecialCharacters_ShiftTapped()	;no. 15
{
	global
	f_SPA := true
	v_Char := "#"
	F_SendNotAlphaChar(false)
	T_Eq(o_TestSpy.Sent, "{Blind}+{#}", "sent")
	T_Eq(f_SPA, 0, "f_SPA")
}

; - - - - - - - - - - - - - - F_SendDiacritic - - - - - - - - - - - - - -
Test_Diacritic_Small()
{
	global
	T_Polish()
	T_Type("a")
	T_Tap("LShift")
	T_Eq(o_TestSpy.Sent, "a{BS}{U+0105}", "sent")
	T_Eq(v_Char, "", "v_Char is cleared")
	T_Eq(v_Undo, "a", "v_Undo")
}

Test_Diacritic_Capital()
{
	global
	T_Polish()
	T_Tap("LShift")
	T_Type("a")
	T_Tap("LShift")
	T_Eq(o_TestSpy.Sent, "+a{BS}{U+0104}", "sent")
}

Test_Diacritic_NextLetterIsNotCapital()
{
	global
	T_Polish()
	T_Type("a")
	T_Tap("LShift")
	T_Type("l")
	T_Eq(o_TestSpy.Sent, "a{BS}{U+0105}l", "sent")
}

Test_Diacritic_LetterWithoutDiacritic()
{
	global
	T_Polish()
	T_Type("b")
	T_Tap("LShift")
	T_Type("a")
	T_Eq(o_TestSpy.Sent, "b+a", "Shift works as Shift Capital")
}

Test_Diacritic_Disabled()
{
	global
	T_Polish()
	f_Diacritics := false
	T_Type("a")
	T_Tap("LShift")
	T_Eq(o_TestSpy.Sent, "a", "sent")
}

Test_Diacritic_CancelledByOtherKeys()	;plan no. 3
{
	global
	local i, Key
	for i, Key in ["Escape", "Insert", "Delete", "Backspace", "Home", "End", "PgUp", "PgDn", "Up", "Down", "Left", "Right", "Enter", "F1", "F12"]
	{
		T_Polish()
		o_TestSpy.Sent := ""
		F_FlagReset()
		T_Type("a")
		T_Tap(Key)
		T_Tap("LShift")
		T_Eq(o_TestSpy.Sent, "a", "after " . Key)
	}
}

; - - - - - - - - - - - - - - F_OKD, F_OKU: MODIFIERS - - - - - - - - - - - - - -
Test_ShiftTap_SetsAndSafelyReleasesShift()
{
	global
	T_Down("LShift")
	T_Eq(f_LShift, 1, "f_LShift when down")
	T_Up("LShift")
	T_Eq(f_LShift, 0, "f_LShift when up")
	T_Eq(f_SPA, 1, "f_SPA")
	T_Tap("RShift")
	T_Eq(o_TestSpy.ShiftUps, "{Blind}{LShift Up}{Blind}{RShift Up}", "additional release")
}

Test_ShiftWithOtherModifier_IsNotAlone()
{
	global
	local i, Key
	for i, Key in ["LControl", "RControl", "LAlt", "RAlt", "LWin", "RWin"]
	{
		T_Down(Key)
		T_Tap("LShift")
		T_Eq(f_SPA, 0, "f_SPA with " . Key)
		T_Up(Key)
		T_Eq(f_AOK_Down, 0, "f_AOK_Down after " . Key)
	}
}

Test_WinFlag_ClearedOnRelease()	;plan no. 4
{
	global
	local i, Key
	for i, Key in ["LWin", "RWin"]
	{
		T_Down(Key)
		T_Eq(f_WinPressed, 1, Key . " down")
		T_Up(Key)
		T_Eq(f_WinPressed, 0, Key . " up")
	}
}

Test_FlagReset()
{
	global
	f_Char := f_ControlPressed := f_SPA := f_RShift := f_LShift := f_WinPressed := f_AltPressed := f_AOK_Down := true
	F_FlagReset()
	T_Eq(f_Char + f_ControlPressed + f_SPA + f_RShift + f_LShift + f_WinPressed + f_AltPressed + f_AOK_Down, 0, "sum of flags")
}

Test_BothShifts_ResetMemory()
{
	global
	T_Polish()
	T_Type("a")
	T_Down("LShift")
	T_Down("RShift")
	T_Up("LShift")
	T_Up("RShift")
	T_Eq(o_TestSpy.Sent, "a", "no diacritic")
	T_Eq(f_SPA, 0, "f_SPA")
	T_Eq(v_CLCounter, 0, "v_CLCounter")
}

Test_BothShifts_SlowlyAreNotReset()
{
	global
	T_Down("LShift")
	F_ShiftTimerElapsed()	;the same what timer does after 100 ms
	T_Eq(f_ShiftTimeout, 0, "f_ShiftTimeout")
	T_Down("RShift")
	T_Eq(f_WasReset, 0, "f_WasReset")
}

Test_CheckIfTimeElapsed_StartsTimer()
{
	global
	f_LShift := true
	F_CheckIfTimeElapsed(20)
	T_Eq(f_ShiftTimeout, 1, "timer is running")
	Sleep(100)
	T_Eq(f_ShiftTimeout, 0, "timer has elapsed")
}

; - - - - - - - - - - - - - - F_CountShiftTaps - - - - - - - - - - - - - -
Test_CapsLock_ThreeTaps()
{
	global
	T_Tap("LShift")
	T_Tap("LShift")
	T_Eq(o_TestSpy.CapsLock, 0, "after 2 taps")
	T_Tap("LShift")
	T_Eq(o_TestSpy.CapsLock, 1, "after 3 taps")
	Loop 3
		T_Tap("RShift")
	T_Eq(o_TestSpy.CapsLock, 0, "after next 3 taps")
}

Test_CapsLock_CounterClearedByLetter()
{
	global
	T_Tap("LShift")
	T_Tap("LShift")
	T_Type("b")
	T_Tap("LShift")
	T_Eq(o_TestSpy.CapsLock, 0, "CapsLock")
}

Test_CapsLock_Disabled()
{
	global
	f_CapsLock := false
	Loop 3
		T_Tap("LShift")
	T_Eq(o_TestSpy.CapsLock, 0, "CapsLock")
}

Test_CapsLock_AlreadyOnAtStart()	;plan no. 5
{
	global
	o_TestSpy.CapsLock := true
	F_SetDefaults()
	Loop 3
		T_Tap("LShift")
	T_Eq(o_TestSpy.CapsLock, 0, "the first 3 taps switch it off")
}

Test_CapsLock_Key()	;state is read before it is changed by the system
{
	global
	T_Down("CapsLock")
	T_Eq(f_IfCapsLock, 1, "f_IfCapsLock")
}

; - - - - - - - - - - - - - - F_SendCapital - - - - - - - - - - - - - -
Test_Capital_AllCharacters()
{
	global
	local i, Pair
	for i, Pair in [["``","~"],["1","{!}"],["2","@"],["3","{#}"],["4","$"],["5","%"],["6","{^}"],["7","&"],["8","*"],["9","("],["0",")"],["-","_"],["=","{+}"],["[","{{}"],["]","{}}"],["\","|"],[";",":"],["'",'"'],[",","<"],[".",">"],["/","?"],["a","A"]]
	{
		o_TestSpy.Sent := ""
		v_Char := Pair[1]
		F_SendCapital()
		T_Eq(o_TestSpy.Sent, Pair[2], Pair[1])
	}
}

; - - - - - - - - - - - - - - START-UP AND CONFIGURATION - - - - - - - - - - - - - -
Test_Startup_Default()
{
	global
	A_Args := [T_Ini("a.ini")]
	F_Startup()
	T_Eq(o_TestSpy.Messages.Length, 0, "no messages")
	T_Eq(o_TestSpy.Exits.Length, 0, "no exit")
	T_Eq(v_InputH.InProgress, 1, "InputHook")
	T_Eq(v_InputH.MinSendLevel, 2, "MinSendLevel")
	T_Eq(T_Menu(), "1111", "menu")
	T_Eq(a_BaseKey[1] . a_Diacritic[1] . a_BaseKey[2] . a_Diacritic[2], "a{U+0105}A{U+0104}", "diacritics")
}

Test_Startup_MenuShowsFileName()	;plan no. 6
{
	global
	A_Args := [T_Ini("a.ini")]
	F_Startup()
	T_Has(T_MenuText(10), "a.ini", "menu item")
}

Test_Startup_OverallStatusDisabled()	;plan no. 6
{
	global
	A_Args := [T_Ini("a.ini", {OverallStatus: 0})]
	F_Startup()
	T_Eq(v_InputH.InProgress, 0, "InputHook")
	T_Eq(T_Menu(), "0111", "menu")
}

Test_Startup_FunctionsDisabled()	;plan no. 6
{
	global
	A_Args := [T_Ini("a.ini", {ShiftCapital: 0, ShiftDiacritics: 0, ShiftCapsLock: 0})]
	F_Startup()
	T_Eq(f_Capital . f_Diacritics . f_CapsLock, "000", "flags")
	T_Eq(T_Menu(), "1000", "menu")
}

Test_Startup_SendLevels()
{
	global
	A_Args := [T_Ini("a.ini", {SendLevel: 0, MinSendLevel: 3})]
	F_Startup()
	T_Eq(c_OutputSL . c_InputSL, "03", "levels")
	T_Eq(v_InputH.MinSendLevel, 3, "InputHook")
	T_Eq(T_IsChecked(o_MenuSendLevel, 1) . T_IsChecked(o_MenuSendLevel, 2), "10", "SendLevel menu")
	T_Eq(T_IsChecked(o_MenuMinSendLevel, 3) . T_IsChecked(o_MenuMinSendLevel, 4), "01", "MinSendLevel menu")
}

Test_Startup_WarnsAboutLoop()
{
	global
	A_Args := [T_Ini("a.ini", {SendLevel: 2, MinSendLevel: 2})]
	F_Startup()
	T_Has(o_TestSpy.Messages[1], "never ending self-loop", "warning")
}

Test_Startup_Switches()	;plan no. 7
{
	global
	local i, Case_
	for i, Case_ in [["-scdisable", "011"], ["-sddisable", "101"], ["-sldisable", "110"]]
	{
		F_SetDefaults()
		A_Args := [Case_[1], T_Ini(i . ".ini")]
		F_Startup()
		T_Eq(f_Capital . f_Diacritics . f_CapsLock, Case_[2], Case_[1])
		v_InputH.Stop()
	}
}

Test_Startup_SwitchAfterIniFile()	;plan no. 7
{
	global
	local File := T_Ini("a.ini")
	T_Ini("b.ini")
	A_Args := [File, "-scdisable"]
	F_InputArguments()
	T_Eq(v_ConfigIni, File, "v_ConfigIni")
	T_Eq(o_TestSpy.Messages.Length, 0, "no questions")
}

Test_InputArguments_NoIniFile()
{
	global
	F_InputArguments()
	T_Eq(o_TestSpy.Exits[1], 1, "exit code")
}

Test_InputArguments_OneIniFile()
{
	global
	T_Ini("only.ini")
	F_InputArguments()
	T_Eq(v_ConfigIni, "only.ini", "v_ConfigIni")
}

Test_InputArguments_ManyIniFiles_Yes()
{
	global
	T_Ini("a.ini")
	o_TestSpy.FileToSelect := T_Ini("b.ini")
	F_InputArguments()
	T_Eq(v_ConfigIni, o_TestSpy.FileToSelect, "v_ConfigIni")
	T_Eq(o_TestSpy.Exits.Length, 0, "no exit")
}

Test_InputArguments_ManyIniFiles_No()
{
	global
	T_Ini("a.ini"), T_Ini("b.ini")
	o_TestSpy.Answer := "No"
	F_InputArguments()
	T_Eq(o_TestSpy.Exits[1], 1, "exit code")
}

Test_SelectConfig_CancelledAtStart()
{
	global
	F_SelectConfig()
	T_Eq(o_TestSpy.Exits[1], 1, "exit code")
}

Test_ReadIni_NoDiacriticSection()
{
	global
	v_ConfigIni := T_Ini("a.ini", "", false)
	F_MenuTray()
	F_ReadIni()
	T_Eq(o_TestSpy.Exits[1], 2, "exit code")
}

Test_AllShippedIniFiles()
{
	global
	local Count := 0, File, Keys, i, Key, Text
	Loop Files, A_ScriptDir . "\*.ini"
	{
		Count++
		File := T_Dir . "\" . A_LoopFileName
		FileCopy(A_LoopFileFullPath, File)	;work on a copy: missing parameters are written to the file
		Text := FileRead(File)
		RegExReplace(Text, "`am)^(Shift)?Diacritic[ \t]*=[ \t]*\S", "", &Keys)	;key may have no diacritic, e.g. "q" in German1.ini has no capital version
		F_SetDefaults()
		A_Args := [File]
		F_Startup()
		T_Eq(a_BaseKey.Length, Keys, A_LoopFileName . " base keys")
		T_Eq(a_Diacritic.Length, Keys, A_LoopFileName . " diacritics")
		for i, Text in o_TestSpy.Messages
			T_Eq(InStr(Text, "Incomplete"), 0, A_LoopFileName . " message about incomplete section")
		for i, Key in a_BaseKey
			T_Eq(StrLen(Key), 1, A_LoopFileName . " length of base key no. " . i)
		v_InputH.Stop()
	}
	if (Count = 0)
		throw Error("no .ini files found")
}

Test_ReadIni_EmptyDiacriticIsSkipped()	;no. 18
{
	global
	local File := T_Ini("a.ini")
	FileAppend("[Diacritic2]`nBaseKey=q`nDiacritic={U+0040}`nShiftBaseKey=`nShiftDiacritic=`n", File, "UTF-8-RAW")
	A_Args := [File]
	F_Startup()
	T_Eq(a_BaseKey.Length . a_Diacritic.Length, "33", "number of diacritics")
	T_Eq(T_IniValue(File, "ShiftBaseKey", "Diacritic2"), "", ".ini file is not changed")
	T_Eq(o_TestSpy.Messages.Length, 0, "no messages")
}

Test_ReadIni_DiacriticWithoutKey()
{
	global
	local File := T_Ini("a.ini")
	FileAppend("[Diacritic2]`nDiacritic={U+0040}`n", File, "UTF-8-RAW")
	A_Args := [File]
	F_Startup()
	T_Eq(a_BaseKey.Length . a_Diacritic.Length, "22", "number of diacritics")
	T_Has(o_TestSpy.Messages[1], "Incomplete section [Diacritic2]", "message")
}

Test_ReadIniParam()
{
	global
	local File := T_Ini("a.ini", {Empty: ""}), Value := "default"
	T_Eq(F_Read_IniParam(&Value, File, "Global", "SendLevel"), "correct", "result")
	T_Eq(Value, 1, "value")
	Value := "default"
	T_Eq(F_Read_IniParam(&Value, File, "Global", "Missing"), "ERROR", "result, missing")
	T_Eq(F_Read_IniParam(&Value, File, "Global", "Empty"), "", "result, empty")
	T_Eq(Value, "default", "value is not changed")
}

Test_ReadIniParam_MessageText()	;plan no. 12
{
	global
	local File := T_Ini("a.ini"), Value := ""
	F_Read_IniParam(&Value, File, "Global", "Missing")
	T_Has(o_TestSpy.Messages[1], "Problem with reading parameter Missing", "message")
}

Test_ValidateIniParam_WritesDefault()
{
	global
	local File := T_Ini("a.ini"), Value := "default"
	F_Validate_IniParam(&Value, File, "Global", "Missing")
	T_Eq(T_IniValue(File, "Missing"), "default", "written value")
}

Test_ValidateIniParam_MessageText()	;plan no. 12
{
	global
	local File := T_Ini("a.ini"), Value := "default"
	F_Validate_IniParam(&Value, File, "Global", "Missing")
	T_Has(o_TestSpy.Messages[2], "Default value of Missing was written to the file", "message")
}

Test_ChangeConfig_LoadsFile()	;plan no. 10
{
	global
	A_Args := [T_Ini("a.ini")]
	F_Startup()
	o_TestSpy.FileToSelect := T_Ini("b.ini", {ShiftCapital: 0, MinSendLevel: 3})
	F_ChangeConfig()
	T_Eq(v_ConfigIni, o_TestSpy.FileToSelect, "v_ConfigIni")
	T_Eq(a_BaseKey.Length, 2, "old diacritics are replaced")
	T_Eq(T_Menu(), "1011", "menu")
	T_Has(T_MenuText(10), "b.ini", "menu item")
	T_Eq(v_InputH.MinSendLevel, 3, "MinSendLevel")
}

Test_ChangeConfig_Cancelled()	;plan no. 10
{
	global
	local File := T_Ini("a.ini")
	A_Args := [File]
	F_Startup()
	F_ChangeConfig()
	T_Eq(o_TestSpy.Exits.Length, 0, "application is still running")
	T_Eq(v_ConfigIni, File, "v_ConfigIni")
}

Test_ChangeConfig_WrongFile()	;plan no. 10
{
	global
	local File := T_Ini("a.ini")
	A_Args := [File]
	F_Startup()
	o_TestSpy.FileToSelect := T_Ini("wrong.ini", "", false)
	F_ChangeConfig()
	T_Eq(o_TestSpy.Exits.Length, 0, "application is still running")
	T_Eq(v_ConfigIni, File, "v_ConfigIni")
	T_Eq(a_BaseKey.Length, 2, "diacritics are kept")
}

Test_Save_FullPath()	;no. 17: file chosen from the window or given with full path
{
	global
	v_ConfigIni := T_Ini("a.ini")
	f_ShiftFunctions := false, f_Capital := false, f_Diacritics := false, f_CapsLock := false
	F_Save()
	T_Eq(T_IniValue(v_ConfigIni, "OverallStatus") . T_IniValue(v_ConfigIni, "ShiftCapital") . T_IniValue(v_ConfigIni, "ShiftDiacritics") . T_IniValue(v_ConfigIni, "ShiftCapsLock"), "0000", "saved values")
	T_Eq(o_TestSpy.Messages.Length, 1, "only confirmation is displayed")
}

; - - - - - - - - - - - - - - TRAY MENU AND HOTSTRINGS - - - - - - - - - - - - - -
Test_Toggle()
{
	global
	F_MenuTray()
	v_InputH.Start()
	F_Toggle()
	T_Eq(v_InputH.InProgress, 0, "InputHook after the first")
	T_Eq(T_Menu(), "0000", "menu after the first")
	F_Toggle()
	T_Eq(v_InputH.InProgress, 1, "InputHook after the second")
	T_Eq(T_Menu(), "1111", "menu after the second")
}

Test_Enable_Disable()	;plan no. 8
{
	global
	F_MenuTray()
	v_InputH.Start()
	T_Hotstring("sfdisable/")
	T_Eq(v_InputH.InProgress, 0, "InputHook, disabled")
	T_Eq(f_ShiftFunctions, 0, "f_ShiftFunctions, disabled")
	T_Eq(T_Menu(), "0111", "menu, disabled")
	T_Hotstring("sfenable/")
	T_Eq(v_InputH.InProgress, 1, "InputHook, enabled")
	T_Eq(f_ShiftFunctions, 1, "f_ShiftFunctions, enabled")
	T_Eq(T_Menu(), "1111", "menu, enabled")
}

Test_MenuClick_Functions()
{
	global
	local i, Pair
	F_MenuTray()
	for i, Pair in [[3, "1011"], [4, "1001"], [5, "1000"]]
	{
		F_sfparamToggle(T_MenuText(Pair[1]), Pair[1], "Tray")
		T_Eq(T_Menu(), Pair[2], "menu")
	}
	T_Eq(f_Capital . f_Diacritics . f_CapsLock, "000", "flags")
}

Test_Hotstrings_ToggleFunctions()
{
	global
	local i, Pair
	F_MenuTray()
	for i, Pair in [["sfctoggle/", "1011"], ["sfdtoggle/", "1001"], ["sfltoggle/", "1000"], ["sfctoggle/", "1100"]]
	{
		T_Hotstring(Pair[1])
		T_Eq(T_Menu(), Pair[2], Pair[1])
	}
}

Test_Hotstrings_EnableDisableFunctions()	;plan no. 9
{
	global
	local i, Pair
	F_MenuTray()
	for i, Pair in [["sfcdisable/", "1011"], ["sfddisable/", "1001"], ["sfldisable/", "1000"], ["sfldisable/", "1000"], ["sfcenable/", "1100"], ["sfdenable/", "1110"], ["sflenable/", "1111"]]
	{
		T_Hotstring(Pair[1])
		T_Eq(T_Menu(), Pair[2], Pair[1] . " menu")
		T_Eq("1" . (f_Capital ? 1 : 0) . (f_Diacritics ? 1 : 0) . (f_CapsLock ? 1 : 0), Pair[2], Pair[1] . " flags")
	}
}

Test_AllDisabledAndSaved_MenuClickEnables()	;everything was disabled, saved and the application was restarted
{
	global
	local i, Pair, File
	for i, Pair in [[3, "1100"], [4, "1010"], [5, "1001"]]
	{
		F_SetDefaults()
		v_InputH := T_FakeHook()
		F_MenuTray()
		v_InputH.Start()
		v_ConfigIni := File := T_Ini(i . ".ini")
		F_Toggle()
		F_Save()

		F_SetDefaults()
		A_Args := [File]
		F_Startup()
		T_Eq(T_Menu() . v_InputH.InProgress, "00000", "menu and InputHook after restart")
		F_sfparamToggle(T_MenuText(Pair[1]), Pair[1], "Tray")
		T_Eq(T_Menu(), Pair[2], "menu after click " . Pair[1])
		T_Eq(v_InputH.InProgress, 1, "InputHook after click " . Pair[1])
		v_InputH.Stop()
	}
}

Test_AllDisabled_HotstringEnables()
{
	global
	local i, Pair
	for i, Pair in [["sfcenable/", "1100"], ["sfdtoggle/", "1010"], ["sflenable/", "1001"], ["sfenable/", "1111"], ["sftoggle/", "1111"]]
	{
		F_SetDefaults()
		v_InputH := T_FakeHook()
		F_MenuTray()
		v_InputH.Start()
		F_Toggle()
		T_Hotstring(Pair[1])
		T_Eq(T_Menu(), Pair[2], Pair[1] . " menu")
		T_Eq(v_InputH.InProgress, 1, Pair[1] . " InputHook")
	}
}

Test_Enable_KeepsChosenFunctions()
{
	global
	F_MenuTray()
	v_InputH.Start()
	T_Hotstring("sfcdisable/")
	T_Hotstring("sfdisable/")
	T_Hotstring("sfddisable/")
	T_Eq(v_InputH.InProgress, 0, "disabling of a function does not start InputHook")
	T_Hotstring("sfenable/")
	T_Eq(T_Menu(), "1001", "menu")
}

Test_MsgBox_InputHookIsPaused()	;otherwise Enter and Space are blocked and it is not possible to close the window from keyboard
{
	global
	F_MenuTray()
	v_InputH.Start()
	T_Hotstring("sfhelp/")
	T_Eq(v_InputH.InProgress, 1, "InputHook after sfhelp/")
	T_Hotstring("sfdisable/")
	T_Eq(v_InputH.InProgress, 0, "InputHook after sfdisable/")
	T_Hotstring("sfenable/")
	T_Eq(v_InputH.InProgress, 1, "InputHook after sfenable/")
	T_Eq(o_TestSpy.HookDuringBox, "000", "InputHook when message is displayed")
}

Test_PauseInput_Nested()	;the second window opened e.g. from Tray menu, when the first one is still displayed
{
	global
	v_InputH.Start()
	F_PauseInput()
	F_PauseInput()
	F_SetOverallStatus(true)
	T_Eq(v_InputH.InProgress, 0, "both windows")
	F_ResumeInput()
	T_Eq(v_InputH.InProgress, 0, "one window")
	F_ResumeInput()
	T_Eq(v_InputH.InProgress, 1, "no window")
}

Test_ResumeInput_ForgetsKeys()	;keys pressed during the pause are not known
{
	global
	T_Polish()
	T_Type("a")
	T_Down("LShift")
	F_PauseInput()
	o_TestSpy.CapsLock := true
	F_ResumeInput()
	T_Eq(f_LShift, 0, "f_LShift")
	T_Eq(f_IfCapsLock, 1, "f_IfCapsLock")
	T_Tap("LShift")
	T_Eq(o_TestSpy.Sent, "a", "no diacritic")
}

Test_Help_IsAligned()	;names narrower than one tab need two tabs. Width depends on letters: sfrestart/ has 10 characters, but it is narrow (checked on screen).
{
	global
	local Line, M, Count := 0
	F_Help()
	Loop Parse, o_TestSpy.Messages[1], "`n"
		if (RegExMatch(A_LoopField, "^(sf\w+/)(\t+)", &M))
		{
			Count++
			T_Eq(M.Len[2], (M.Len[1] < 10 or M[1] = "sfrestart/") ? 2 : 1, M[1] . " number of tabs")
		}
	T_Eq(Count, 22, "number of hotstrings")
}

Test_Hotstrings_Exit()	;plan no. 11
{
	global
	local i, Name
	for i, Name in ["sfstop/", "sfquit/", "sfexit/"]
	{
		o_TestSpy.Exits := []
		T_Hotstring(Name)
		T_Eq(o_TestSpy.Exits.Length, 1, Name . " exits")
	}
}

Test_Hotstrings_Messages()
{
	global
	local i, Pair
	F_MenuTray()
	v_ConfigIni := T_Ini("a.ini")
	for i, Pair in [["sfhelp/", "Application hotstrings"], ["sfstatus/", "Current status is"], ["sfstate/", "Current status is"], ["sfsave/", "Your settings is saved"], ["sfswitch/", "is DISABLED"], ["sftoggle/", "is ENABLED"]]
	{
		T_Hotstring(Pair[1])
		T_Has(o_TestSpy.Messages[o_TestSpy.Messages.Length], Pair[2], Pair[1])
	}
}

Test_Hotstrings_AllExist()	;Hotstring() throws an error if hotstring does not exist
{
	global
	local Name, M := "", Count := 0
	F_Help()
	Loop Parse, o_TestSpy.Messages[1], "`n"
		if (RegExMatch(A_LoopField, "^(sf\w+/)", &M))
		{
			Count++
			Hotstring(":*:" . M[1], , "On")
		}
	T_Eq(Count, 22, "all hotstrings from help exist")
}

Test_Status()
{
	global
	F_MenuTray()
	v_InputH.Start()
	f_Capital := false
	F_Status()
	T_Has(o_TestSpy.Messages[1], "Current status is ENABLED", "status")
	T_Has(o_TestSpy.Messages[1], "Capital:`tDISABLED", "capital")
}

Test_About()	;plan no. 14
{
	global
	F_About()
	T_Has(o_TestSpy.Messages[1], AppVersion, "version")
	T_Has(o_TestSpy.Messages[1], "pressed and released three times", "CapsLock description")
}

Test_SetSendLevel()
{
	global
	F_MenuTray()
	v_ConfigIni := T_Ini("a.ini")
	F_SetSendLevel("0")
	T_Eq(c_OutputSL, 0, "c_OutputSL")
	T_Eq(T_IsChecked(o_MenuSendLevel, 1) . T_IsChecked(o_MenuSendLevel, 2), "10", "menu")
	F_SetSendLevel("2")
	T_Has(o_TestSpy.Messages[1], "never ending self-loop", "warning")
}

Test_SetSendLevel_IsUsedAndSaved()	;no. 16, no. 17: SendLevel command changes only the thread of the menu, not the next ones
{
	global
	F_MenuTray()
	v_ConfigIni := T_Ini("a.ini")
	F_SetSendLevel("0")
	T_Eq(T_IniValue(v_ConfigIni, "SendLevel"), 0, "saved")
	SendLevel(1)	;new thread starts with the previous default value
	T_Type("a")
	T_Eq(o_TestSpy.Levels, "0", "level used by Send")
}

Test_SetMinSendLevel()
{
	global
	F_MenuTray()
	v_ConfigIni := T_Ini("a.ini")
	F_SetMinSendLevel("3")
	T_Eq(c_InputSL, 3, "c_InputSL")
	T_Eq(v_InputH.MinSendLevel, 3, "InputHook")
	T_Eq(T_IsChecked(o_MenuMinSendLevel, 3) . T_IsChecked(o_MenuMinSendLevel, 4), "01", "menu")
	F_SetMinSendLevel("1")
	T_Has(o_TestSpy.Messages[1], "never ending self-loop", "warning")
}

Test_SetMinSendLevel_IsSaved()	;no. 17
{
	global
	F_MenuTray()
	v_ConfigIni := T_Ini("a.ini")
	F_SetMinSendLevel("3")
	T_Eq(T_IniValue(v_ConfigIni, "MinSendLevel"), 3, "saved")
}

; - - - - - - - - - - - - - - OTHER - - - - - - - - - - - - - -
Test_InitiateInputHook()
{
	global
	F_InitiateInputHook()
	T_Eq(v_InputH.InProgress, 1, "InProgress")
	T_Eq(v_InputH.VisibleText . v_InputH.VisibleNonText . v_InputH.BackspaceIsUndo, "010", "options")
	T_Eq(v_InputH.OnChar.Name . v_InputH.OnKeyDown.Name . v_InputH.OnKeyUp.Name, "F_OCDF_OKDF_OKU", "functions")
}

Test_InitiateInputHook_Disabled()
{
	global
	f_ShiftFunctions := false
	F_InitiateInputHook()
	T_Eq(v_InputH.InProgress, 0, "InProgress")
}

Test_CheckDuplicates_FindsScript()	;plan no. 13
{
	global
	local File := T_Dir . "\ShiftFunctions.ahk", Pid_ := 0, Found := ""
	FileAppend("#NoTrayIcon`nPersistent()`n", File)
	Run('"' . A_AhkPath . '" "' . File . '"', , , &Pid_)
	try
	{
		Loop 30	;wait until it is started
		{
			Sleep(100)
			Found := F_IsScriptRunning("ShiftFunctions.ahk")
			if (Found)
				break
		}
		T_Eq(Found, 1, "copy is found")
		T_Eq(F_IsScriptRunning("NoSuchScript.ahk"), 0, "other name is not found")
		F_CheckDuplicates()
		T_Has(o_TestSpy.Messages[1], "Second running instance", "message")
	}
	finally
	{
		ProcessClose(Pid_)
		ProcessWaitClose(Pid_, 2)
	}
}

; - - - - - - - - - - - - - - TESTED SCRIPT - - - - - - - - - - - - - -
#Include %A_ScriptDir%\ShiftFunctions.ahk
