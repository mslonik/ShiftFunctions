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
T_Root		:= A_ScriptDir . "\.."	;folder of ShiftFunctions.ahk
T_Dir		:= A_Temp . "\SH_UnitTests_" . DllCall("GetCurrentProcessId")
OnError(T_OnError)
T_RunAll()
ExitApp()	;never reached, T_RunAll exits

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

Test_Letter_CapitalWithoutShift()	;sent by another script, e.g. automatic capital letter: Shift must not be pressed, it would also change the next letter
{
	global
	T_Type("a", "A")
	T_Eq(o_TestSpy.Sent, "{U+0041}", "sent")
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
		v_Char := Chr(96 + A_Index)	
		F_SendUnicode(true)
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
		F_SendUnicode(false)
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

Test_Diacritic_CapsLock()	;diacritic has the same size as the displayed letter
{
	global
	T_Polish()
	o_TestSpy.CapsLock := true
	T_Type("a", "A")
	T_Tap("LShift")
	T_Eq(o_TestSpy.Sent, "{U+0041}{BS}{U+0104}", "capital letter")
	o_TestSpy.Sent := ""
	T_Type("b", "B")	;clears memory of Shift
	T_Tap("LShift")
	o_TestSpy.Sent := ""
	T_Type("a", "A")
	T_Tap("LShift")
	T_Eq(o_TestSpy.Sent, "{U+0061}{BS}{U+0105}", "small letter after tapped Shift")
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

Test_Diacritic_LetterReplacedByAnotherScript()	;e.g. Hotstrings changes "l" at the beginning of a sentence into "L"
{
	global
	T_Polish()
	T_Type("l")
	F_SetLastCharacter(Ord("L"), Ord("l"))
	T_Tap("LShift")
	T_Eq(o_TestSpy.Sent, "l{BS}{U+0141}", "capital diacritic")
	T_Type("l")
	T_Type("w")
	F_SetLastCharacter(Ord("L"), Ord("l"))
	T_Eq(v_Char, "w", "the next letter was typed in the meantime")
	F_SetLastCharacter(Ord("L"), 0)
	T_Eq(v_Char, "L", "the previous letter is not known")
}

Test_Diacritic_ShiftTappedBeforeTheMessage()	;fast typing: Shift is tapped when the other script is still writing
{
	global
	T_Polish()
	T_Type("/")
	T_Tap("LShift")
	F_SetLastCharacter(Ord("l"), Ord("/"))
	T_Eq(o_TestSpy.Sent, "{Blind}/{BS}{U+0142}", "diacritic")
	T_Eq(f_SPA, 0, "the tap was used")
	T_Type("a")
	T_Type("/")
	f_Diacritics := false
	T_Tap("LShift")
	o_TestSpy.Sent := ""
	F_SetLastCharacter(Ord("l"), Ord("/"))
	T_Eq(o_TestSpy.Sent, "", "function is disabled")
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

Test_ShiftTap_PreviousKeyReleasedLater()	;fast typing: the previous key is still pressed when Shift is tapped, its release must not cancel the tap
{
	global
	local i, Key
	for i, Key in ["Space", "w", "1"]
	{
		T_Polish()
		o_TestSpy.Sent := ""
		F_FlagReset()
		T_Down(Key)
		F_OCD("", Key = "Space" ? " " : Key)
		T_Tap("LShift")
		T_Up(Key)
		T_Type("l")
		T_Tap("LShift")
		T_Eq(o_TestSpy.Sent, (IsAlpha(Key) and Key != "Space" ? Key : "{Blind}" . (Key = "Space" ? " " : Key)) . "+l{BS}{U+0141}", "after " . Key)
	}
}

Test_ShiftTap_CancelledByNextKey()	;a key pressed after Shift still cancels the tap
{
	global
	T_Polish()
	T_Tap("LShift")
	T_Tap("Left")
	T_Type("s")
	T_Eq(o_TestSpy.Sent, "s", "sent")
}

Test_CapsLock_LetterBetweenTapsReleasedLater()	;tap, letter, tap, tap: these are not 3 taps
{
	global
	T_Tap("LShift")
	T_Down("w")
	F_OCD("", "w")
	T_Tap("LShift")
	T_Up("w")
	T_Tap("LShift")
	T_Eq(o_TestSpy.CapsLock, 0, "CapsLock")
}

Test_CapsLock_PreviousKeyReleasedLater()
{
	global
	T_Down("w")
	F_OCD("", "w")
	T_Tap("LShift")
	T_Up("w")
	T_Tap("LShift")
	T_Tap("LShift")
	T_Eq(o_TestSpy.CapsLock, 1, "after 3 taps")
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
	f_SPA := f_RShift := f_LShift := f_WinPressed := f_AOK_Down := true
	F_FlagReset()
	T_Eq(f_SPA + f_RShift + f_LShift + f_WinPressed + f_AOK_Down, 0, "sum of flags")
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

Test_InputArguments_SubfolderConfiguration()	;.ini files may be next to the application or in the subfolder "configuration"
{
	global
	DirCreate("configuration"), T_Ini("configuration\only.ini")
	F_InputArguments()
	T_Eq(v_ConfigIni, "configuration\only.ini", "v_ConfigIni"), T_Has(o_TestSpy.Messages[1], "Only one .ini file", "message")
	T_Ini("own.ini"), o_TestSpy.Messages := [], o_TestSpy.FileToSelect := "chosen.ini"
	F_InputArguments()
	T_Has(o_TestSpy.Messages[1], "More than one", "files of both folders are counted"), T_Eq(v_ConfigIni, "chosen.ini", "chosen file")
}

Test_InputArguments_NameOfFile()	;"Polish.ini" in a shortcut works also after the file was moved to the subfolder
{
	global
	DirCreate("configuration"), T_Ini("configuration\Polish.ini")
	A_Args := ["Polish.ini", "-scdisable"], F_InputArguments(), T_Eq(v_ConfigIni, "configuration\Polish.ini", "subfolder")
	A_Args := ["configuration\Polish.ini"], F_InputArguments(), T_Eq(v_ConfigIni, "configuration\Polish.ini", "name with the subfolder")
	A_Args := [T_Dir . "\configuration\Polish.ini"], F_InputArguments(), T_Eq(v_ConfigIni, T_Dir . "\configuration\Polish.ini", "full path")
	A_Args := ["Other.ini"], F_InputArguments(), T_Eq(v_ConfigIni, "Other.ini", "a missing file is not changed")
	T_Ini("Polish.ini"), A_Args := ["Polish.ini"], F_InputArguments(), T_Eq(v_ConfigIni, "Polish.ini", "own file next to the application is more important")
	T_Eq(o_TestSpy.Messages.Length, 0, "no questions")
}

Test_ConfigFolder()	;where the windows for choosing and saving of a file are opened
{
	global
	T_Eq(F_ConfigFolder(), T_Dir, "no subfolder"), DirCreate("configuration"), T_Eq(F_ConfigFolder(), T_Dir . "\configuration", "subfolder")
	T_Ini("own.ini"), T_Eq(F_ConfigFolder(), T_Dir, "own file next to the application")
}

Test_ExamplesArePacked()	;executable file contains all files from the subfolder
{
	global
	local	Source := FileRead(T_Root . "\ShiftFunctions.ahk", "UTF-8"), Count := 0
	Loop Files, T_Root . "\configuration\*.ini"
		Count++, T_Has(Source, 'FileInstall("configuration\' . A_LoopFileName . '", "configuration\' . A_LoopFileName . '")', A_LoopFileName)
	T_Eq(Count, 7, "number of examples")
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
	Loop Files, T_Root . "\configuration\*.ini"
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
	T_Eq(Count, 23, "number of hotstrings")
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
	T_Eq(Count, 23, "all hotstrings from help exist")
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

; - - - - - - - - - - - - - - INPUTHOOKMANAGER - - - - - - - - - - - - - -
T_UseManager()
{
	global
	f_UseManager := true
	T_Polish()
}

Test_Manager_OrdinaryTyping()	;letters go directly to the screen, nothing is sent
{
	global
	T_UseManager()
	T_MType("a"), T_MType("1"), T_MDown("LShift"), T_MType("b", "B"), T_MUp("LShift"), T_MType("c")
	T_Eq(o_TestSpy.Changes, "", "changes")
	T_Eq(o_TestSpy.Sent . o_TestSpy.ShiftUps, "", "nothing is sent, also no additional Shift Up")
	T_Eq(o_TestSpy.Catch, 0, "nothing is held back")
}

Test_Manager_Diacritic()
{
	global
	T_UseManager()
	T_MType("a"), T_MTap("LShift"), T_Eq(o_TestSpy.Changes, "1|ą| ", "small")
	T_MType("l"), T_MTap("RShift"), T_MTap("RShift"), T_Eq(o_TestSpy.Changes, "1|ą| 1|ł| ", "only once")
	o_TestSpy.Changes := "", f_SPA := false, T_MType("x"), T_MTap("LShift"), T_Eq(o_TestSpy.Changes, "", "letter without diacritic")
}

Test_Manager_CapitalIsHeldBack()
{
	global
	T_UseManager()
	T_MType(" "), T_MDown("LShift"), T_Eq(o_TestSpy.Catch, 0, "Shift may be held down"), T_MUp("LShift"), T_Eq(o_TestSpy.Catch, 1, "after the tap")
	T_MType("l", , true), T_Eq(o_TestSpy.Changes, "1|L| ", "capital"), T_Eq(o_TestSpy.Catch, 0, "only one letter")
	T_MTap("LShift"), T_Eq(o_TestSpy.Changes, "1|L| 1|Ł| ", "capital diacritic")
	T_MType("a"), T_Eq(o_TestSpy.Changes, "1|L| 1|Ł| ", "the next letter is small")
}

Test_Manager_CapitalInFastTyping()	;the previous key is released after Shift
{
	global
	T_UseManager()
	T_MDown("Space"), F_ManagerChar(" ", false), T_MDown("LShift"), T_MUp("LShift"), T_MUp("Space"), T_Eq(o_TestSpy.Catch, 1, "still held back")
	T_MType("a", , true), T_Eq(o_TestSpy.Changes, "1|A| ", "capital")
}

Test_Manager_TapIsCancelled()
{
	global
	local	Key := ""
	for Key in ["LControl", "Backspace", "Left"]
	{
		T_SetUp(), T_UseManager()
		T_MTap("LShift"), T_MTap(Key), T_Eq(o_TestSpy.Catch, 0, Key), T_MType("a"), T_Eq(o_TestSpy.Changes, "", Key)
	}
	T_SetUp(), T_UseManager()
	T_MTap("LShift"), F_ManagerChar(Chr(27), false), T_Eq(o_TestSpy.Changes, "", "Esc is not changed"), T_MType("a"), T_Eq(o_TestSpy.Changes, "", "after Esc")
}

Test_Manager_MouseOrAnotherWindow()
{
	global
	T_UseManager()
	T_MType("a"), F_ManagerForget(), T_MTap("LShift"), T_Eq(o_TestSpy.Changes, "", "the letter is somewhere else"), T_Eq(o_TestSpy.Catch, 1, "but the next one will be capital")
	F_ManagerForget(), T_Eq(o_TestSpy.Catch, 0, "cancelled by the mouse")
	T_MDown("LShift"), F_ManagerForget(), T_MUp("LShift"), T_Eq(o_TestSpy.Catch, 0, "Shift + click is not a tap")
}

Test_Manager_OtherCharacters()
{
	global
	T_UseManager()
	T_MTap("LShift"), T_MType("1", , true), T_Eq(o_TestSpy.Changes, "1|" . F_WithShift("1") . "| ", "digit"), T_Eq(F_WithShift("1") == "1", 0, "digit is changed")
	o_TestSpy.Changes := "", T_MTap("LShift"), T_MType("Enter", "`n", true), T_Eq(o_TestSpy.Changes, "1|`n|+{Enter} ", "Enter, as without InputHookManager")
	o_TestSpy.Changes := "", T_MTap("LShift"), T_MType("Tab", "`t", true), T_Eq(o_TestSpy.Changes, "1|`t|+{Tab} ", "Tab")
	o_TestSpy.Changes := "", T_MTap("LShift"), T_MType("Space", " ", true), T_Eq(o_TestSpy.Changes, "", "Space"), T_Eq(o_TestSpy.Catch, 0, "Space ends it")
}

Test_Manager_CapsLock()
{
	global
	T_UseManager()
	T_MTap("LShift"), T_MTap("LShift"), T_MTap("LShift"), T_Eq(o_TestSpy.CapsLock, 1, "3 taps"), T_Eq(o_TestSpy.Catch, 0, "nothing is held back")
	T_MType("l", "L"), T_MTap("LShift"), T_Eq(o_TestSpy.Changes, "1|Ł| ", "diacritic")
	T_MType("a", "A"), T_MType(" "), T_MTap("LShift"), T_MType("a", "A", true), T_MTap("LShift"), T_Eq(o_TestSpy.Changes, "1|Ł| 1|a| 1|ą| ", "Shift reverses CapsLock")
	T_MTap("LShift"), T_MType("b", "B", true), T_MTap("LShift"), T_MTap("LShift"), T_Eq(o_TestSpy.CapsLock, 1, "taps are not one after another"), T_MTap("LShift"), T_Eq(o_TestSpy.CapsLock, 0, "3 taps again")
}

Test_Manager_BothShifts()
{
	global
	T_UseManager()
	T_MType("a"), T_MDown("LShift"), T_MDown("RShift"), T_MUp("LShift"), T_MUp("RShift")
	T_Eq(o_TestSpy.Changes, "", "not changed"), T_Eq(o_TestSpy.Catch, 0, "nothing is held back")
}

Test_Manager_FunctionsOff()
{
	global
	T_UseManager()
	f_Capital := false
	T_MTap("LShift"), T_Eq(o_TestSpy.Catch, 0, "Capital is off"), T_MType("a"), T_Eq(o_TestSpy.Changes, "", "Capital is off"), T_MTap("LShift"), T_Eq(o_TestSpy.Changes, "1|ą| ", "Diacritics is on")
	f_Capital := true, f_Diacritics := false, o_TestSpy.Changes := ""
	T_MType("a"), T_MTap("LShift"), T_Eq(o_TestSpy.Changes, "", "Diacritics is off")
}

Test_Manager_ChangeIsRefused()	;the cursor was moved in the meantime
{
	global
	T_UseManager()
	o_TestSpy.ChangeResult := 2
	T_MTap("LShift"), T_MType("a"), o_TestSpy.ChangeResult := 1, T_MTap("LShift"), T_Eq(o_TestSpy.Changes, "1|A| 1|ą| ", "the small letter is on the screen")
}

Test_Manager_LastCharacterFromHotstrings()	;automatic capital letter
{
	global
	T_UseManager()
	T_MType("a"), F_SetLastCharacter(Ord("A"), Ord("a")), T_MTap("LShift"), T_Eq(o_TestSpy.Changes, "1|Ą| ", "capital diacritic")
	T_MType("/"), F_SetLastCharacter(Ord("l"), Ord("x")), T_MTap("LShift"), T_Eq(o_TestSpy.Changes, "1|Ą| 1|ł| ", "messages come in the right order, so nothing has to be compared")
	o_TestSpy.Changes := "", T_MTap("LShift"), F_SetLastCharacter(Ord("a"), 0), T_Eq(o_TestSpy.Changes, "", "nothing is changed without a key")
}

Test_ShiftStillHeldAfterHotstring()	;e.g. "->" or a menu in Hotstrings: when a text was written, AutoHotkey presses Shift again, because the user still holds it. It is not a tap
{
	global
	T_Polish()
	T_Down("LShift"), T_Type(".", ">"), F_SetLastCharacter(Ord("l"), Ord(">")), T_Down("LShift"), T_Up("LShift")
	T_Eq(InStr(o_TestSpy.Sent, "{U+0142}"), 0, "own InputHook: " o_TestSpy.Sent)
	T_Tap("LShift"), T_Eq(InStr(o_TestSpy.Sent, "{U+0142}") > 0, 1, "own InputHook, real tap: " o_TestSpy.Sent)
	T_UseManager()
	T_MDown("LShift"), T_MType(".", ">"), F_SetLastCharacter(Ord("l"), Ord(">")), T_MDown("LShift"), T_MUp("LShift"), T_Eq(o_TestSpy.Changes, "", "hotstring"), T_Eq(o_TestSpy.Catch, 0, "the next letter is not a capital")
	T_MTap("LShift"), T_Eq(o_TestSpy.Changes, "1|ł| ", "real tap")
	o_TestSpy.Changes := "", T_MDown("RShift"), T_MType(".", ">"), F_ManagerKeyDown(0, 0, 0), F_SetLastCharacter(Ord("l"), 0), F_ManagerKeyUp(0, 0), T_MDown("RShift"), T_MUp("RShift"), T_Eq(o_TestSpy.Changes, "", "menu")
}

Test_ShiftRepeatedByKeyboard()	;tapped slowly
{
	global
	T_UseManager()
	T_MType("a"), T_MDown("LShift"), T_MDown("LShift"), T_MDown("LShift"), T_MUp("LShift"), T_Eq(o_TestSpy.Changes, "1|ą| ", "one tap")
}

Test_Manager_Switch()	;Tray menu
{
	global
	v_ConfigIni := T_Ini("a.ini"), A_Args := ["-scdisable", "old.ini"]
	F_MenuTray()
	F_ToggleManager()
	T_Eq(T_IniValue(v_ConfigIni, "UseInputHookManager"), "1", "saved"), T_Has(o_TestSpy.Messages[1], "InputHookManager will read", "message"), T_Has(o_TestSpy.Restarted, '"' . v_ConfigIni . '" "-scdisable"', "restart with the same parameters"), T_Eq(InStr(o_TestSpy.Restarted, "old.ini"), 0, "old file")
	f_UseManager := true, F_MenuTray(), F_ToggleManager()
	T_Eq(T_IniValue(v_ConfigIni, "UseInputHookManager"), "0", "off")
	o_TestSpy.Messages := [], F_Status(), T_Has(o_TestSpy.Messages[1], "read by InputHookManager", "status")
}

Test_Manager_CopyIsComplete()	;files from the repository InputHookManager; versions have to be the same
{
	global
	local	Manager := FileRead(T_Root . "\InputHookManager\InputHookManager.ahk", "UTF-8"), M := ""
	RegExMatch(Manager, 'static Version := "([\d.]+)"', &M), T_Eq(M[1], T_InputHookClient.Version, "version")
	T_Has(FileRead(T_Root . "\ShiftFunctions.ahk", "UTF-8"), "AddResource InputHookManager\InputHookManager.ahk", "executable file contains the manager")
}

Test_NoWarnings()	;ShiftFunctions.ahk uses #Warn: a warning would be displayed at each start, and it would stop the conversion to .exe. Here it is printed instead
{
	local	File := T_Dir . "\warnings.ahk", Code := 0
	FileAppend("#Include " . T_Root . "`n" . StrReplace(FileRead(T_Root . "\ShiftFunctions.ahk", "UTF-8"), "`n#Warn", "`n#Warn All, StdOut`n;", , &Code, 1), File, "UTF-8"), T_Eq(Code, 1, "line #Warn")
	RunWait(A_ComSpec . ' /c ""' . A_AhkPath . '" /ErrorStdOut=utf-8 /validate "' . File . '" > "' . File . '.txt" 2>&1"', , "Hide")
	T_Eq(FileRead(File . ".txt", "UTF-8"), "", "warnings")
}

Test_ConvertToExe_Menu()	;the conversion itself is tested in the repository Hotstrings (Test_ConvertToExe.ahk), the library is a copy
{
	global
	local	Found := 0, Old := T_ConvertToExe.GetOwnPropDesc("Compiler"), Source := FileRead(T_Root . "\ShiftFunctions.ahk", "UTF-8")
	v_ConfigIni := T_Ini("a.ini"), F_MenuTray()
	Loop DllCall("GetMenuItemCount", "Ptr", A_TrayMenu.Handle)
		if (T_MenuText(A_Index) = "Convert to executable (.exe)")
			Found++
	T_Eq(Found, 1, "position of the menu"), T_ConvertToExe.DefineProp("Compiler", {Call: (*) => ""}), o_TestSpy.Messages := [], F_ConvertToExe(), T_ConvertToExe.DefineProp("Compiler", Old)
	T_Has(o_TestSpy.Messages[1], "AutoHotkey Dash", "message"), T_Has(Source, 'FileInstall("ConvertToExe.ahk"', "it is packed into the .exe file, too"), T_Eq(InStr(Source, ";@Ahk2Exe-SetMainIcon"), 0, "no file with an icon is necessary")
}

; - - - - - - - - - - - - - - TESTED SCRIPT - - - - - - - - - - - - - -
#Include SH_UnitTests_Common.ahk
#Include ..\ShiftFunctions.ahk
#Warn All, StdOut	;otherwise warning is displayed in a window and tests are waiting for user
