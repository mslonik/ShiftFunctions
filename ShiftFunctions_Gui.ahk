/*
	Purpose:		Configuration window of ShiftFunctions: creates and edits configuration (.ini) files.
	Notes:		Included by ShiftFunctions.ahk, not to be run alone. Save this file as UTF-8 with BOM. Unit tests: SH_UnitTests_Gui.ahk.
	Layers:		1. Text of .ini file (F_GuiParseIni, F_GuiBuildIni).
				2. Rules (F_GuiCheckLetter, F_GuiValidate).
				3. Window. It only shows object "Config" and calls functions of layers 1 and 2.
	Config:		Object with global parameters named as in .ini file and array Letters: {Key, Dia, KeyS, DiaS, Source}, where
				KeyS and DiaS = version with Shift, Source = number of the section in the file, 0 = new one.
*/

; - - - - - - - - - - - - - - LAYER 1: TEXT OF .INI FILE - - - - - - - - - - - - - -
F_GuiReadFile(File, &Encoding)
{
	Bytes := FileRead(File, "RAW")	;otherwise AutoHotkey changes encoding on its own if there is BOM
	if (Bytes.Size >= 2) and (NumGet(Bytes, 0, "UShort") = 0xFEFF)
	{
		Encoding := "UTF-16"
		return StrGet(Bytes.Ptr + 2, (Bytes.Size - 2) // 2, "UTF-16")
	}
	Encoding := "CP28591"	;every byte is one character, so comments in any encoding are not damaged. Parameters are always ASCII.
	Skip := (Bytes.Size >= 4) and (NumGet(Bytes, 0, "UInt") & 0xFFFFFF = 0xBFBBEF) ? 3 : 0	;Windows does not find the first section if there is BOM of UTF-8
	return (Bytes.Size = Skip) ? "" : StrGet(Bytes.Ptr + Skip, Bytes.Size - Skip, "CP28591")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiWriteFile(File, Text, Encoding)	;previous version is kept as .bak; throws an error if it is not possible to write
{
	Temporary := File . ".tmp"
	if (FileExist(Temporary))
		FileDelete(Temporary)
	FileAppend(Text, Temporary, Encoding)
	if (FileExist(File))
		FileCopy(File, File . ".bak", true)
	FileMove(Temporary, File, true)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiSplitIni(Text)	;text → {Blocks: sections (the first one is text before any section), Footer: lines after the last parameter}
{
	Blocks := [{Name: "", Lines: []}], Footer := []
	Loop Parse, Text, "`n"
	{
		if (RegExMatch(A_LoopField, "^\s*\[([^\]]*)\]", &M))
			Blocks.Push({Name: Trim(M[1]), Lines: []})
		Blocks[Blocks.Length].Lines.Push(A_LoopField)
	}
	Lines := Blocks[Blocks.Length].Lines
	if (Blocks.Length > 1)
		while (Lines.Length > 1) and (!F_GuiIsParameter(Lines[Lines.Length]))
			Footer.InsertAt(1, Lines.Pop())
	return {Blocks: Blocks, Footer: Footer}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiIsParameter(Line)
{
	return RegExMatch(Line, "^\s*[^\s;#\[=][^=]*=") > 0
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiReadParam(Block, Name)
{
	for Line in Block.Lines
		if (RegExMatch(Line, "i)^\s*" . Name . "\s*=(.*)$", &M))
		{
			Value := Trim(M[1], " `t`r")
			return RegExMatch(Value, "^([`"']).*\1$") and (StrLen(Value) > 1) ? SubStr(Value, 2, -1) : Value	;the same what Windows does
		}
	return ""
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiWriteParam(Block, Name, Value, Eol, Separator := "=")
{
	Last := 1
	for i, Line in Block.Lines
	{
		if (RegExMatch(Line, "i)^(\s*" . Name . "\s*=[ \t]*)", &M))
		{
			Block.Lines[i] := M[1] . Value . (SubStr(Line, -1) = "`r" ? "`r" : "")
			return
		}
		if (F_GuiIsParameter(Line)) or (Line ~= "^\s*\[")	;after the last parameter or, if there are none, after the header
			Last := i
	}
	if (Eol != "") and (SubStr(Block.Lines[Last], -1) != Eol)	;the last line of the file could be without end of line
		Block.Lines[Last] .= Eol
	Block.Lines.InsertAt(Last + 1, Name . Separator . Value . Eol)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiGlobals()	;parameters of the section [Global]: name, default value, the biggest value
{
	return [["OverallStatus", 1, 1], ["ShiftCapital", 1, 1], ["ShiftDiacritics", 1, 1], ["ShiftCapsLock", 1, 1], ["SendLevel", 1, 3], ["MinSendLevel", 2, 3]]
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiReadGlobal(Block, Parameter)	;value or, if it is missing or wrong, default value
{
	Value := F_GuiReadParam(Block, Parameter[1])
	return IsInteger(Value) and (Value >= 0) and (Value <= Parameter[3]) ? Integer(Value) : Parameter[2]
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiFindBlock(Blocks, Name)
{
	for Block in Blocks
		if (Block.Name = Name)
			return Block
	return ""
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiParseIni(Text)
{
	Ini 		:= F_GuiSplitIni(Text)
	Config 	:= {Letters: []}
	Block	:= F_GuiFindBlock(Ini.Blocks, "Global")
	for Parameter in F_GuiGlobals()
		Config.%Parameter[1]% := IsObject(Block) ? F_GuiReadGlobal(Block, Parameter) : Parameter[2]
	for Block in Ini.Blocks
		if (Block.Name ~= "i)^Diacritic\d+$")
			Config.Letters.Push(F_GuiReadLetter(Block, Config.Letters.Length + 1))
	return Config
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiLetter(Key, Dia, KeyS, DiaS, Source := 0)
{
	return {Key: Key, Dia: Dia, KeyS: KeyS, DiaS: DiaS, Source: Source}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiReadLetter(Block, Source)
{
	Values := []
	for Name in ["BaseKey", "Diacritic", "ShiftBaseKey", "ShiftDiacritic"]
		Values.Push(F_GuiDecode(F_GuiReadParam(Block, Name)))
	return F_GuiLetter(Values[1], Values[2], Values[3], Values[4], Source)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiDecode(Text)	;"{U+0105}" → "ą", other text is not changed. Used also by F_AddDiacritic for keys.
{
	while (RegExMatch(Text, "i)\{U\+([0-9A-F]{4,6})\}", &M))
		Text := SubStr(Text, 1, M.Pos - 1) . Chr("0x" . M[1]) . SubStr(Text, M.Pos + M.Len)
	return Text
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiEncode(Text, IsKey := false)	;"ą" → "{U+0105}"; ASCII keys are written as they are
{
	Result := ""
	while (Text != "")
	{
		Code := Ord(Text)
		Result .= (IsKey) and (Code < 127) ? Chr(Code) : Format("{{}U+{:04X}{}}", Code)
		Text := SubStr(Text, Code > 0xFFFF ? 3 : 2)
	}
	return Result
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiBuildIni(OldText, Config)	;only changed parameters are changed in the text, everything else stays: comments, other parameters, line endings
{
	Eol		:= (OldText = "") or InStr(OldText, "`r`n") ? "`r" : ""	;"`n" is added when lines are joined
	Ini 		:= F_GuiSplitIni(OldText)
	if (OldText = "")
		Ini.Blocks[1].Lines := [], Ini.Footer := [""]
	Block	:= F_GuiFindBlock(Ini.Blocks, "Global")
	if (!IsObject(Block))
		Ini.Blocks.InsertAt(2, Block := {Name: "Global", Lines: ["[Global]" . Eol]})
	for Parameter in F_GuiGlobals()
		if (F_GuiReadParam(Block, Parameter[1]) = "") or (F_GuiReadGlobal(Block, Parameter) != Config.%Parameter[1]%)
			F_GuiWriteParam(Block, Parameter[1], Integer(Config.%Parameter[1]%), Eol)

	Before := [], Sections := [], After := []
	for Block in Ini.Blocks
		(Block.Name ~= "i)^Diacritic\d+$" ? Sections : Sections.Length ? After : Before).Push(Block)

	Lines := []
	for Block in Before
		Lines.Push(Block.Lines*)
	for i, Letter in Config.Letters
	{
		Block := Letter.Source ? {Name: Sections[Letter.Source].Name, Lines: Sections[Letter.Source].Lines.Clone()} : {Name: "", Lines: [Eol, "[Diacritic]" . Eol]}
		Old := F_GuiReadLetter(Block, 0)
		if (!Letter.Source) and (Lines.Length > 0) and (Trim(Lines[Lines.Length], " `t`r") = "")
			Block.Lines.RemoveAt(1)	;there is already an empty line
		Header := Letter.Source or (Block.Lines.Length = 1) ? 1 : 2
		if (Block.Name != "Diacritic" . i)
			Block.Lines[Header] := RegExReplace(Block.Lines[Header], "i)\[\s*Diacritic\d*\s*\]", "[Diacritic" . i . "]")
		for Pair in [["BaseKey", "Key"], ["Diacritic", "Dia"], ["ShiftBaseKey", "KeyS"], ["ShiftDiacritic", "DiaS"]]
			if (!Letter.Source) or !(Old.%Pair[2]% == Letter.%Pair[2]%)
				F_GuiWriteParam(Block, Pair[1], F_GuiEncode(Letter.%Pair[2]%, InStr(Pair[2], "Key")), Eol, " = ")
		Lines.Push(Block.Lines*)
	}
	for Block in After
		Lines.Push(Block.Lines*)
	Lines.Push(Ini.Footer*)

	Text := ""
	for i, Line in Lines
		Text .= (i = 1 ? "" : "`n") . Line
	return (SubStr(Text, -1) = "`r") ? Text . "`n" : Text
}

; - - - - - - - - - - - - - - LAYER 2: RULES - - - - - - - - - - - - - -
F_GuiInputChar(Text)	;text entered by user: character or its code, e.g. U+0105 → one character or "" if it is not correct
{
	Text := Trim(Text)
	if (RegExMatch(Text, "i)^\{?U\+([0-9A-F]*)\}?$", &M))
	{
		if (StrLen(M[1]) < 4) or (StrLen(M[1]) > 6)
			return ""
		Code := Integer("0x" . M[1])
		return (Code > 0x20) and (Code <= 0x10FFFF) and !((Code >= 0xD800) and (Code <= 0xDFFF)) ? Chr(Code) : ""
	}
	Rest := SubStr(Text, Ord(Text) > 0xFFFF ? 3 : 2)
	return RegExMatch(Rest, "^[\x{300}-\x{36F}]*$") ? Text : ""	;accents can be separate characters
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiCapitalKey(Key)	;character entered by the same key with Shift: "a" → "A", "2" → "@" (depends on keyboard layout) or ""
{
	if (Key = "")
		return ""
	if !(StrUpper(Key) == Key)
		return StrUpper(Key)
	Code := DllCall("VkKeyScanW", "UShort", Ord(Key), "Short")
	if (Code < 0) or (Code > 0xFF)	;there is no such key or it already needs Shift
		return ""
	State := Buffer(256, 0), Result := Buffer(16, 0)
	NumPut("UChar", 0x80, State, 0x10)	;Shift is down
	Count := DllCall("ToUnicodeEx", "UInt", Code, "UInt", 0, "Ptr", State, "Ptr", Result, "Int", 8, "UInt", 4, "Ptr", DllCall("GetKeyboardLayout", "UInt", 0, "Ptr"), "Int")	;4 = do not change state of dead keys
	Shifted := (Count = 1) ? StrGet(Result, 1, "UTF-16") : ""
	return (Shifted == Key) or (Ord(Shifted) <= 0x20) ? "" : Shifted
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiCapitalChar(Char)	;"ą" → "Ą"; "" if there is no capital letter, e.g. for "@" and "ȵ"
{
	static Small := "ꞓꞔꞑꞥꞹꟈꞡɦʝꞣɬꞧȿʂꞩꟊꟍɀᶎꞗꞙ", Capitals := "ꞒꟄꞐꞤꞸꟇꞠꞪꞲꞢꞭꞦⱾꟅꞨꟉꟌⱿꟆꞖꞘ"	;pairs from Unicode Character Database which are not known by Windows
	Capital := StrUpper(Char)
	if !(Capital == Char)
		return Capital
	Position := (StrLen(Char) = 1) ? InStr(Small, Char, true) : 0
	return Position ? SubStr(Capitals, Position, 1) : ""
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiCheckLetter(Config, Letter, Self)	;returns reason why the letter is not correct or "". Self = number of this letter in the list, 0 = new one.
{
	if (Letter.Key = "")
		return "Enter a key."
	if (Letter.Dia = "")
		return "Enter one character or its code, e.g. U+0105, or press … (F4) to choose it."
	if (Letter.DiaS != "") and (Letter.KeyS = "")
		return 'Fill in the field "Shift before".'
	if (Letter.DiaS != "") and (Letter.KeyS == Letter.Key)
		return 'Fields "Key" and "Shift before" are the same.'
	for i, Other in Config.Letters
	{
		if (i = Self)
			continue
		for Key in (Letter.DiaS != "" ? [Letter.Key, Letter.KeyS] : [Letter.Key])
			if (Key == Other.Key) and (Other.Dia != "") or (Key == Other.KeyS) and (Other.DiaS != "")
				return "Key " . Key . " is already used in no. " . i . "."
	}
	return ""
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiValidate(Config)	;returns reason why configuration cannot be saved or ""
{
	if (Config.SendLevel >= Config.MinSendLevel)
		return "Input level has to be higher than output level, otherwise typed characters are not displayed."
	if (Config.Letters.Length = 0)
		return "Add at least one letter to the list of diacritics."
	Loop Config.Letters.Length
	{
		i := Config.Letters.Length - A_Index + 1	;from the end: the later one of two the same keys is reported
		if (Reason := F_GuiCheckLetter(Config, Config.Letters[i], i))
			return "Diacritic no. " . i . ": " . Reason
	}
	return ""
}

; - - - - - - - - - - - - - - LAYER 3: WINDOW - - - - - - - - - - - - - -
; o_GuiConfig = edited copy of configuration, v_GuiRow = number of the letter shown in the fields (0 = new one). File is changed only by F_GuiWrite.
F_GuiOpenCurrent(*)	;Tray menu, hotstring
{
	F_GuiOpen(v_ConfigIni)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiOpen(File)	;"" = new file
{
	global	;assume-global mode of operation

	if (IsObject(o_Gui))	;already open: do not lose changes
	{
		F_GuiShow()
		return
	}
	if (IsObject(o_ExWindow))	;both windows change the same file
	{
		F_MsgBox(c_MB_I_Exclamation, A_ScriptName, "Close the window Excluded programs first.")
		return
	}
	F_GuiCreate()
	if (!F_GuiLoad(File))
		F_GuiLoad("")
	F_GuiShow()
	(v_GuiRow ? o_GuiC.List : o_GuiC.Key).Focus()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiShow()
{
	global	;assume-global mode of operation

	o_Gui.Show(IsObject(o_TestSpy) ? "Hide w668" : "w668")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiCreate()	;order of controls = order of Tab key; each Alt + letter (&) can be used only once
{
	global	;assume-global mode of operation
	local	i, Width

	o_Gui := Gui(, "ShiftFunctions: configuration")
	o_GuiC := {}
	o_Gui.SetFont("s10", "Segoe UI")
	o_Gui.MarginX := 14, o_Gui.MarginY := 12

	o_Gui.AddGroupBox("xm ym w640 h62", "Configuration file")
	o_GuiC.File 			:= o_Gui.AddEdit("xm+12 yp+24 w400 ReadOnly -TabStop")
	o_GuiC.Open 			:= o_Gui.AddButton("x+10 yp-1 w95 vOpen", "&Open…")
	o_GuiC.New 			:= o_Gui.AddButton("x+8 yp w95 vNew", "&New…")

	o_Gui.AddGroupBox("xm y84 w312 h128", "Functions enabled at start")
	o_GuiC.OverallStatus 	:= o_Gui.AddCheckbox("xm+12 yp+25 vOverallStatus", "&Entire application")
	o_GuiC.ShiftCapital 	:= o_Gui.AddCheckbox("xp y+6 vShiftCapital", "Shift &Capital: Shift, a → A")
	o_GuiC.ShiftDiacritics 	:= o_Gui.AddCheckbox("xp y+6 vShiftDiacritics", "Shift &Diacritics: a, Shift → ą")
	o_GuiC.ShiftCapsLock 	:= o_Gui.AddCheckbox("xp y+6 vShiftCapsLock", "Shift Caps&Lock: 3 × Shift")

	o_Gui.AddGroupBox("x342 y84 w312 h128", "Cooperation with other scripts")
	o_Gui.AddText("x354 y113 w200", "O&utput level (SendLevel)")
	o_GuiC.SendLevel 		:= o_Gui.AddDropDownList("x560 y109 w80 vSendLevel", ["0", "1", "2", "3"])
	o_Gui.AddText("x354 y145 w200", "&Input level (MinSendLevel)")
	o_GuiC.MinSendLevel 	:= o_Gui.AddDropDownList("x560 y141 w80 vMinSendLevel", ["0", "1", "2", "3"])
	o_GuiC.LevelInfo 		:= o_Gui.AddText("x354 y173 w290 h36")

	o_Gui.AddGroupBox("xm y222 w640 h324", "Diacritics: lette&rs (Enter = edit, Delete = remove, Insert = new)")	;Alt + r goes to the next control = list
	o_GuiC.List 			:= o_Gui.AddListView("xm+12 y246 w616 r8 -Multi Grid NoSort NoSortHdr vList", ["No.", "Key", "Diacritic", "Shift before", "Diacritic with Shift"])
	for i, Width in [50, 90, 160, 120, 170]
		o_GuiC.List.ModifyCol(i, Width)
	o_Gui.AddText("xm+12 y458 w34", "&Key")
	o_GuiC.Key 			:= o_Gui.AddEdit("x+4 yp-4 w44 Limit1 Center vKey")
	o_Gui.AddText("x+12 yp+4 w66", "S&hift after")
	o_GuiC.Dia 			:= o_Gui.AddEdit("x+4 yp-4 w60 vDia")
	o_GuiC.PickDia 		:= o_Gui.AddButton("x+4 yp w28 hp vPickDia", "…")
	o_Gui.AddText("x+24 yp+4 w78", "Shift &before")
	o_GuiC.KeyS 			:= o_Gui.AddEdit("x+4 yp-4 w44 Limit1 Center vKeyS")
	o_Gui.AddText("x+12 yp+4 w66", "Shif&t after")
	o_GuiC.DiaS 			:= o_Gui.AddEdit("x+4 yp-4 w60 vDiaS")
	o_GuiC.PickDiaS 		:= o_Gui.AddButton("x+4 yp w28 hp vPickDiaS", "…")
	o_GuiC.Auto 			:= o_Gui.AddCheckbox("xm+12 y492 Checked vAuto", "Fill in ca&pital letters automatically")
	o_GuiC.Add 			:= o_Gui.AddButton("x352 y487 w96 Default vAdd", "&Add next")
	o_GuiC.Change 			:= o_Gui.AddButton("x+6 yp w90 vChange", "Chan&ge")
	o_GuiC.Remove 			:= o_Gui.AddButton("x+6 yp w90 vRemove", "Remo&ve")
	o_GuiC.Info 			:= o_Gui.AddText("xm+12 y521 w616")

	o_GuiC.Save 			:= o_Gui.AddButton("x286 y558 w110 vSave", "&Save")
	o_GuiC.SaveAs 			:= o_Gui.AddButton("x+8 yp w140 vSaveAs", "Save as ne&w file…")
	o_GuiC.Cancel 			:= o_Gui.AddButton("x+8 yp w102 vCancel", "Cancel")

	o_GuiC.Open.OnEvent("Click", F_GuiOpenFile)
	o_GuiC.New.OnEvent("Click", F_GuiNew)
	o_GuiC.SendLevel.OnEvent("Change", F_GuiLevelChanged)
	o_GuiC.MinSendLevel.OnEvent("Change", F_GuiLevelChanged)
	o_GuiC.List.OnEvent("ItemSelect", F_GuiRowSelected)
	o_GuiC.List.OnEvent("DoubleClick", F_GuiEditRow)
	o_GuiC.Key.OnEvent("Change", F_GuiFieldChanged)
	o_GuiC.Dia.OnEvent("Change", F_GuiFieldChanged)
	o_GuiC.KeyS.OnEvent("Change", F_GuiFieldChanged)
	o_GuiC.DiaS.OnEvent("Change", F_GuiFieldChanged)
	o_GuiC.PickDia.OnEvent("Click", (*) => F_GuiPick("Dia"))
	o_GuiC.PickDiaS.OnEvent("Click", (*) => F_GuiPick("DiaS"))
	o_GuiC.Add.OnEvent("Click", F_GuiAdd)
	o_GuiC.Change.OnEvent("Click", F_GuiChange)
	o_GuiC.Remove.OnEvent("Click", F_GuiRemove)
	o_GuiC.Save.OnEvent("Click", F_GuiSave)
	o_GuiC.SaveAs.OnEvent("Click", F_GuiSaveAs)
	o_GuiC.Cancel.OnEvent("Click", F_GuiCancel)
	o_Gui.OnEvent("Close", F_GuiCancel)
	o_Gui.OnEvent("Escape", F_GuiCancel)
	OnMessage(0x0006, F_GuiOnActivate)	;WM_ACTIVATE
	OnMessage(0x0100, F_GuiOnKey)		;WM_KEYDOWN
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiLoad(File)	;show content of the file; returns false if it is not possible to read it
{
	global	;assume-global mode of operation
	local	Text := "", Encoding := "CP28591", Parameter

	if (File != "")
		try
			Text := F_GuiReadFile(File, &Encoding)
		catch
		{
			F_MsgBox(c_MB_I_Exclamation, A_ScriptName, "It is not possible to read the file" . "`n" . File)
			return false
		}
	v_GuiFile 	:= File
,	v_GuiText 	:= Text
,	v_GuiEncoding 	:= Encoding
,	o_GuiConfig 	:= F_GuiParseIni(Text)
,	v_GuiSaved 	:= F_GuiBuildIni(Text, o_GuiConfig)
	o_GuiC.File.Value := (File = "") ? "(new file)" : File
	for Parameter in F_GuiGlobals()
		if (Parameter[3] = 1)
			o_GuiC.%Parameter[1]%.Value := o_GuiConfig.%Parameter[1]%
		else
			o_GuiC.%Parameter[1]%.Choose(o_GuiConfig.%Parameter[1]% + 1)
	F_GuiLevelChanged()
	F_GuiFillList()
	F_GuiSelect(1)
	return true
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiFillList()
{
	global	;assume-global mode of operation
	local	i, L

	o_GuiC.List.Delete()
	for i, L in o_GuiConfig.Letters
		o_GuiC.List.Add(, i, L.Key, F_GuiDescribe(L.Dia), L.KeyS, F_GuiDescribe(L.DiaS))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiDescribe(Char)	;"ą" → "ą  U+0105"
{
	return (Char != "") and (StrLen(Char) = (Ord(Char) > 0xFFFF ? 2 : 1)) ? Char . "  U+" . Format("{:04X}", Ord(Char)) : Char
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiSelect(Row)	;show the letter in the fields; if there is no such row, show the last one or, if the list is empty, empty fields
{
	global	;assume-global mode of operation
	local	L

	v_GuiRow := Min(Row, o_GuiConfig.Letters.Length)
	L := v_GuiRow ? o_GuiConfig.Letters[v_GuiRow] : F_GuiLetter("", "", "", "")
	if (o_GuiC.List.GetNext() != v_GuiRow)
	{
		o_GuiC.List.Modify(0, "-Select")
		if (v_GuiRow)
			o_GuiC.List.Modify(v_GuiRow, "Select Focus Vis")
	}
	v_GuiLastKey := L.Key, v_GuiLastDia := L.Dia	;before the fields are changed, to not fill in capital letters
	o_GuiC.Key.Value := L.Key, o_GuiC.Dia.Value := L.Dia, o_GuiC.KeyS.Value := L.KeyS, o_GuiC.DiaS.Value := L.DiaS
	F_GuiUpdate()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiNewLetter()
{
	F_GuiSelect(0)
	o_GuiC.Key.Focus()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiRowSelected(*)	;event
{
	global	;assume-global mode of operation
	local	Row := o_GuiC.List.GetNext()

	if (Row) and (Row != v_GuiRow)
		F_GuiSelect(Row)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiEditRow(*)	;event, Enter in the list
{
	F_GuiRowSelected()
	if (v_GuiRow)
		o_GuiC.Dia.Focus()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiFieldChanged(*)	;event
{
	global	;assume-global mode of operation
	local	Key := o_GuiC.Key.Value, Dia := o_GuiC.Dia.Value, Capital

	if (o_GuiC.Auto.Value) and !((Key == v_GuiLastKey) and (Dia == v_GuiLastDia))
	{
		Capital := F_GuiCapitalChar(F_GuiInputChar(Dia))
		o_GuiC.DiaS.Value := Capital
		o_GuiC.KeyS.Value := F_GuiCapitalKey(Key)	;also if character has no capital letter, so user can choose something else
	}
	v_GuiLastKey := Key, v_GuiLastDia := Dia
	F_GuiUpdate()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiState()	;what can be done with the letter in the fields
{
	global	;assume-global mode of operation
	local	Key := Trim(o_GuiC.Key.Value), Dia := o_GuiC.Dia.Value, KeyS := Trim(o_GuiC.KeyS.Value), DiaS := o_GuiC.DiaS.Value
		,	Old 		:= v_GuiRow ? o_GuiConfig.Letters[v_GuiRow] : F_GuiLetter("", "", "", "")
		,	State 	:= {Letter: F_GuiLetter(Key, F_GuiInputChar(Dia), KeyS, F_GuiInputChar(DiaS), Old.Source)}

	State.IsChanged := !((Key == Old.Key) and (Dia == Old.Dia) and (KeyS == Old.KeyS) and (DiaS == Old.DiaS))
	State.IsSecondWrong := (Trim(DiaS) != "") and (State.Letter.DiaS = "")
	if (State.IsSecondWrong)
		State.AddReason := State.ChangeReason := 'The second field "Shift after": enter one character or its code, e.g. U+0104.'
	else
	{
		State.AddReason 	:= F_GuiCheckLetter(o_GuiConfig, State.Letter, 0)
	,	State.ChangeReason 	:= F_GuiCheckLetter(o_GuiConfig, State.Letter, v_GuiRow)
	}
	State.CanAdd 		:= (State.IsChanged) and (State.AddReason = "")
	State.Target		:= (v_GuiRow > 0) and (State.ChangeReason = "") ? v_GuiRow : 0	;number of the letter which will be changed
	if (!State.Target) and (!State.CanAdd)	;the same key as another letter in the list: it can be replaced
		State.Target 	:= F_GuiFindReplaced(State)
	State.CanChange 	:= (State.IsChanged) and (State.Target > 0)
	return State
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiFindReplaced(State)	;number of the letter with the same key, if it is the only obstacle; 0 = there is none
{
	global	;assume-global mode of operation
	local	i, Other

	if (State.IsSecondWrong)
		return 0
	for i, Other in o_GuiConfig.Letters
		if (Other.Key == State.Letter.Key) and (i != v_GuiRow)
			return (F_GuiCheckLetter(o_GuiConfig, State.Letter, i) = "") ? i : 0
	return 0
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_GuiUpdate()	;buttons and text below the fields
{
	global	;assume-global mode of operation
	local	State := F_GuiState(), L := State.Letter, Reason := v_GuiRow ? State.ChangeReason : State.AddReason
		,	NoCapital := (State.IsChanged) and (L.Dia != "") and (L.DiaS = "") and (StrLower(L.Dia) == L.Dia) and (L.KeyS != "") and (F_GuiCapitalChar(L.Dia) = "")

	o_GuiC.Add.Enabled		:= State.CanAdd
	o_GuiC.Change.Enabled	:= State.CanChange
	o_GuiC.Remove.Enabled	:= v_GuiRow > 0
	(State.CanChange and !State.CanAdd ? o_GuiC.Change : o_GuiC.Add).Opt("+Default")	;Enter in the fields: new key is added, the existing one is changed

	if (State.CanChange) and (State.Target != v_GuiRow)
		o_GuiC.Info.Text := "Key " . L.Key . " is already used in no. " . State.Target . ". Press Change to replace it." . (NoCapital ? " " . L.Dia . " has no capital letter." : "")
	else if (Reason != "") and !(State.CanAdd)
		o_GuiC.Info.Text := (State.IsChanged) or (!v_GuiRow) ? Reason : ""
	else if (NoCapital)
		o_GuiC.Info.Text := L.Dia . " has no capital letter. Leave the second field empty or choose a character with … (F4)."
	else
		o_GuiC.Info.Text := L.Key . "  →  " . F_GuiDescribe(L.Dia)
			. (L.DiaS = "" ? "        (no version with Shift before)" : "        " . L.KeyS . "  →  " . F_GuiDescribe(L.DiaS))
			. "        " . (State.CanAdd ? "(new)" : "(no. " . v_GuiRow . ")")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiAdd(*)
{
	global	;assume-global mode of operation
	local	State := F_GuiState()

	if (!State.CanAdd)
		return
	State.Letter.Source := 0
	o_GuiConfig.Letters.Push(State.Letter)
	F_GuiFillList()
	o_GuiC.List.Modify(o_GuiConfig.Letters.Length, "Vis")
	F_GuiNewLetter()	;ready for the next one
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiChange(*)	;returns true if the letter was changed
{
	global	;assume-global mode of operation
	local	State := F_GuiState(), Old

	if (!State.CanChange)
		return false
	Old := o_GuiConfig.Letters[State.Target]
	if (State.Target != v_GuiRow)	;user did not choose this letter from the list
		if (!F_GuiAsk("Key " . State.Letter.Key . " already exists in the list. Do you want to replace it?" . "`n`n"
			. "Now:" . A_Tab . F_GuiDescribeLetter(Old) . "`n"
			. "New:" . A_Tab . F_GuiDescribeLetter(State.Letter)))
			return false
	State.Letter.Source := Old.Source
	o_GuiConfig.Letters[State.Target] := State.Letter
	F_GuiFillList()
	F_GuiSelect(State.Target)
	o_GuiC.List.Focus()
	return true
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_GuiDescribeLetter(L)	;"n → ń,  N → Ń"
{
	return L.Key . " → " . L.Dia . (L.DiaS = "" ? "" : ",  " . L.KeyS . " → " . L.DiaS)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiRemove(*)
{
	global	;assume-global mode of operation

	if (!v_GuiRow)
		return
	o_GuiConfig.Letters.RemoveAt(v_GuiRow)
	F_GuiFillList()
	F_GuiSelect(v_GuiRow)
	(v_GuiRow ? o_GuiC.List : o_GuiC.Key).Focus()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiLevelChanged(*)	;event
{
	global	;assume-global mode of operation
	local	IsCorrect := Integer(o_GuiC.SendLevel.Text) < Integer(o_GuiC.MinSendLevel.Text)

	o_GuiC.LevelInfo.SetFont(IsCorrect ? "cGreen" : "cRed")
	o_GuiC.LevelInfo.Text := IsCorrect ? "OK: input is higher than output." : "Input has to be higher than output, otherwise typed characters are not displayed."
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiCollect()	;check boxes and levels → o_GuiConfig
{
	global	;assume-global mode of operation
	local	Parameter

	for Parameter in F_GuiGlobals()
		o_GuiConfig.%Parameter[1]% := Integer(Parameter[3] = 1 ? o_GuiC.%Parameter[1]%.Value : o_GuiC.%Parameter[1]%.Text)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiIsChanged()
{
	global	;assume-global mode of operation

	F_GuiCollect()
	return !(F_GuiBuildIni(v_GuiText, o_GuiConfig) == v_GuiSaved) or (F_GuiState().IsChanged)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiAsk(Text)
{
	return F_MsgBox(c_MB_I_AsteriskInfo + 4, A_ScriptName, Text) = "Yes"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiOpenFile(*)
{
	local	FileName

	if (F_GuiIsChanged()) and (!F_GuiAsk("Discard unsaved changes?"))
		return
	FileName := F_SelectFile()
	if (FileName != "")
		F_GuiLoad(FileName)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiNew(*)
{
	if (F_GuiIsChanged()) and (!F_GuiAsk("Discard unsaved changes?"))
		return
	F_GuiLoad("")
	o_GuiC.Key.Focus()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiCanSave()	;asks about the letter which was entered, but not added to the list, and checks everything
{
	global	;assume-global mode of operation
	local	State := F_GuiState(), Reason

	if (State.CanChange) and (State.Target != v_GuiRow)	;F_GuiChange asks about replacing
	{
		if (!F_GuiChange())
			return false
	}
	else if (State.CanAdd or State.CanChange)
	{
		if (F_GuiAsk("Letter in the fields is not in the list yet. Save it, too?"))
			(State.CanAdd) ? F_GuiAdd() : F_GuiChange()
	}
	else if (State.IsChanged)
		if (!F_GuiAsk("Letter in the fields is not correct:" . "`n" . (v_GuiRow ? State.ChangeReason : State.AddReason) . "`n`n" . "Save without it?"))
			return false

	F_GuiCollect()
	Reason := F_GuiValidate(o_GuiConfig)
	if (Reason != "")
	{
		F_MsgBox(c_MB_I_Exclamation, A_ScriptName, "Configuration cannot be saved." . "`n`n" . Reason)
		return false
	}
	return true
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiSave(*)
{
	global	;assume-global mode of operation

	if (v_GuiFile = "")
		F_GuiSaveAs()
	else if (F_GuiCanSave())
		F_GuiWrite(v_GuiFile)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiSaveAs(*)
{
	local	FileName

	if (!F_GuiCanSave())
		return
	FileName := F_SelectSaveFile()
	if (FileName = "")	;user cancelled
		return
	F_GuiWrite(FileName ~= "i)\.ini$" ? FileName : FileName . ".ini")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiWrite(File)	;save, close the window and use the file at once
{
	global	;assume-global mode of operation

	if !(File = v_GuiFile) and (FileExist(File)) and (!F_GuiAsk("File already exists:" . "`n" . File . "`n`n" . "Replace it?"))
		return
	try
		F_GuiWriteFile(File, F_GuiBuildIni(v_GuiText, o_GuiConfig), v_GuiEncoding)
	catch as e
	{
		F_MsgBox(c_MB_I_Exclamation, A_ScriptName, "It is not possible to save the file" . "`n" . File . "`n`n" . e.Message)
		return
	}
	F_GuiClose()
	F_LoadConfig(File)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiCancel(*)	;Cancel, Esc, closing of the window
{
	if (!F_GuiIsChanged()) or (F_GuiAsk("Close without saving of changes?"))
		F_GuiClose()
	return true	;do not hide the window
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiClose()
{
	global	;assume-global mode of operation
	local	Window := o_Gui

	o_Gui := ""
	Window.Destroy()
	F_GuiPause(false)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiPause(State)	;Shift functions would change what is typed in the fields, so they are paused, but only when the window is active
{
	global	;assume-global mode of operation

	if (State = f_GuiPaused)
		return
	f_GuiPaused := State
	if (State)
		F_PauseInput()
	else
		F_ResumeInput()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiOnActivate(wParam, lParam, Msg, Hwnd)
{
	if (IsObject(o_Gui)) and (Hwnd = o_Gui.Hwnd) or (IsObject(o_GuiPick)) and (Hwnd = o_GuiPick.Hwnd)
		F_GuiPause((wParam & 0xFFFF) != 0)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiOnKey(wParam, lParam, Msg, Hwnd)	;additional keys of controls; 0 = key is processed here
{
	if (!IsObject(o_Gui))
		return
	if (wParam = 0x73) and (Hwnd = o_GuiC.Dia.Hwnd or Hwnd = o_GuiC.DiaS.Hwnd)	;F4, the same as button beside the field
	{
		F_GuiPick(Hwnd = o_GuiC.Dia.Hwnd ? "Dia" : "DiaS")
		return 0
	}
	if (Hwnd != o_GuiC.List.Hwnd)
		return
	Switch wParam
	{
		Case 0x0D:	F_GuiEditRow()		;Enter
		Case 0x2D:	F_GuiNewLetter()	;Insert
		Case 0x2E:	F_GuiRemove()		;Delete
		Default:		return
	}
	return 0
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiStart()	;application was started without any .ini file: wait until user creates it or closes the window
{
	global	;assume-global mode of operation

	F_GuiOpen("")
	if (!IsObject(o_TestSpy))
		while (IsObject(o_Gui))
			Sleep(100)
}

; - - - - - - - - - - - - - - WINDOW WITH CHARACTERS - - - - - - - - - - - - - -
F_GuiPick(Field)	;choose character for the field "Dia" or "DiaS" of configuration window
{
	global	;assume-global mode of operation
	local	Current := F_GuiInputChar(o_GuiC.%Field%.Value), Other := F_GuiInputChar(o_GuiC.Dia.Value), Base := F_GuiBaseOf(Current)

	if (Base = "")	;there is no character yet: use the key; in case of x → ź the capital letter is looked for in Z
		Base := (Field = "Dia") ? o_GuiC.Key.Value : StrUpper(F_GuiBaseOf(Other) != "" ? F_GuiBaseOf(Other) : o_GuiC.Key.Value)
	v_GuiPickField := Field
	o_GuiPick := Gui("+Owner" . o_Gui.Hwnd, "ShiftFunctions: choose character")
	o_GuiPickC := {}
	o_GuiPick.SetFont("s10", "Segoe UI")
	o_GuiPick.MarginX := 14, o_GuiPick.MarginY := 12
	o_GuiPick.AddText("xm ym+4", "&Characters based on")
	o_GuiPickC.Letter 		:= o_GuiPick.AddEdit("x+8 yp-4 w44 Limit1 Center", Base)
	o_GuiPickC.Info 		:= o_GuiPick.AddText("x+12 yp+4 w290")
	o_GuiPick.SetFont("s13")
	o_GuiPickC.List 		:= o_GuiPick.AddListView("xm y+14 w640 r12 -Multi Grid NoSort NoSortHdr", ["Character", "Code", "Name"])
	o_GuiPick.SetFont("s10")
	o_GuiPickC.List.ModifyCol(1, "95 Center"), o_GuiPickC.List.ModifyCol(2, 85), o_GuiPickC.List.ModifyCol(3, 432)
	o_GuiPickC.Ok 			:= o_GuiPick.AddButton("xm+418 y+12 w106 Default", "OK")
	o_GuiPickC.Cancel 		:= o_GuiPick.AddButton("x+10 yp w106", "Cancel")
	o_GuiPickC.Letter.OnEvent("Change", F_GuiPickFill)
	o_GuiPickC.List.OnEvent("DoubleClick", F_GuiPickOk)
	o_GuiPickC.Ok.OnEvent("Click", F_GuiPickOk)
	o_GuiPickC.Cancel.OnEvent("Click", F_GuiPickClose)
	o_GuiPick.OnEvent("Close", F_GuiPickClose)
	o_GuiPick.OnEvent("Escape", F_GuiPickClose)
	F_GuiPickFill()
	F_GuiPickSelect(Current)
	o_Gui.Opt("+Disabled")	;until this window is closed
	o_GuiPick.Show(IsObject(o_TestSpy) ? "Hide" : "")
	(o_GuiPickC.List.GetCount() ? o_GuiPickC.List : o_GuiPickC.Letter).Focus()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_GuiPickFill(*)	;event
{
	global	;assume-global mode of operation
	local	Char, Count

	o_GuiPickC.List.Opt("-Redraw")
	o_GuiPickC.List.Delete()
	for Char in F_GuiRelated(o_GuiPickC.Letter.Value)
		o_GuiPickC.List.Add(, Char, Format("U+{:04X}", Ord(Char)), F_GuiCharName(Char))
	o_GuiPickC.List.Opt("+Redraw")
	Count := o_GuiPickC.List.GetCount()
	if (Count)
		o_GuiPickC.List.Modify(1, "Select Focus")
	o_GuiPickC.Ok.Enabled := Count > 0
	o_GuiPickC.Info.Text := (o_GuiPickC.Letter.Value = "") ? "Enter a letter, e.g. a." : Count ? Count . " characters" : "No characters. Enter another letter."
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_GuiPickSelect(Char)
{
	global	;assume-global mode of operation

	Loop o_GuiPickC.List.GetCount()
		if (o_GuiPickC.List.GetText(A_Index, 1) == Char)
			o_GuiPickC.List.Modify(A_Index, "Select Focus Vis")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_GuiPickOk(*)
{
	global	;assume-global mode of operation
	local	Row := o_GuiPickC.List.GetNext(), Char

	if (!Row)
		return
	Char := o_GuiPickC.List.GetText(Row, 1)
	F_GuiPickClose()
	o_GuiC.%v_GuiPickField%.Value := Char
	if (v_GuiPickField = "DiaS") and (o_GuiC.KeyS.Value = "")
		o_GuiC.KeyS.Value := F_GuiCapitalKey(o_GuiC.Key.Value)
	F_GuiFieldChanged()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_GuiPickClose(*)
{
	global	;assume-global mode of operation
	local	Window := o_GuiPick

	o_Gui.Opt("-Disabled")	;before the window is closed, otherwise Windows activates another application
	o_GuiPick := ""
	Window.Destroy()
	o_GuiC.%v_GuiPickField%.Focus()
	return true
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_GuiCharName(Char)	;name from Windows, e.g. "Latin Small Letter A With Ogonek"
{
	Name := Buffer(1024, 0)
	try	;it is only additional information
		DllCall("getuname\GetUName", "UShort", Ord(Char), "Ptr", Name, "Int")
	return StrGet(Name, "UTF-16")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_GuiBaseOf(Char)	;"ź" → "z", "" if it is not known
{
	if (Char != "")
		for Base, Characters in F_GuiCharacters()
			if (InStr(Characters, Char, true))
				return Base
	return ""
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_GuiRelated(Base)	;"a" → ["à", "á", …]
{
	return StrSplit(F_GuiCharacters().Get(Base, ""))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_GuiCharacters()	;base character → characters made from it. Generated from Unicode Character Database 16.0 (letters "… WITH …" and letters with accents), completed manually with ligatures and symbols.
{
	static Characters := Map(
		"!", "¡",
		'"', "„”“«»",
		"$", "€£¥¢§",
		"%", "‰",
		"'", "‚’‘‹›",
		"*", "×•",
		"+", "±",
		"-", "–—",
		".", "…·•",
		"/", "÷",
		"0", "°",
		"1", "¹½¼",
		"2", "²",
		"3", "³¾",
		"<", "≤«‹",
		"=", "≠≈",
		">", "≥»›",
		"?", "¿",
		"A", "ÀÁÂÃÄÅĀĂĄǍǞǠǺȀȂȦȺḀẠẢẤẦẨẪẬẮẰẲẴẶÆ",
		"B", "ƁƂɃḂḄḆꞖ",
		"C", "ÇĆĈĊČƇȻḈꞒꟄ",
		"D", "ĎĐƊƋḊḌḎḐḒꟇÐ",
		"E", "ÈÉÊËĒĔĖĘĚȄȆȨɆḔḖḘḚḜẸẺẼẾỀỂỄỆƏŒ",
		"F", "ƑḞꞘ",
		"G", "ĜĞĠĢƓǤǦǴḠꞠ",
		"H", "ĤĦȞḢḤḦḨḪⱧꞪ",
		"I", "ÌÍÎÏĨĪĬĮİƗǏȈȊḬḮỈỊĲ",
		"J", "ĴɈꞲ",
		"K", "ĶƘǨḰḲḴⱩꝀꝂꝄꞢ",
		"L", "ĹĻĽĿŁȽḶḸḺḼⱠⱢꝈꞭ",
		"M", "ḾṀṂⱮ",
		"N", "ÑŃŅŇƝǸȠṄṆṈṊꞐꞤŊ",
		"O", "ÒÓÔÕÖØŌŎŐƟƠǑǪǬǾȌȎȪȬȮȰṌṎṐṒỌỎỐỒỔỖỘỚỜỞỠỢꝊꝌŒ",
		"P", "ƤṔṖⱣꝐꝒꝔ",
		"Q", "ꝖꝘ",
		"R", "ŔŖŘȐȒɌṘṚṜṞⱤꞦ",
		"S", "ŚŜŞŠȘṠṢṤṦṨⱾꞨꟅꟉꟌẞ",
		"T", "ŢŤŦƬƮȚȾṪṬṮṰÞ",
		"U", "ÙÚÛÜŨŪŬŮŰŲƯǓǕǗǙǛȔȖṲṴṶṸṺỤỦỨỪỬỮỰꞸ",
		"V", "ƲṼṾꝞ",
		"W", "ŴẀẂẄẆẈⱲ",
		"X", "ẊẌ",
		"Y", "ÝŶŸƳȲɎẎỲỴỶỸỾ",
		"Z", "ŹŻŽƵȤẐẒẔⱫⱿꟆ",
		"a", "àáâãäåāăąǎǟǡǻȁȃȧᶏḁẚạảấầẩẫậắằẳẵặⱥæª",
		"b", "ƀƃɓᵬᶀḃḅḇꞗ",
		"c", "çćĉċčƈȼɕḉꞓꞔ©¢",
		"d", "ďđƌȡɖɗᵭᶁᶑḋḍḏḑḓꟈð",
		"e", "èéêëēĕėęěȅȇȩɇᶒḕḗḙḛḝẹẻẽếềểễệⱸꬴəœ€",
		"f", "ƒᵮᶂḟꞙ",
		"g", "ĝğġģǥǧǵɠᶃḡꞡ",
		"h", "ĥħȟɦḣḥḧḩḫẖⱨꞕ",
		"i", "ìíîïĩīĭįǐȉȋɨᶖḭḯỉịıĳ",
		"j", "ĵǰɉʝ",
		"k", "ķƙǩᶄḱḳḵⱪꝁꝃꝅꞣ",
		"l", "ĺļľŀłƚȴɫɬɭᶅḷḹḻḽⱡꝉꞎꬷꬸꬹ£",
		"m", "ɱᵯᶆḿṁṃꬺ",
		"n", "ñńņňƞǹȵɲɳᵰᶇṅṇṉṋꞑꞥꬻŋ№",
		"o", "òóôõöøōŏőơǒǫǭǿȍȏȫȭȯȱṍṏṑṓọỏốồổỗộớờởỡợⱺꝋꝍœº",
		"p", "ƥᵱᵽᶈṕṗꝑꝓꝕ¶",
		"q", "ɋʠꝗꝙ",
		"r", "ŕŗřȑȓɍɼɽɾᵲᵳᶉṙṛṝṟꞧꭉ®",
		"s", "śŝşšșȿʂᵴᶊṡṣṥṧṩꞩꟊꟍßſ§",
		"t", "ţťŧƫƭțȶʈᵵṫṭṯṱẗⱦþ™",
		"u", "ùúûüũūŭůűųưǔǖǘǚǜȕȗᶙṳṵṷṹṻụủứừửữựꞹꭎꭒµ",
		"v", "ʋᶌṽṿⱱⱴꝟ",
		"w", "ŵẁẃẅẇẉẘⱳ",
		"x", "ᶍẋẍꭖꭗꭘꭙ",
		"y", "ýÿŷƴȳɏẏẙỳỵỷỹỿꭚ¥",
		"z", "źżžƶȥɀʐʑᵶᶎẑẓẕⱬ",
		"Æ", "ǢǼ",
		"æ", "ǣǽ",
		"ſ", "ẛ",
		"Ʒ", "Ǯ",
		"ʒ", "ǯ",
		"Α", "ΆἈἉἊἋἌἍἎἏᾸᾹᾺΆ",
		"Ε", "ΈἘἙἚἛἜἝῈΈ",
		"Η", "ΉἨἩἪἫἬἭἮἯῊΉ",
		"Ι", "ΊΪἸἹἺἻἼἽἾἿῘῙῚΊ",
		"Ο", "ΌὈὉὊὋὌὍῸΌ",
		"Ρ", "Ῥ",
		"Υ", "ΎΫὙὛὝὟῨῩῪΎ",
		"Ω", "ΏὨὩὪὫὬὭὮὯῺΏ",
		"α", "άἀἁἂἃἄἅἆἇὰάᾀᾁᾂᾃᾄᾅᾆᾇᾰᾱᾲᾳᾴᾶᾷ",
		"ε", "έἐἑἒἓἔἕὲέ",
		"η", "ήἠἡἢἣἤἥἦἧὴήᾐᾑᾒᾓᾔᾕᾖᾗῂῃῄῆῇ",
		"ι", "ΐίϊἰἱἲἳἴἵἶἷὶίῐῑῒΐῖῗ",
		"ο", "όὀὁὂὃὄὅὸό",
		"ρ", "ῤῥ",
		"υ", "ΰϋύὐὑὒὓὔὕὖὗὺύῠῡῢΰῦῧ",
		"ω", "ώὠὡὢὣὤὥὦὧὼώᾠᾡᾢᾣᾤᾥᾦᾧῲῳῴῶῷ",
		"ϒ", "ϓϔ",
		"І", "Ї",
		"А", "ӐӒ",
		"Г", "Ѓ",
		"Е", "ЀЁӖ",
		"Ж", "ӁӜ",
		"З", "Ӟ",
		"И", "ЍЙӢӤ",
		"К", "Ќ",
		"О", "Ӧ",
		"У", "ЎӮӰӲ",
		"Ч", "Ӵ",
		"Ы", "Ӹ",
		"Э", "Ӭ",
		"а", "ӑӓ",
		"г", "ѓ",
		"е", "ѐёӗ",
		"ж", "ӂӝ",
		"з", "ӟ",
		"и", "йѝӣӥ",
		"к", "ќ",
		"о", "ӧ",
		"у", "ўӯӱӳ",
		"ч", "ӵ",
		"ы", "ӹ",
		"э", "ӭ",
		"і", "ї",
		"Ѵ", "Ѷ",
		"ѵ", "ѷ",
		"Ә", "Ӛ",
		"ә", "ӛ",
		"Ө", "Ӫ",
		"ө", "ӫ"
	)
	return Characters
}
