/*
	Purpose:		Excluded programs: Shift functions and hotstrings (sfhelp/…) are paused in programs chosen by the user, e.g. in games. Tray menu → Excluded programs….
	Description:	Windows tells when another window becomes active (EVENT_SYSTEM_FOREGROUND). The title is checked only if a rule for this program needs it, e.g. for one page in a web browser.
				The pause is the same as when a window of this application waits for the user: F_PauseInput, F_ResumeInput. Nothing is checked if there are no rules.
				Rules are saved in the configuration (.ini) file, section [ExcludedPrograms].
	License:		GNU GPL v.3. ExcludedPrograms.ahk is a copy from https://github.com/mslonik/Hotstrings (folder v2\lib), license MIT.
	Notes:		Not to be run alone, it is included by ShiftFunctions.ahk. Save this file as UTF-8 with BOM.
*/
#Requires AutoHotkey v2.0
#Include ExcludedPrograms.ahk

F_LoadExcluded()
{
	global	;assume-global mode of operation

	o_Excluded.Rules := T_ExcludedPrograms.Load(v_ConfigIni, "ExcludedPrograms")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_StartExcluded()	;at the start and after each change of the rules
{
	global	;assume-global mode of operation
	static	Hook := 0, Callback := CallbackCreate((*) => SetTimer(F_CheckActiveWindow, -1), , 7)

	if (o_Excluded.Rules.Length) and (!Hook)
		Hook := DllCall("SetWinEventHook", "UInt", 3, "UInt", 3, "Ptr", 0, "Ptr", Callback, "UInt", 0, "UInt", 0, "UInt", 0, "Ptr")	;3 = EVENT_SYSTEM_FOREGROUND
	else if (!o_Excluded.Rules.Length) and (Hook)
		DllCall("UnhookWinEvent", "Ptr", Hook), Hook := 0
	F_CheckActiveWindow()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckActiveWindow()
{
	global	;assume-global mode of operation
	local	Hwnd := T_ActiveWindow.Hwnd(), Exe := "", Title := "", IsTitle := false, IsAll := false

	if (!Hwnd)	;one window is closed and the next one is not active yet
		return
	if (o_Excluded.Rules.Length) and (!T_ActiveWindow.IsOwn(Hwnd))
	{
		Exe := T_ActiveWindow.Exe(Hwnd)
		if (IsTitle := o_Excluded.IsTitleNeeded(Exe))
			Title := T_ActiveWindow.Title(Hwnd)
		IsAll := o_Excluded.Match(Exe, Title).IsAll
	}
	SetTimer(F_CheckTitle, IsTitle ? 500 : 0)
	F_PauseInProgram(IsAll, Exe)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckTitle() => F_CheckActiveWindow()	;called by timer: the title may change without a change of the window
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PauseInProgram(State, Exe)
{
	global	;assume-global mode of operation
	static	WasSuspended := false	;by the user, standard option "Suspend Hotkeys" of the Tray menu

	if (State = f_ProgramPaused)
		return
	f_ProgramPaused := State
	if (State)
		F_PauseInput(), WasSuspended := A_IsSuspended
	if (IsObject(o_TestSpy))
		o_TestSpy.Suspended := State
	else
	{
		TraySetIcon(, , State)	;otherwise the icon would change into the letter S
		Suspend(State or WasSuspended)
	}
	A_IconTip := A_ScriptName . (State ? ": paused in " . Exe : "")
	if (!State)
		F_ResumeInput()
}
; - - - - - - - - - - - - - - window "Excluded programs" - - - - - - - - - - - - - -
F_GuiExcluded(*)	;Tray menu. The same buttons as in the same window of Hotstrings: Apply = save, Close = ask about changes, Cancel = without saving
{
	global	;assume-global mode of operation
	local	W := ""

	if (IsObject(o_Gui))	;both windows change the same file
	{
		F_MsgBox(c_MB_I_Exclamation, A_ScriptName, "Close the configuration window first.")
		return
	}
	if (IsObject(o_ExWindow))	;already open: do not lose changes
	{
		WinActivate(o_ExWindow.Gui.Hwnd)
		return
	}
	W := o_ExWindow := {Rules: F_CopyRules(o_Excluded.Rules), Editor: "", IsFilling: false}
	W.Gui := Gui("-MaximizeBox -MinimizeBox", "ShiftFunctions: excluded programs")
	W.Gui.SetFont("s10", "Segoe UI"), W.Gui.MarginX := 14, W.Gui.MarginY := 12
	W.Gui.AddText("w560", "In these programs Shift functions and hotstrings (sfhelp/…) do not work. Only rules with a tick are used.")
	W.List := W.Gui.AddListView("w560 r10 Checked -Multi NoSort NoSortHdr", ["Program", "Title of the window contains"])
	W.List.ModifyCol(1, 220), W.List.ModifyCol(2, 310)
	W.List.OnEvent("ItemCheck", F_GuiExcludedTicked), W.List.OnEvent("ItemSelect", (*) => F_GuiExcludedButtons()), W.List.OnEvent("DoubleClick", (List, Row) => Row ? F_GuiRule(Row) : 0)
	W.Add := W.Gui.AddButton("w100", "&Add…"), W.Add.OnEvent("Click", (*) => F_GuiRule(0))
	W.Change := W.Gui.AddButton("x+8 yp wp", "Chan&ge…"), W.Change.OnEvent("Click", (*) => F_GuiRule(o_ExWindow.List.GetNext()))
	W.Delete := W.Gui.AddButton("x+8 yp wp", "&Delete"), W.Delete.OnEvent("Click", (*) => F_GuiExcludedDelete())
	W.Apply := W.Gui.AddButton("Default xm y+24 w100", "A&pply"), W.Apply.OnEvent("Click", (*) => F_GuiExcludedSave())
	W.Close := W.Gui.AddButton("x+8 yp wp", "&Close"), W.Close.OnEvent("Click", (*) => F_GuiExcludedAskAndClose())
	W.Cancel := W.Gui.AddButton("x+8 yp wp", "Cancel"), W.Cancel.OnEvent("Click", (*) => F_GuiExcludedClose())
	W.Gui.OnEvent("Close", (*) => F_GuiExcludedAskAndClose()), W.Gui.OnEvent("Escape", (*) => F_GuiExcludedAskAndClose())
	F_GuiExcludedFill(1)
	W.Gui.Show(IsObject(o_TestSpy) ? "Hide" : "")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CopyRules(From)
{
	local	Rule := "", Out := []

	for Rule in From
		Out.Push(T_ExcludedPrograms.Rule(Rule.Exe, Rule.Title, , , Rule.On))
	return Out
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiExcludedFill(Selected)	;list of rules
{
	global	;assume-global mode of operation
	local	Rule := "", W := o_ExWindow

	W.IsFilling := true, W.List.Delete()
	for Rule in W.Rules
		W.List.Add(Rule.On ? "Check" : "", Rule.Exe, Rule.Title)
	if (W.Rules.Length)
		W.List.Modify(Min(Selected, W.Rules.Length), "Select Focus Vis")
	W.IsFilling := false
	F_GuiExcludedButtons()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiExcludedButtons()	;only those which have something to do
{
	global	;assume-global mode of operation
	local	W := o_ExWindow, IsSelected := W.List.GetNext() > 0, IsChanged := !T_ExcludedPrograms.Same(W.Rules, o_Excluded.Rules)

	W.Change.Enabled := IsSelected, W.Delete.Enabled := IsSelected
	if (!IsChanged) and (DllCall("GetFocus", "Ptr") = W.Apply.Hwnd)
		W.Close.Focus()
	W.Apply.Enabled := IsChanged
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiExcludedTicked(List, Row, IsTicked)	;event
{
	global	;assume-global mode of operation

	if (!IsObject(o_ExWindow)) or (o_ExWindow.IsFilling) or (!Row)
		return
	o_ExWindow.Rules[Row].On := IsTicked ? true : false
	F_GuiExcludedButtons()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiExcludedDelete()
{
	global	;assume-global mode of operation
	local	Row := o_ExWindow.List.GetNext()

	if (Row)
		o_ExWindow.Rules.RemoveAt(Row), F_GuiExcludedFill(Row)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiExcludedSave()	;returns false if it was not possible
{
	global	;assume-global mode of operation
	local	e := ""

	try
		T_ExcludedPrograms.Save(o_ExWindow.Rules, v_ConfigIni, "ExcludedPrograms")
	catch as e
	{
		F_MsgBox(c_MB_I_Exclamation, A_ScriptName, "It is not possible to save the file" . "`n" . v_ConfigIni . "`n`n" . e.Message)
		return false
	}
	o_Excluded.Rules := F_CopyRules(o_ExWindow.Rules)
	F_StartExcluded()
	F_GuiExcludedButtons()
	return true
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiExcludedAskAndClose()
{
	global	;assume-global mode of operation

	o_ExWindow.Gui.Opt("+OwnDialogs")
	if (o_ExWindow.Apply.Enabled) and (F_GuiAsk("You have changed the rules, but you have not applied the change yet." . "`n`n" . "Save the changes?")) and (!F_GuiExcludedSave())
		return true
	F_GuiExcludedClose()
	return true	;do not hide the window
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiExcludedClose()	;without saving
{
	global	;assume-global mode of operation
	local	W := o_ExWindow

	o_ExWindow := ""
	if (IsObject(W.Editor))
		W.Editor.Gui.Destroy()
	W.Gui.Destroy()
}
; - - - - - - - - - - - - - - window with one rule - - - - - - - - - - - - - -
F_GuiRule(Row)	;0 = a new rule
{
	global	;assume-global mode of operation
	local	W := o_ExWindow, Rule := Row ? W.Rules[Row] : T_ExcludedPrograms.Rule(""), E := {Row: Row}, X := 0, Y := 0

	if (IsObject(W.Editor))
		W.Editor.Gui.Destroy()
	W.Editor := E
	E.Gui := Gui("-MaximizeBox -MinimizeBox +Owner" . W.Gui.Hwnd, "Excluded programs: " . (Row ? "change the rule" : "new rule"))
	E.Gui.SetFont("s10", "Segoe UI"), E.Gui.MarginX := 14, E.Gui.MarginY := 12
	E.Gui.AddText(, "&Program: choose it from the list of running ones, or type the name of its file, e.g. game.exe")
	E.Exe := E.Gui.AddComboBox("w540 r15", T_ActiveWindow.Programs()), E.Exe.Text := Rule.Exe
	E.Gui.AddText(, "&Title of the window contains (optional; useful for pages in a web browser)")
	E.Title := E.Gui.AddEdit("w540 r1", Rule.Title)
	E.Ok := E.Gui.AddButton("Default y+20 w100", "OK"), E.Ok.OnEvent("Click", (*) => F_GuiRuleOk())
	E.Cancel := E.Gui.AddButton("x+8 yp wp", "Cancel"), E.Cancel.OnEvent("Click", (*) => F_GuiRuleClose())
	E.Gui.OnEvent("Close", (*) => F_GuiRuleClose()), E.Gui.OnEvent("Escape", (*) => F_GuiRuleClose())
	W.Gui.Opt("+Disabled"), W.Gui.GetPos(&X, &Y)
	E.Gui.Show((IsObject(o_TestSpy) ? "Hide " : "") . "x" . X + 30 . " y" . Y + 30)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiRuleOk()
{
	global	;assume-global mode of operation
	local	W := o_ExWindow, E := W.Editor, Rule := T_ExcludedPrograms.Rule(Trim(E.Exe.Text), E.Title.Value), Row := E.Row

	if (T_ExcludedPrograms.Problem(Rule) != "")
	{
		E.Gui.Opt("+OwnDialogs")
		F_MsgBox(c_MB_I_Exclamation, A_ScriptName, "Enter the name of the program file, e.g. game.exe (without a folder).")
		return
	}
	if (Row)
		Rule.On := W.Rules[Row].On, W.Rules[Row] := Rule
	else
		W.Rules.Push(Rule), Row := W.Rules.Length
	F_GuiRuleClose()
	F_GuiExcludedFill(Row)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiRuleClose()
{
	global	;assume-global mode of operation
	local	W := o_ExWindow, E := W.Editor

	W.Editor := "", W.Gui.Opt("-Disabled")	;before the window is closed, otherwise another program would become active
	E.Gui.Destroy()
}
