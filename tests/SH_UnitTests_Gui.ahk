/*
	Purpose:		Unit tests of ShiftFunctions_Gui.ahk (configuration window).
	How to run:	The same as SH_UnitTests.ahk. The window is created, but it is not shown.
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

; - - - - - - - - - - - - - - HELPERS - - - - - - - - - - - - - -
T_Read(File)	;every byte is one character, so files can be compared exactly
{
	return FileRead(File, "CP28591")
}

T_Letters(Config)	;all letters in one string
{
	Result := ""
	for L in Config.Letters
		Result .= L.Key . L.Dia . L.KeyS . L.DiaS . " "
	return RTrim(Result)
}

; - - - - - - - - - - - - - - TEXT OF .INI FILE - - - - - - - - - - - - - -
Test_Parse_Polish()
{
	Config := F_GuiParseIni(T_Read(T_Root . "\configuration\Polish.ini"))
	T_Eq(T_Letters(Config), "aąAĄ cćCĆ eęEĘ lłLŁ nńNŃ oóOÓ sśSŚ xźXŹ zżZŻ", "letters")
	T_Eq(Config.SendLevel . Config.MinSendLevel, "12", "levels")
}

Test_Parse_Settings()
{
	Config := F_GuiParseIni("[Global]`r`noverallstatus = 0`r`nShiftCapital=1`r`nShiftDiacritics=0`r`nShiftCapsLock=`r`nSendLevel=0`r`nMinSendLevel=x`r`n")
	T_Eq(Config.OverallStatus . Config.ShiftCapital . Config.ShiftDiacritics . Config.ShiftCapsLock, "0101", "empty value = default")
	T_Eq(Config.SendLevel . Config.MinSendLevel, "02", "wrong value = default")
	T_Eq(Config.Letters.Length, 0, "letters")
}

Test_Parse_EmptyText()
{
	Config := F_GuiParseIni("")
	T_Eq(Config.OverallStatus . Config.ShiftCapital . Config.ShiftDiacritics . Config.ShiftCapsLock . Config.SendLevel . Config.MinSendLevel, "111112", "default values")
}

Test_Build_AllShippedFiles_Unchanged()	;missing global parameters are added, because without them messages are displayed on each start; everything else stays
{
	Count := 0
	Loop Files, T_Root . "\configuration\*.ini"
	{
		Count++
		Old := T_Read(A_LoopFileFullPath)
		New := F_GuiBuildIni(Old, F_GuiParseIni(Old))
		Rest := New
		for Name in ["OverallStatus", "ShiftCapital", "ShiftDiacritics", "ShiftCapsLock", "SendLevel", "MinSendLevel"]
		{
			T_Eq(RegExMatch(New, "`am)^" . Name . "=") > 0, 1, A_LoopFileName . " has " . Name)
			if (!RegExMatch(Old, "`am)^" . Name . "="))
				Rest := RegExReplace(Rest, "`am)^" . Name . "=\d\R", "")
		}
		T_Eq(Rest == Old, 1, A_LoopFileName . " is not changed")
		T_Eq(F_GuiBuildIni(New, F_GuiParseIni(New)) == New, 1, A_LoopFileName . " saved again")
		T_Eq(F_GuiValidate(F_GuiParseIni(Old)), "", A_LoopFileName . " is correct")
	}
	T_Eq(Count >= 7, 1, "number of files")
}

Test_Build_ChangesOnlyOneLine()
{
	Old := T_Read(T_Root . "\configuration\Polish.ini")
	Config := F_GuiParseIni(Old)
	Before := Config.ShiftCapital
	Config.ShiftCapital := !Before
	T_Eq(F_GuiBuildIni(Old, Config) == StrReplace(Old, "ShiftCapital=" . Before, "ShiftCapital=" . !Before), 1, "only one parameter is changed")
}

Test_Build_AddLetter_KeepsFooter()
{
	Old := T_Read(T_Root . "\configuration\Polish.ini")
	Config := F_GuiParseIni(Old)
	Config.Letters.Push(F_GuiLetter("u", "ů", "U", "Ů"))
	New := F_GuiBuildIni(Old, Config)
	T_Eq(T_Letters(F_GuiParseIni(New)), "aąAĄ cćCĆ eęEĘ lłLŁ nńNŃ oóOÓ sśSŚ xźXŹ zżZŻ uůUŮ", "letters")
	T_Has(New, "[Diacritic10]`nBaseKey = u`nDiacritic = {U+016F}`nShiftBaseKey = U`nShiftDiacritic = {U+016E}`n", "new section with the same line endings")
	T_Has(SubStr(New, InStr(New, "[Diacritic10]")), "#~ http://", "comments are still at the end")
}

Test_Build_RemoveMiddle_Renumbers()
{
	Old := T_Read(T_Root . "\configuration\Czech.ini")
	Config := F_GuiParseIni(Old)
	Count := Config.Letters.Length
	Third := Config.Letters[3].Key
	Config.Letters.RemoveAt(2)
	New := F_GuiBuildIni(Old, Config)
	T_Eq(F_GuiParseIni(New).Letters.Length, Count - 1, "number of letters")
	T_Eq(F_GuiParseIni(New).Letters[2].Key, Third, "the next one has moved")
	T_Eq(InStr(New, "[Diacritic" . Count . "]"), 0, "no gap in numbers")
	T_Has(New, "[Diacritic" . Count - 1 . "]", "last number")
	T_Eq(SubStr(New, -300) == SubStr(Old, -300), 1, "comments at the end")
}

Test_Build_RemoveLast_KeepsFooter()
{
	Old := T_Read(T_Root . "\configuration\Polish.ini")
	Config := F_GuiParseIni(Old)
	Config.Letters.Pop()
	T_Eq(SubStr(F_GuiBuildIni(Old, Config), -3000) == SubStr(Old, -3000), 1, "comments at the end")
}

Test_Build_NewFile_IsReadByApplication()	;the real reading function is used
{
	global
	local Config := F_GuiParseIni(""), File := T_Dir . "\new.ini"
	Config.ShiftCapsLock := 0
	Config.MinSendLevel := 3
	Config.Letters.Push(F_GuiLetter("a", "ą", "A", "Ą"), F_GuiLetter("q", "@", "", ""), F_GuiLetter("ö", "ő", "Ö", "Ő"), F_GuiLetter('"', "😀", "", ""))
	F_GuiWriteFile(File, F_GuiBuildIni("", Config), "CP28591")
	A_Args := [File]
	F_Startup()
	T_Eq(o_TestSpy.Messages.Length, 0, "no messages")
	T_Eq(f_CapsLock . c_InputSL, "03", "settings")
	T_Eq(a_BaseKey[1] . a_BaseKey[2] . a_BaseKey[3] . a_BaseKey[4] . a_BaseKey[5] . a_BaseKey[6], 'aAqöÖ"', "keys, not only ASCII")
	T_Eq(a_Diacritic[3] . a_Diacritic[4] . a_Diacritic[6], "{U+0040}{U+0151}{U+1F600}", "characters")
}

Test_Build_KeepsUnknownText()	;value which is not one character is not damaged
{
	Old := "[Global]`r`nOverallStatus=1`r`nShiftCapital=1`r`nShiftDiacritics=1`r`nShiftCapsLock=1`r`nSendLevel=1`r`nMinSendLevel=2`r`n`r`n[Diacritic1]`r`nBaseKey=a`r`nDiacritic={U+0061}{Left}x`r`n`r`n[Other]`r`nz=1"
	T_Eq(F_GuiBuildIni(Old, F_GuiParseIni(Old)) == Old, 1, "text is the same")
}

Test_WriteFile_Backup()
{
	local File := T_Ini("a.ini")
	Old := T_Read(File)
	F_GuiWriteFile(File, "new", "CP28591")
	T_Eq(T_Read(File), "new", "file")
	T_Eq(T_Read(File . ".bak") == Old, 1, "previous version")
	T_Eq(FileExist(File . ".tmp"), "", "no temporary file")
}

Test_ReadFile_Utf16AndBom()	;UTF-16 is kept, BOM of UTF-8 is removed, because Windows does not find the first section
{
	local File := T_Dir . "\u.ini"
	FileAppend("[Global]`r`nSendLevel=0`r`n", File, "UTF-16")
	Text := F_GuiReadFile(File, &Encoding)
	T_Eq(F_GuiParseIni(Text).SendLevel . Encoding, "0UTF-16", "UTF-16")
	F_GuiWriteFile(File, Text, Encoding)
	T_Eq(IniRead(File, "Global", "SendLevel"), "0", "still readable")
	FileDelete(File)
	FileAppend("[Global]`r`nSendLevel=0`r`n", File, "UTF-8")
	Text := F_GuiReadFile(File, &Encoding)
	T_Eq(F_GuiParseIni(Text).SendLevel . Encoding . SubStr(Text, 1, 1), "0CP28591[", "UTF-8 with BOM")
}

; - - - - - - - - - - - - - - RULES - - - - - - - - - - - - - -
Test_InputChar()
{
	for Pair in [["ą", "ą"], [" ą ", "ą"], ["U+0105", "ą"], ["u+105", ""], ["{U+0105}", "ą"], ["U+", ""], ["U+D800", ""], ["U+1F600", "😀"], ["😀", "😀"], ["ab", ""], ["", ""], ["e" . Chr(0x301), "e" . Chr(0x301)]]
		T_Eq(F_GuiInputChar(Pair[1]), Pair[2], "[" . Pair[1] . "]")
}

Test_CapitalOf()
{
	T_Eq(F_GuiCapitalKey("a") . F_GuiCapitalKey("ö"), "AÖ", "letters")
	T_Eq(F_GuiCapitalKey("2") = "2", 0, "digit: key with Shift or nothing, but not the same")
	T_Eq(F_GuiCapitalKey(""), "", "empty")
	T_Eq(F_GuiCapitalChar("ą"), "Ą", "diacritic")
	T_Eq(F_GuiCapitalChar("@") . F_GuiCapitalChar("ȵ"), "", "characters without capital letter")
	T_Eq(F_GuiCapitalChar("ƞ") . F_GuiCapitalChar("ɦ") . F_GuiCapitalChar("ʂ"), "ȠꞪꟅ", "rare characters, also not known by Windows")
}

Test_CheckLetter()
{
	Config := F_GuiParseIni("")
	Config.Letters.Push(F_GuiLetter("a", "ą", "A", "Ą"), F_GuiLetter("e", "€", "E", ""))
	T_Eq(F_GuiCheckLetter(Config, F_GuiLetter("c", "ć", "C", "Ć"), 0), "", "correct")
	T_Eq(F_GuiCheckLetter(Config, F_GuiLetter("q", "@", "", ""), 0), "", "without capital letter")
	T_Has(F_GuiCheckLetter(Config, F_GuiLetter("", "ć", "", ""), 0), "key", "no key")
	T_Has(F_GuiCheckLetter(Config, F_GuiLetter("c", "", "", ""), 0), "character", "no character")
	T_Has(F_GuiCheckLetter(Config, F_GuiLetter("c", "ć", "", "Ć"), 0), "Shift before", "no key with Shift")
	T_Has(F_GuiCheckLetter(Config, F_GuiLetter("a", "á", "", ""), 0), "no. 1", "key is used")
	T_Has(F_GuiCheckLetter(Config, F_GuiLetter("c", "ć", "A", "Ć"), 0), "no. 1", "key with Shift is used")
	T_Has(F_GuiCheckLetter(Config, F_GuiLetter("c", "ć", "c", "Ć"), 0), "the same", "both keys are the same")
	T_Eq(F_GuiCheckLetter(Config, F_GuiLetter("a", "á", "A", "Á"), 1), "", "the same letter can be changed")
	T_Eq(F_GuiCheckLetter(Config, F_GuiLetter("E", "ę", "", ""), 0), "", "key without diacritic is not used")
}

Test_Validate()
{
	Config := F_GuiParseIni("")
	T_Has(F_GuiValidate(Config), "at least one", "no letters")
	Config.Letters.Push(F_GuiLetter("a", "ą", "A", "Ą"))
	T_Eq(F_GuiValidate(Config), "", "correct")
	Config.SendLevel := 2
	T_Has(F_GuiValidate(Config), "Input level", "levels")
	Config.SendLevel := 1
	Config.Letters.Push(F_GuiLetter("a", "á", "", ""))
	T_Has(F_GuiValidate(Config), "no. 2", "duplicated key")
}

; - - - - - - - - - - - - - - WINDOW - - - - - - - - - - - - - -
T_Open(Settings := "")	;open the window for a small file with one letter: a → ą
{
	global
	v_ConfigIni := T_Ini("a.ini", Settings)
	F_MenuTray()
	v_InputH.Start()
	F_GuiOpen(v_ConfigIni)
}

T_Fields(Key, Dia)	;the same what user does: change of a field, then its event
{
	o_GuiC.Key.Value := Key
	F_GuiFieldChanged()
	o_GuiC.Dia.Value := Dia
	F_GuiFieldChanged()
}

T_FieldsText()
{
	return o_GuiC.Key.Value . o_GuiC.Dia.Value . o_GuiC.KeyS.Value . o_GuiC.DiaS.Value
}

Test_Window_ShowsFile()
{
	global
	T_Open({ShiftCapital: 0, SendLevel: 0, MinSendLevel: 3})
	T_Eq(o_GuiC.OverallStatus.Value . o_GuiC.ShiftCapital.Value . o_GuiC.ShiftDiacritics.Value . o_GuiC.ShiftCapsLock.Value, "1011", "check boxes")
	T_Eq(o_GuiC.SendLevel.Text . o_GuiC.MinSendLevel.Text, "03", "levels")
	T_Eq(o_GuiC.List.GetCount() . o_GuiC.List.GetText(1, 2) . o_GuiC.List.GetText(1, 3), "1aą  U+0105", "list")
	T_Eq(T_FieldsText(), "aąAĄ", "fields show the first letter")
	T_Has(o_GuiC.File.Value, "a.ini", "file name")
	T_Eq(F_GuiIsChanged(), 0, "nothing is changed")
}

Test_Window_AddNext_IsIterative()
{
	global
	T_Open()
	T_Fields("e", "U+0119")
	T_Eq(T_FieldsText(), "eU+0119EĘ", "capital letters are filled in")
	T_Eq(o_GuiC.Add.Enabled, 1, "Add next")
	F_GuiAdd()
	T_Eq(T_FieldsText(), "", "fields are empty")
	T_Eq(o_GuiC.Add.Enabled . o_GuiC.Change.Enabled . o_GuiC.Remove.Enabled, "000", "buttons")
	T_Fields("l", "ł")
	F_GuiAdd()
	T_Eq(T_Letters(o_GuiConfig), "aąAĄ eęEĘ lłLŁ", "letters")
	T_Eq(o_GuiC.List.GetCount() . o_GuiC.List.GetText(3, 1), "33", "list")
}

Test_Window_AddByKeyboard_DefaultButton()	;Enter in a field clicks the default button
{
	global
	T_Open()
	T_Fields("e", "ę")
	T_Eq(SendMessage(0x400, 0, 0, o_Gui) & 0xFFFF, DllCall("GetDlgCtrlID", "Ptr", o_GuiC.Add.Hwnd), "new key: Add next")
	T_Fields("a", "á")
	T_Eq(SendMessage(0x400, 0, 0, o_Gui) & 0xFFFF, DllCall("GetDlgCtrlID", "Ptr", o_GuiC.Change.Hwnd), "existing key: Change")
}

Test_Window_Change()
{
	global
	T_Open()
	T_Eq(o_GuiC.Change.Enabled, 0, "nothing to change")
	T_Fields("a", "á")
	T_Eq(o_GuiC.Add.Enabled . o_GuiC.Change.Enabled, "01", "buttons")
	F_GuiChange()
	T_Eq(T_Letters(o_GuiConfig), "aáAÁ", "letters")
	T_Has(o_GuiC.List.GetText(1, 5), "U+00C1", "list")
	T_Eq(F_GuiIsChanged(), 1, "changed")
}

T_OpenTwo()	;no. 1: a → ą, no. 2: n → ń; nothing is selected
{
	T_Open()
	T_Fields("n", "ń")
	F_GuiAdd()
}

Test_Window_ExistingKey_Replace()	;key is typed, letter is not selected in the list
{
	global
	T_OpenTwo()
	T_Fields("n", "ñ")
	T_Eq(o_GuiC.Add.Enabled . o_GuiC.Change.Enabled, "01", "buttons")
	T_Has(o_GuiC.Info.Text, "already used in no. 2", "explanation")
	o_TestSpy.Answer := "No"
	F_GuiChange()
	T_Has(o_TestSpy.Messages[1], "Do you want to replace", "question")
	T_Has(o_TestSpy.Messages[1], "ń", "old letter")
	T_Has(o_TestSpy.Messages[1], "ñ", "new letter")
	T_Eq(T_Letters(o_GuiConfig) . " " . T_FieldsText(), "aąAĄ nńNŃ nñNÑ", "answer No: nothing is changed, fields are kept")
	o_TestSpy.Answer := "Yes"
	F_GuiChange()
	T_Eq(T_Letters(o_GuiConfig), "aąAĄ nñNÑ", "answer Yes: replaced")
	T_Eq(v_GuiRow, 2, "replaced letter is selected")
}

Test_Window_ExistingKey_OtherLetterSelected()	;a is selected and n is typed over it: n is replaced, a stays
{
	global
	T_OpenTwo()
	F_GuiSelect(1)
	T_Fields("n", "ñ")
	T_Eq(o_GuiC.Add.Enabled . o_GuiC.Change.Enabled, "01", "buttons")
	F_GuiChange()
	T_Eq(T_Letters(o_GuiConfig), "aąAĄ nñNÑ", "letters")
}

Test_Window_SelectedLetter_NoQuestion()
{
	global
	T_OpenTwo()
	F_GuiSelect(2)
	T_Fields("n", "ñ")
	F_GuiChange()
	T_Eq(o_TestSpy.Messages.Length . T_Letters(o_GuiConfig), "0aąAĄ nñNÑ", "changed at once")
}

Test_Window_ExistingKeyOnlyWithShift_IsBlocked()	;m cannot replace n
{
	global
	T_OpenTwo()
	T_Fields("m", "ń")
	o_GuiC.KeyS.Value := "N"
	F_GuiFieldChanged()
	T_Eq(o_GuiC.Add.Enabled . o_GuiC.Change.Enabled, "00", "buttons")
	T_Has(o_GuiC.Info.Text, "already used in no. 2", "reason")
}

Test_Window_CapitalKeyIsKept()	;ȵ has no capital letter, but N is still filled in
{
	global
	T_Open()
	F_GuiNewLetter()
	T_Fields("n", "ȵ")
	T_Eq(T_FieldsText(), "nȵN", "fields")
	T_Eq(o_GuiC.Add.Enabled, 1, "can be added without capital letter")
	T_Has(o_GuiC.Info.Text, "ȵ has no capital letter", "hint")
	F_GuiPick("DiaS")
	T_Eq(o_GuiPickC.Letter.Value, "N", "capital letter can be chosen from the list")
}

Test_Window_ReplaceAndNoCapital_BothExplained()
{
	global
	T_OpenTwo()
	T_Fields("n", "ȵ")
	T_Has(o_GuiC.Info.Text, "already used in no. 2", "key")
	T_Has(o_GuiC.Info.Text, "ȵ has no capital letter", "capital letter")
}

Test_Window_Save_ReplaceQuestion()
{
	global
	T_OpenTwo()
	T_Fields("n", "ñ")
	o_TestSpy.Answer := "No"
	F_GuiSave()
	T_Eq(o_TestSpy.Messages.Length . IsObject(o_Gui), "11", "answer No: one question, window is still open")
	o_TestSpy.Answer := "Yes"
	F_GuiSave()
	T_Eq(IsObject(o_Gui) . T_IniValue(v_ConfigIni, "Diacritic", "Diacritic2"), "0{U+00F1}", "answer Yes: saved")
}

Test_Window_Labels()
{
	global
	local Texts := "", Ctrl
	T_Open()
	for Ctrl in o_Gui
		if (Ctrl.Type = "Text") or (Ctrl.Type = "GroupBox")
			Texts .= StrReplace(Ctrl.Text, "&") . "|"
	T_Has(Texts, "Diacritics: letters (Enter = edit, Delete = remove, Insert = new)|Key|Shift after|Shift before|Shift after|", "texts")
	T_Eq(o_GuiC.List.GetText(0, 4), "Shift before", "column")
}

Test_Window_Remove()
{
	global
	T_Open()
	T_Fields("e", "ę")
	F_GuiAdd()
	F_GuiSelect(1)
	F_GuiRemove()
	T_Eq(T_Letters(o_GuiConfig), "eęEĘ", "letters")
	T_Eq(o_GuiC.List.GetText(1, 1) . T_FieldsText(), "1eęEĘ", "the next one is selected")
	F_GuiRemove()
	T_Eq(o_GuiC.List.GetCount() . T_FieldsText(), "0", "empty list")
}

Test_Window_CapitalsNotAutomatic()
{
	global
	T_Open()
	o_GuiC.Auto.Value := 0
	F_GuiNewLetter()
	T_Fields("q", "@")
	T_Eq(T_FieldsText(), "q@", "both fields with Shift are empty")
	F_GuiAdd()
	T_Eq(o_GuiConfig.Letters.Length, 2, "added")
}

Test_Window_SelectingDoesNotFillCapitals()	;letter without capital version stays without it
{
	global
	T_Open()
	F_GuiNewLetter()
	o_GuiC.Auto.Value := 0
	T_Fields("e", "€")
	F_GuiAdd()
	o_GuiC.Auto.Value := 1
	F_GuiSelect(2)
	F_GuiFieldChanged()	;late event
	T_Eq(T_FieldsText(), "e€", "fields")
	T_Eq(o_GuiC.Change.Enabled, 0, "not changed")
}

Test_Window_Levels()
{
	global
	T_Open()
	o_GuiC.SendLevel.Choose("2")
	F_GuiLevelChanged()
	T_Has(o_GuiC.LevelInfo.Text, "has to be higher", "warning")
	F_GuiSave()
	T_Has(o_TestSpy.Messages[1], "Input level", "Save is blocked")
	T_Eq(IsObject(o_Gui), 1, "window is still open")
	T_Eq(T_IniValue(v_ConfigIni, "SendLevel"), "1", "file is not changed")
	o_GuiC.MinSendLevel.Choose("3")
	F_GuiLevelChanged()
	T_Has(o_GuiC.LevelInfo.Text, "OK", "correct")
}

Test_Window_Save_AppliesAtOnce()
{
	global
	T_Open()
	F_LoadConfig(v_ConfigIni)
	o_GuiC.ShiftCapital.Value := 0
	o_GuiC.MinSendLevel.Choose("3")
	T_Fields("e", "ę")
	F_GuiAdd()
	F_GuiSave()
	T_Eq(o_TestSpy.Messages.Length, 0, "no messages")
	T_Eq(IsObject(o_Gui), 0, "window is closed")
	T_Eq(T_Menu(), "1011", "Tray menu")
	T_Eq(v_InputH.MinSendLevel . v_InputH.InProgress, "31", "InputHook")
	T_Eq(a_BaseKey.Length . a_BaseKey[3] . a_Diacritic[3], "4e{U+0119}", "diacritics")
	T_Eq(T_IniValue(v_ConfigIni, "ShiftCapital"), "0", "file")
	T_Eq(FileExist(v_ConfigIni . ".bak") != "", 1, "backup")
}

Test_Window_Save_LetterNotAdded()	;user forgot to press Add next
{
	global
	T_Open()
	T_Fields("e", "ę")
	F_GuiSave()
	T_Has(o_TestSpy.Messages[1], "not in the list", "question")
	T_Eq(T_IniValue(v_ConfigIni, "BaseKey", "Diacritic2"), "e", "answer Yes: saved")
	T_Open2 := v_ConfigIni
	F_GuiOpen(T_Open2)
	T_Fields("l", "ł")
	o_TestSpy.Answer := "No"
	F_GuiSave()
	T_Eq(T_IniValue(v_ConfigIni, "BaseKey", "Diacritic3"), "ERROR", "answer No: not saved")
}

Test_Window_Save_WrongLetter()
{
	global
	T_Open()
	F_GuiNewLetter()
	T_Fields("e", "xyz")
	o_TestSpy.Answer := "No"
	F_GuiSave()
	T_Eq(IsObject(o_Gui), 1, "window is still open, letter can be corrected")
	o_TestSpy.Answer := "Yes"
	F_GuiSave()
	T_Eq(IsObject(o_Gui), 0, "saved without it")
}

Test_Window_SaveAs()
{
	global
	local Old
	T_Open()
	Old := v_ConfigIni
	T_Fields("e", "ę")
	F_GuiAdd()
	F_GuiSaveAs()
	T_Eq(IsObject(o_Gui), 1, "cancelled: window is still open")
	o_TestSpy.FileToSave := T_Dir . "\b"
	F_GuiSaveAs()
	T_Eq(v_ConfigIni, T_Dir . "\b.ini", "new file is used, extension is added")
	T_Eq(T_IniValue(v_ConfigIni, "BaseKey", "Diacritic2") . T_IniValue(Old, "BaseKey", "Diacritic2"), "eERROR", "only the new file is changed")
}

Test_Window_NewFile()
{
	global
	T_Open()
	F_GuiNew()
	T_Eq(o_GuiC.List.GetCount() . T_FieldsText(), "0", "empty")
	F_GuiSave()
	T_Has(o_TestSpy.Messages[1], "at least one letter", "Save is blocked")
	T_Fields("e", "ę")
	F_GuiAdd()
	o_TestSpy.FileToSave := T_Dir . "\new.ini"
	F_GuiSave()
	T_Eq(v_ConfigIni . a_BaseKey[1], T_Dir . "\new.inie", "saved and used")
}

Test_Window_OpenOtherFile()
{
	global
	T_Open()
	o_TestSpy.FileToSelect := T_Ini("b.ini", {ShiftCapsLock: 0})
	F_GuiOpenFile()
	T_Eq(o_GuiC.ShiftCapsLock.Value, 0, "opened")
	T_Eq(v_ConfigIni, T_Dir . "\a.ini", "configuration in use is not changed")
}

Test_Window_Cancel()
{
	global
	local Text
	T_Open()
	Text := T_Read(v_ConfigIni)
	F_GuiCancel()
	T_Eq(o_TestSpy.Messages.Length . IsObject(o_Gui), "00", "without changes: closed, no question")
	F_GuiOpen(v_ConfigIni)
	o_GuiC.ShiftCapital.Value := 0
	o_TestSpy.Answer := "No"
	F_GuiCancel()
	T_Eq(o_TestSpy.Messages.Length . IsObject(o_Gui), "11", "answer No: still open")
	o_TestSpy.Answer := "Yes"
	F_GuiCancel()
	T_Eq(IsObject(o_Gui), 0, "answer Yes: closed")
	T_Eq(T_Read(v_ConfigIni) == Text, 1, "file is not changed")
}

Test_Window_PausesOnlyWhenActive()
{
	global
	T_Open()
	F_GuiOnActivate(1, 0, 6, o_Gui.Hwnd)
	T_Eq(v_InputH.InProgress, 0, "active")
	F_GuiOnActivate(2, 0, 6, o_Gui.Hwnd)
	T_Eq(v_InputH.InProgress, 0, "active, clicked")
	F_GuiOnActivate(0, 0, 6, o_Gui.Hwnd)
	T_Eq(v_InputH.InProgress, 1, "not active")
	F_GuiOnActivate(0, 0, 6, o_Gui.Hwnd)
	F_GuiOnActivate(1, 0, 6, o_Gui.Hwnd)
	F_GuiCancel()
	T_Eq(v_InputH.InProgress . v_OpenWindows, "10", "closed")
}

Test_Window_ListKeys()
{
	global
	T_Open()
	T_Eq(F_GuiOnKey(0x2D, 0, 0x100, o_GuiC.List.Hwnd), 0, "Insert is processed")
	T_Eq(T_FieldsText(), "", "Insert: new letter")
	F_GuiSelect(1)
	F_GuiOnKey(0x2E, 0, 0x100, o_GuiC.List.Hwnd)
	T_Eq(o_GuiConfig.Letters.Length, 0, "Delete: removed")
	T_Fields("e", "ę")
	T_Eq(F_GuiOnKey(0x2E, 0, 0x100, o_GuiC.Key.Hwnd), "", "Delete in a field is not changed")
}

Test_Window_Events()	;controls are really connected with functions
{
	global
	T_Open()
	F_GuiNewLetter()
	ControlSetText("e", o_GuiC.Key)
	Sleep(30)
	ControlSetText("ę", o_GuiC.Dia)
	Sleep(30)
	T_Eq(T_FieldsText(), "eęEĘ", "fields")
	PostMessage(0xF5, 0, 0, o_GuiC.Add)
	Sleep(50)
	T_Eq(o_GuiConfig.Letters.Length, 2, "Add next")
	PostMessage(0x100, 0x24, 0, o_GuiC.List)	;key Home; selecting by script does not raise the event
	Sleep(50)
	T_Eq(T_FieldsText(), "aąAĄ", "list")
	PostMessage(0xF5, 0, 0, o_GuiC.Save)
	Sleep(100)
	T_Eq(IsObject(o_Gui), 0, "Save")
}

Test_Window_TabOrder()
{
	global
	local Hwnd := 0, Names := ""
	T_Open()
	T_Fields("e", "ę")
	o_GuiC.Change.Enabled := true
	Hwnd := o_GuiC.Open.Hwnd
	Loop 30
	{
		Names .= GuiCtrlFromHwnd(Hwnd).Name . " "
		Hwnd := DllCall("GetNextDlgTabItem", "Ptr", o_Gui.Hwnd, "Ptr", Hwnd, "Int", false, "Ptr")
		if (Hwnd = o_GuiC.Open.Hwnd)
			break
	}
	T_Eq(Names, "Open New OverallStatus ShiftCapital ShiftDiacritics ShiftCapsLock SendLevel MinSendLevel List Key Dia PickDia KeyS DiaS PickDiaS Auto Add Change Remove Save SaveAs Cancel ", "order")
}

Test_Window_AltLetters()
{
	global
	local Used := "", Ctrl, M
	T_Open()
	for Ctrl in o_Gui
		if (RegExMatch(Ctrl.Text, "&(\w)", &M))
		{
			T_Eq(InStr(Used, M[1]), 0, "Alt+" . M[1] . " is used once")
			Used .= M[1]
		}
	T_Eq(StrLen(Used), 19, "number of letters")
}

Test_Window_OpenTwice()
{
	global
	local Hwnd
	T_Open()
	Hwnd := o_Gui.Hwnd
	F_GuiOpen(v_ConfigIni)
	T_Eq(o_Gui.Hwnd, Hwnd, "the same window")
}

Test_Window_Hotstring()
{
	global
	v_ConfigIni := T_Ini("a.ini")
	T_Hotstring("sfconfig/")
	T_Eq(IsObject(o_Gui), 1, "window")
}

Test_Start_NoIniFile_Yes()
{
	global
	F_InputArguments()
	T_Has(o_TestSpy.Messages[1], "configuration window", "question")
	T_Eq(IsObject(o_Gui), 1, "window")
	T_Eq(o_TestSpy.Exits[1], 1, "exit if nothing was saved")
}

Test_Start_NoIniFile_No()
{
	global
	o_TestSpy.Answer := "No"
	F_InputArguments()
	T_Eq(IsObject(o_Gui), 0, "no window")
	T_Eq(o_TestSpy.Exits[1], 1, "exit")
}

Test_Start_IniFileExists_NoQuestion()	;file is used and nothing is added to the folder
{
	global
	local Count := 0
	T_Ini("my.ini")
	F_InputArguments()
	T_Eq(v_ConfigIni . IsObject(o_Gui) . o_TestSpy.Exits.Length, "my.ini00", "file is used")
	Loop Files, "*.*"
		Count++
	T_Eq(Count, 1, "number of files")
}

; - - - - - - - - - - - - - - WINDOW WITH CHARACTERS - - - - - - - - - - - - - -
T_Join(List)
{
	Result := ""
	for Item in List
		Result .= Item
	return Result
}

Test_Related_Characters()
{
	for Pair in [["a", "ąáàâãäåæ"], ["A", "ĄÁÆ"], ["l", "łĺľ"], ["z", "źżž"], ["o", "óöőøœ"], ["s", "śšß"], ["e", "ęěé€"], ['"', "„”"], ["2", "²"]]
		Loop Parse, Pair[2]
			T_Eq(InStr(T_Join(F_GuiRelated(Pair[1])), A_LoopField, true) > 0, 1, A_LoopField . " for key " . Pair[1])
	T_Eq(F_GuiRelated("").Length . F_GuiRelated("ą").Length, "00", "no characters")
}

Test_Related_AllShippedDiacriticsAreKnown()	;everything used in shipped files can be found, also when key is different, e.g. x → ź
{
	Loop Files, T_Root . "\configuration\*.ini"
		for L in F_GuiParseIni(T_Read(A_LoopFileFullPath)).Letters
			for Char in [L.Dia, L.DiaS]
				if (Char != "") and (Ord(Char) > 127)
					T_Eq(F_GuiBaseOf(Char) != "", 1, A_LoopFileName . ": " . Char)
}

Test_Related_BaseOf()
{
	T_Eq(F_GuiBaseOf("ź") . F_GuiBaseOf("Ź") . F_GuiBaseOf("ß") . F_GuiBaseOf("b") . F_GuiBaseOf(""), "zZs", "base characters")
}

Test_Related_NoDuplicates()
{
	for Base in ["a", "e", "o", "s", "O", "$"]
	{
		All := T_Join(F_GuiRelated(Base))
		Loop Parse, All
			T_Eq(InStr(All, A_LoopField, true), A_Index, Base . ": " . A_LoopField . " is only once")
	}
}

Test_Pick_ForKey()
{
	global
	T_Open()
	F_GuiNewLetter()
	o_GuiC.Key.Value := "e"
	F_GuiFieldChanged()
	F_GuiPick("Dia")
	T_Eq(o_GuiPickC.Letter.Value, "e", "characters for the key")
	T_Eq(o_GuiPickC.List.GetCount(), F_GuiRelated("e").Length, "all characters")
	T_Has(o_GuiPickC.List.GetText(1, 2) . o_GuiPickC.List.GetText(1, 3), "U+00E8Latin Small Letter E With Grave", "code and name")
	T_PickSelect("ę")
	F_GuiPickOk()
	T_Eq(IsObject(o_GuiPick), 0, "window is closed")
	T_Eq(T_FieldsText(), "eęEĘ", "character and capital letters")
	T_Eq(o_GuiC.Add.Enabled, 1, "can be added")
}

T_PickSelect(Char)
{
	Loop o_GuiPickC.List.GetCount()
		if (o_GuiPickC.List.GetText(A_Index, 1) == Char)
			o_GuiPickC.List.Modify(A_Index, "Select Focus")
}

Test_Pick_CapitalOnly()	;button beside the second field changes only this field
{
	global
	T_Open()
	F_GuiPick("DiaS")
	T_Eq(o_GuiPickC.Letter.Value, "A", "capital letters")
	T_Eq(o_GuiPickC.List.GetText(o_GuiPickC.List.GetNext(), 1), "Ą", "current character is selected")
	T_PickSelect("Á")
	F_GuiPickOk()
	T_Eq(T_FieldsText(), "aąAÁ", "fields")
}

Test_Pick_KeyIsNotBase()	;x → ź: characters of z are shown
{
	global
	T_Open()
	F_GuiNewLetter()
	T_Fields("x", "ź")
	F_GuiPick("Dia")
	T_Eq(o_GuiPickC.Letter.Value . o_GuiPickC.List.GetText(o_GuiPickC.List.GetNext(), 1), "zź", "character is found")
}

Test_Pick_OtherBase()
{
	global
	T_Open()
	F_GuiNewLetter()
	o_GuiC.Key.Value := "x"
	F_GuiFieldChanged()
	F_GuiPick("Dia")
	o_GuiPickC.Letter.Value := "z"
	F_GuiPickFill()
	T_PickSelect("ź")
	F_GuiPickOk()
	T_Eq(T_FieldsText(), "xźXŹ", "fields")
}

Test_Pick_NoCharacters()
{
	global
	T_Open()
	F_GuiNewLetter()
	F_GuiPick("Dia")
	T_Eq(o_GuiPickC.List.GetCount() . o_GuiPickC.Ok.Enabled, "00", "nothing to choose")
	F_GuiPickOk()
	T_Eq(IsObject(o_GuiPick), 1, "still open")
}

Test_Pick_Cancel()
{
	global
	T_Open()
	F_GuiPick("Dia")
	T_PickSelect("á")
	F_GuiPickClose()
	T_Eq(IsObject(o_GuiPick) . T_FieldsText(), "0aąAĄ", "nothing is changed")
	T_Eq(DllCall("IsWindowEnabled", "Ptr", o_Gui.Hwnd), 1, "configuration window can be used again")
}

Test_Pick_InputIsStillPaused()
{
	global
	T_Open()
	F_GuiOnActivate(1, 0, 6, o_Gui.Hwnd)
	F_GuiPick("Dia")
	F_GuiOnActivate(0, 0, 6, o_Gui.Hwnd)
	F_GuiOnActivate(1, 0, 6, o_GuiPick.Hwnd)
	T_Eq(v_InputH.InProgress, 0, "window with characters is active")
	F_GuiPickClose()
	F_GuiOnActivate(1, 0, 6, o_Gui.Hwnd)
	F_GuiCancel()
	T_Eq(v_InputH.InProgress . v_OpenWindows, "10", "everything is closed")
}

Test_Pick_F4()
{
	global
	T_Open()
	T_Eq(F_GuiOnKey(0x73, 0, 0x100, o_GuiC.DiaS.Hwnd), 0, "F4 is processed")
	T_Eq(IsObject(o_GuiPick) . v_GuiPickField, "1DiaS", "window for the correct field")
}

; - - - - - - - - - - - - - - TESTED SCRIPT - - - - - - - - - - - - - -
#Include SH_UnitTests_Common.ahk
#Include ..\ShiftFunctions.ahk
#Warn All, StdOut	;otherwise warning is displayed in a window and tests are waiting for user
