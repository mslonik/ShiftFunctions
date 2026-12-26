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
F_GuiCapitalChar(Char)	;"ą" → "Ą", "@" → ""
{
	Capital := StrUpper(Char)
	return (Capital == Char) ? "" : Capital
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiCheckLetter(Config, Letter, Self)	;returns reason why the letter is not correct or "". Self = number of this letter in the list, 0 = new one.
{
	if (Letter.Key = "")
		return "Enter a key."
	if (Letter.Dia = "")
		return "Enter one character or its code, e.g. U+0105."
	if (Letter.DiaS != "") and (Letter.KeyS = "")
		return "Enter a key with Shift."
	if (Letter.DiaS != "") and (Letter.KeyS == Letter.Key)
		return "Key and key with Shift are the same."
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
