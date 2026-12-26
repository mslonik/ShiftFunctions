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
	Config := F_GuiParseIni(T_Read(A_ScriptDir . "\Polish.ini"))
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
	Loop Files, A_ScriptDir . "\*.ini"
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
	Old := T_Read(A_ScriptDir . "\Polish.ini")
	Config := F_GuiParseIni(Old)
	Before := Config.ShiftCapital
	Config.ShiftCapital := !Before
	T_Eq(F_GuiBuildIni(Old, Config) == StrReplace(Old, "ShiftCapital=" . Before, "ShiftCapital=" . !Before), 1, "only one parameter is changed")
}

Test_Build_AddLetter_KeepsFooter()
{
	Old := T_Read(A_ScriptDir . "\Polish.ini")
	Config := F_GuiParseIni(Old)
	Config.Letters.Push(F_GuiLetter("u", "ů", "U", "Ů"))
	New := F_GuiBuildIni(Old, Config)
	T_Eq(T_Letters(F_GuiParseIni(New)), "aąAĄ cćCĆ eęEĘ lłLŁ nńNŃ oóOÓ sśSŚ xźXŹ zżZŻ uůUŮ", "letters")
	T_Has(New, "[Diacritic10]`nBaseKey = u`nDiacritic = {U+016F}`nShiftBaseKey = U`nShiftDiacritic = {U+016E}`n", "new section with the same line endings")
	T_Has(SubStr(New, InStr(New, "[Diacritic10]")), "#~ http://", "comments are still at the end")
}

Test_Build_RemoveMiddle_Renumbers()
{
	Old := T_Read(A_ScriptDir . "\Czech.ini")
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
	Old := T_Read(A_ScriptDir . "\Polish.ini")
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
	T_Eq(F_GuiCapitalChar("@"), "", "character without capital letter")
}

Test_CheckLetter()
{
	Config := F_GuiParseIni("")
	Config.Letters.Push(F_GuiLetter("a", "ą", "A", "Ą"), F_GuiLetter("e", "€", "E", ""))
	T_Eq(F_GuiCheckLetter(Config, F_GuiLetter("c", "ć", "C", "Ć"), 0), "", "correct")
	T_Eq(F_GuiCheckLetter(Config, F_GuiLetter("q", "@", "", ""), 0), "", "without capital letter")
	T_Has(F_GuiCheckLetter(Config, F_GuiLetter("", "ć", "", ""), 0), "key", "no key")
	T_Has(F_GuiCheckLetter(Config, F_GuiLetter("c", "", "", ""), 0), "character", "no character")
	T_Has(F_GuiCheckLetter(Config, F_GuiLetter("c", "ć", "", "Ć"), 0), "Shift", "no key with Shift")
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

; - - - - - - - - - - - - - - TESTED SCRIPT - - - - - - - - - - - - - -
#Include %A_ScriptDir%\SH_UnitTests_Common.ahk
#Include %A_ScriptDir%\ShiftFunctions.ahk
#Warn All, StdOut	;otherwise warning is displayed in a window and tests are waiting for user
