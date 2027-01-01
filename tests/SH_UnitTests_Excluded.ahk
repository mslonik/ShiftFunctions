/*
	Purpose:		Unit tests of ShiftFunctions_Excluded.ahk: Shift functions are paused in chosen programs. Rules themselves are tested in the repository Hotstrings (Test_ExcludedPrograms.ahk), ExcludedPrograms.ahk is a copy.
	How to run:	The same as SH_UnitTests.ahk. Windows are created, but they are not shown.
	Words of the author: "Excluded programs also for ShiftFunctions"; for Hotstrings: "automatically suspend all ... whenever that application is active", "Commands should not work."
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
T_Window		:= {Hwnd: 1, Exe: "notepad.exe", Title: "x", IsOwn: false}	;simulated active window
for T_Name in ["Hwnd", "Exe", "Title", "IsOwn"]
	T_ActiveWindow.DefineProp(T_Name, {Call: ((Name, *) => T_Window.%Name%).Bind(T_Name)})
T_ActiveWindow.DefineProp("Programs", {Call: (*) => ["game.exe", "notepad.exe"]})
OnError(T_OnError)
T_RunAll()
ExitApp()	;never reached, T_RunAll exits

; - - - - - - - - - - - - - - HELPERS - - - - - - - - - - - - - -
T_Go(Exe, Title := "x", IsOwn := false)	;the user activates another window
{
	static	n := 1
	T_Window.Hwnd := ++n, T_Window.Exe := Exe, T_Window.Title := Title, T_Window.IsOwn := IsOwn
	F_CheckActiveWindow()
}

T_Rules(List*)
{
	o_Excluded.Rules := List
	F_StartExcluded()
}

T_State() => (v_InputH.InProgress ? "works" : "paused") . (o_TestSpy.Suspended ? ", commands off" : "")

T_Start(Text := "")	;application with a configuration file
{
	global
	v_ConfigIni := T_Dir . "\a.ini"
	FileAppend("[Global]`r`nOverallStatus=1`r`nShiftCapital=1`r`nShiftDiacritics=1`r`nShiftCapsLock=1`r`nSendLevel=1`r`nMinSendLevel=2`r`n[Diacritic1]`r`nBaseKey=a`r`nDiacritic={U+0105}`r`nShiftBaseKey=A`r`nShiftDiacritic={U+0104}`r`n" . Text, v_ConfigIni, "UTF-8-RAW")
	F_ReadIni(), F_MenuTray(), v_InputH.Start(), T_Go("notepad.exe")
}

; - - - - - - - - - - - - - - PAUSE - - - - - - - - - - - - - -
Test_NoRules()
{
	T_Start(), T_Go("game.exe")
	T_Eq(T_State(), "works", "nothing is excluded")
}

Test_Game()
{
	T_Start(), T_Rules(T_ExcludedPrograms.Rule("game.exe"))
	T_Eq(T_State(), "works", "Notepad")
	T_Go("Game.exe"), T_Eq(T_State(), "paused, commands off", "game"), T_Has(A_IconTip, "paused in Game.exe", "tip of the icon")
	T_Go("notepad.exe"), T_Eq(T_State(), "works", "Notepad again"), T_Eq(A_IconTip, A_ScriptName, "tip of the icon")
}

Test_LetterBeforeTheGameIsForgotten()	;a, game, Shift, Notepad, Shift: the letter on the screen must not be changed
{
	global
	T_Start(), T_Rules(T_ExcludedPrograms.Rule("game.exe"))
	T_Type("a"), T_Go("game.exe"), T_Go("notepad.exe"), o_TestSpy.Sent := "", T_Tap("LShift")
	T_Eq(o_TestSpy.Sent, "", "nothing is changed")
	T_Type("x"), o_TestSpy.Sent := "", T_Type("a"), T_Tap("LShift"), T_Has(o_TestSpy.Sent, "{U+0105}", "it works again")
}

Test_PageInAWebBrowser()
{
	T_Start(), T_Rules(T_ExcludedPrograms.Rule("chrome.exe", "My Bank")), T_Go("chrome.exe", "News")
	T_Eq(T_State(), "works", "another page")
	T_Window.Title := "My Bank - Chrome", F_CheckTitle(), T_Eq(T_State(), "paused, commands off", "the same window, another title")
	T_Window.Title := "News", F_CheckTitle(), T_Eq(T_State(), "works", "and back")
}

Test_OwnWindows()
{
	T_Start(), T_Rules(T_ExcludedPrograms.Rule("AutoHotkey64.exe")), T_Go("AutoHotkey64.exe", "configuration", true)
	T_Eq(T_State(), "works", "own window")
	T_Go("AutoHotkey64.exe", "another script"), T_Eq(T_State(), "paused, commands off", "another script")
}

Test_DisabledStaysDisabled()	;the application was switched off by the user
{
	global
	T_Start(), T_Rules(T_ExcludedPrograms.Rule("game.exe")), F_SetOverallStatus(false), T_Go("game.exe"), T_Go("notepad.exe")
	T_Eq(T_State(), "paused", "it is not switched on")
	T_Go("game.exe"), F_SetOverallStatus(true), T_Eq(T_State(), "paused, commands off", "switched on in the menu, but the game is still active")
	T_Go("notepad.exe"), T_Eq(T_State(), "works", "after the game")
}

Test_MessageDuringTheGame()	;two reasons of the pause: it works again only when both are over
{
	T_Start(), T_Rules(T_ExcludedPrograms.Rule("game.exe")), T_Go("game.exe"), F_PauseInput(), F_ResumeInput()
	T_Eq(T_State(), "paused, commands off", "message was closed, game is active")
	F_PauseInput(), T_Go("notepad.exe"), T_Eq(T_State(), "paused", "message is displayed"), F_ResumeInput(), T_Eq(T_State(), "works", "everything is over")
}

Test_RuleIsDeletedOrSwitchedOff()
{
	local	R := T_ExcludedPrograms.Rule("game.exe")
	T_Start(), T_Rules(R), T_Go("game.exe"), T_Eq(T_State(), "paused, commands off", "game")
	R.On := false, F_StartExcluded(), T_Eq(T_State(), "works", "without a tick")
	R.On := true, F_StartExcluded(), T_Rules(), T_Eq(T_State(), "works", "deleted")
}

Test_RulesFromTheFile()
{
	T_Start("[ExcludedPrograms]`r`nOn1=1`r`nProgram1=game.exe`r`nTitle1=`r`nKind1=All`r`nLibraries1=`r`n"), F_StartExcluded(), T_Go("game.exe")
	T_Eq(T_State(), "paused, commands off", "read from the file")
	FileAppend(SubStr(FileRead(v_ConfigIni), 1, InStr(FileRead(v_ConfigIni), "[Excluded") - 1), T_Dir . "\b.ini"), F_LoadConfig(T_Dir . "\b.ini")
	T_Eq(T_State(), "works", "another configuration file without rules")
}

; - - - - - - - - - - - - - - TRAY MENU - - - - - - - - - - - - - -
T_Positions()	;positions of the Tray menu, "-" = line
{
	local	Name := Buffer(1024), Out := []
	Loop DllCall("GetMenuItemCount", "Ptr", A_TrayMenu.Handle)
		DllCall("GetMenuStringW", "Ptr", A_TrayMenu.Handle, "UInt", A_Index - 1, "Ptr", Name, "Int", 500, "UInt", 0x400), Out.Push(StrReplace(StrGet(Name, "UTF-16"), "&"))
	return Out
}

Test_Menu_ExitIsTheLast()	;"SysTray menu: move option Exit to the bottom"
{
	local	List := []
	T_Start(), List := T_Positions()
	T_Eq(List[List.Length], "Exit", "the last position")
	T_Eq(T_Place(List, "Reload") > 0, 1, "Reload is still available"), T_Eq(T_Place(List, "Excluded programs…"), T_Place(List, "Use InputHookManager") + 1, "new position"), T_Has(List[10], "loaded .ini file", "positions set by F_MenuRefresh")
}

T_Place(List, Name)
{
	local	i := 0, Text := ""
	for i, Text in List
		if (Text = Name)
			return i
	return 0
}

; - - - - - - - - - - - - - - WINDOWS - - - - - - - - - - - - - -
T_Click(Control)	;waits until the program has handled the click
{
	static	Marks := 0, IsReady := OnMessage(0x8123, (*) => (Marks++, 0))
	local	Before := Marks, End := A_TickCount + 2000

	if (!Control.Enabled)
		return
	SendMessage(0x111, DllCall("GetDlgCtrlID", "Ptr", Control.Hwnd), Control.Hwnd, Control.Gui.Hwnd)	;WM_COMMAND, BN_CLICKED: BM_CLICK does not always work if the window is hidden
	PostMessage(0x8123, 0, 0, A_ScriptHwnd)
	while (Marks = Before and A_TickCount < End)
		Sleep(5)
	Sleep(15)
}

T_NewRule(Exe, Title := "")
{
	T_Click(o_ExWindow.Add), o_ExWindow.Editor.Exe.Text := Exe, o_ExWindow.Editor.Title.Value := Title, T_Click(o_ExWindow.Editor.Ok)
}

T_Saved() => T_ExcludedPrograms.Text(T_ExcludedPrograms.Load(v_ConfigIni, "ExcludedPrograms"))

Test_Window_AddApply()
{
	T_Start("; Zażółć`r`n"), F_GuiExcluded(), T_Eq(o_ExWindow.Apply.Enabled . o_ExWindow.Change.Enabled . o_ExWindow.Delete.Enabled, "000", "nothing to do yet")
	T_NewRule("game.exe"), T_NewRule("chrome.exe", "Mój Bank"), T_Eq(o_ExWindow.List.GetCount(), 2, "rows"), T_Eq(o_ExWindow.List.GetText(2, 1) . "|" . o_ExWindow.List.GetText(2, 2), "chrome.exe|Mój Bank", "the second row")
	T_Eq(o_ExWindow.Apply.Enabled, 1, "Apply"), T_Eq(T_Saved(), "", "not saved yet"), T_Go("game.exe"), T_Eq(T_State(), "works", "not used yet"), T_Go("notepad.exe")
	T_Click(o_ExWindow.Apply), T_Eq(IsObject(o_ExWindow), 1, "Apply does not close the window"), T_Eq(o_ExWindow.Apply.Enabled, 0, "everything is saved"), T_Eq(T_Saved(), "1`tgame.exe`t`tAll`t`n1`tchrome.exe`tMój Bank`tAll`t`n", "saved")
	T_Has(FileRead(v_ConfigIni, "UTF-8"), "; Zażółć", "the rest of the file"), T_Go("game.exe"), T_Eq(T_State(), "paused, commands off", "used at once"), T_Go("x.exe", "x", true), T_Click(o_ExWindow.Close), T_Eq(IsObject(o_ExWindow), 0, "Close"), T_Eq(o_TestSpy.Messages.Length, 0, "no questions")
}

Test_Window_CloseWithoutApply()	;the same rules as in all windows of Hotstrings: Close asks, Cancel does not
{
	global
	T_Start(), F_GuiExcluded(), T_NewRule("a.exe"), o_TestSpy.Answer := "Yes", T_Click(o_ExWindow.Close)
	T_Eq(o_TestSpy.Messages.Length . IsObject(o_ExWindow), "10", "one question, window is closed"), T_Has(T_Saved(), "a.exe", "answer Yes"), o_TestSpy.Messages := []
	F_GuiExcluded(), T_NewRule("b.exe"), o_TestSpy.Answer := "No", T_Click(o_ExWindow.Close), T_Eq(InStr(T_Saved(), "b.exe"), 0, "answer No"), T_Eq(IsObject(o_ExWindow), 0, "closed"), o_TestSpy.Messages := []
	F_GuiExcluded(), T_NewRule("c.exe"), T_Click(o_ExWindow.Cancel), T_Eq(InStr(T_Saved(), "c.exe"), 0, "Cancel"), T_Eq(o_TestSpy.Messages.Length . IsObject(o_ExWindow), "00", "without a question")
}

Test_Window_ChangeDeleteTick()
{
	T_Start(), T_Rules(T_ExcludedPrograms.Rule("a.exe"), T_ExcludedPrograms.Rule("b.exe")), F_GuiExcluded(), o_ExWindow.List.Modify(2, "Select Focus"), F_GuiExcludedButtons(), T_Eq(o_ExWindow.Change.Enabled . o_ExWindow.Delete.Enabled, "11", "a row is selected")
	T_Click(o_ExWindow.Change), T_Eq(o_ExWindow.Editor.Exe.Text, "b.exe", "the selected one"), o_ExWindow.Editor.Exe.Text := "c.exe", T_Click(o_ExWindow.Editor.Ok), T_Eq(o_ExWindow.List.GetText(2, 1), "c.exe", "changed")
	o_ExWindow.List.Modify(1, "Select Focus"), T_Click(o_ExWindow.Delete), T_Eq(o_ExWindow.List.GetCount() . o_ExWindow.List.GetText(1, 1), "1c.exe", "deleted"), T_Click(o_ExWindow.Apply), T_Eq(T_Saved(), "1`tc.exe`t`tAll`t`n", "saved")
	F_GuiExcludedTicked(o_ExWindow.List, 1, false), T_Eq(o_ExWindow.Apply.Enabled, 1, "tick"), T_Click(o_ExWindow.Apply), T_Eq(T_Saved(), "0`tc.exe`t`tAll`t`n", "switched off"), T_Click(o_ExWindow.Close)
}

Test_Window_WrongName()
{
	T_Start(), F_GuiExcluded(), T_NewRule("notepad"), T_Has(o_TestSpy.Messages[1], "name of the program file", "message"), T_Eq(o_ExWindow.List.GetCount() . IsObject(o_ExWindow.Editor), "01", "the window waits for a correct name")
	T_Click(o_ExWindow.Editor.Cancel), T_Eq(IsObject(o_ExWindow.Editor), 0, "Cancel"), T_Eq(DllCall("IsWindowEnabled", "Ptr", o_ExWindow.Gui.Hwnd), 1, "the first window can be used again"), F_GuiExcludedClose()
}

Test_TwoWindows()	;both change the same file, so one of them would delete changes of the other one
{
	T_Start(), F_GuiOpenCurrent(), F_GuiExcluded(), T_Eq(IsObject(o_ExWindow), 0, "configuration window is opened"), T_Has(o_TestSpy.Messages[1], "Close", "message"), F_GuiClose(), o_TestSpy.Messages := []
	F_GuiExcluded(), F_GuiOpenCurrent(), T_Eq(IsObject(o_Gui), 0, "window Excluded programs is opened"), T_Has(o_TestSpy.Messages[1], "Close", "message"), F_GuiExcludedClose()
}

Test_ConfigurationWindowKeepsTheRules()
{
	T_Start(), T_ExcludedPrograms.Save([T_ExcludedPrograms.Rule("game.exe", "ż")], v_ConfigIni, "ExcludedPrograms"), F_GuiOpenCurrent(), o_GuiC.ShiftCapital.Value := 0, F_GuiSave(), T_Eq(T_Saved(), "1`tgame.exe`tż`tAll`t`n", "rules"), T_Eq(IniRead(v_ConfigIni, "Global", "ShiftCapital"), "0", "changed parameter"), T_Eq(o_Excluded.Rules.Length, 1, "rules are used")
}

Test_ExeContainsNewFiles()
{
	local	Source := FileRead(T_Root . "\ShiftFunctions.ahk", "UTF-8"), File := ""
	for File in ["ExcludedPrograms.ahk", "ShiftFunctions_Excluded.ahk"]
		T_Has(Source, 'FileInstall("' . File . '"', File)
}

; - - - - - - - - - - - - - - TESTED SCRIPT - - - - - - - - - - - - - -
#Include SH_UnitTests_Common.ahk
#Include ..\ShiftFunctions.ahk
#Warn All, StdOut	;otherwise warning is displayed in a window and tests are waiting for user
