# Manual tests

*SH_UnitTests.ahk* checks the logic, but it does not press real keys. This list covers the rest: real keyboard, the InputHook and other applications.

Before start: exit any running ShiftFunctions, run *SH_UnitTests.ahk*, *SH_UnitTests_Gui.ahk* and *SH_UnitTests_Excluded.ahk* (all tests have to pass), then run *ShiftFunctions.ahk* from the main folder with *Polish.ini* and open Notepad. "Tap" means: press and release alone.

| No. | Action | Expected | v1.1 | v2 |
| --: | :----- | :------- | :--: | :-: |
| 1 | Type `shell`, `123`, `[];',./` | The same text | | |
| 2 | Hold Shift and type `a`, `1`, `[`, `3` | `A!{#` | | |
| 3 | Tap Shift, type `ab`; tap Shift, type `11` | `Ab!1` | | |
| 4 | Type `a c e l n o s x z`, tap Shift after each letter | `ą ć ę ł ń ó ś ź ż` | | |
| 5 | Tap Shift, type `l`, tap Shift | `Ł` | | |
| 6 | Tap Shift 3 times, type `ab1`; hold Shift and type `a`; press Space (or an arrow key); tap Shift 3 times; type `b` | `AB1a b` (no space after an arrow key), CapsLock LED on, then off, no blinking | | |
| 7 | Switch CapsLock on, start the script, tap Shift 3 times | CapsLock is switched off at the first attempt | | |
| 8 | Type `a`, press both Shifts at once | Sound, `a` is not changed | | |
| 9 | Type `a`, then Delete, Insert (twice), arrow or mouse click, then tap Shift | No diacritic | | |
| 10 | Ctrl+C, Ctrl+V, Ctrl+Shift+Left, Alt+Tab, Win+Tab, Shift+Insert | Work as usual | | |
| 11 | Win+L, unlock, type `l`, tap Shift | `ł` | | |
| 12 | Type fast for a minute, with many capital letters | No lost, doubled or wrongly capital letters | | |
| 13 | Type AltGr+`a`, AltGr+`l` (Polish programmers layout) | `ą`, `ł` | | |
| 14 | `sfcdisable/`, tap Shift, type `a1` | `a1`; Tray menu shows Capital: DISABLED | | |
| 15 | `sfdisable/`, type; `sfenable/`, type | Functions are off, then on; Tray menu is correct | | |
| 16 | `sfcdisable/`, `sfsave/`, `sfreload/` | After restart Capital is still disabled | | |
| 17 | Tray menu: click each function and the status | State in the menu is changed each time | | |
| 18 | Tray menu: loaded .ini file, choose another one; again and Cancel | New diacritics work; Cancel changes nothing | | |
| 19 | Tray menu: Output (SendLevel) 0, then 1 | Hotstrings application reacts only for 1 | | |
| 20 | Start with `-scdisable`, `-sddisable`, `-sldisable` | Chosen function is disabled | | |
| 21 | `sfstop/` | Application exits | | |
| 22 | German1.ini with German layout: type `#`, `+` | `#+` | | |
| 23 | Tray menu: click the status (all DISABLED), `sfsave/`, Reload from the Tray menu, then click one function | After restart all are DISABLED; after the click this function and the status are ENABLED and it works | | |
| 24 | `sfhelp/`, `sfenable/`, `sfstatus/`: close each window with Enter, then with Space; type in Notepad again | Windows are closed, typing works as before | | |
| 25 | Tap Shift 3 times (CapsLock on); type `a`, tap Shift; type Space, tap Shift, type `a`, tap Shift; tap Shift 3 times | `Ą ą` | | |
| 26 | Type quickly: press Space, tap Shift, and only then release Space; type `s`, tap Shift | ` Ś` | | |
| 27 | Everyday work for one day, together with Hotstrings application | No problems | | |
| 28 | Tray menu: *Use InputHookManager*, OK | Application is restarted with the same .ini file, the position is ticked | | |
| 29 | Repeat tests 1 to 27 | The same results | | |
| 30 | Close the additional *AutoHotkey* process in the Task Manager, type; after 2 s type `a`, tap Shift | Typing works all the time, `ą` | | |
| 31 | Tray menu: *Use InputHookManager* again | Application is restarted, the position is not ticked, everything works | | |
| 32 | Tray menu: *Convert to executable (.exe)*, Yes; copy *ShiftFunctions.exe* to an empty folder and run it | *ShiftFunctions.exe* with the same icon is next to the script; it works alone | | |
| 33 | Tray menu: *Excluded programs…*, *Add…*, *notepad.exe*, *OK*, *Apply*; type `a`, tap Shift in Notepad, then in another program | Nothing happens in Notepad, `sfhelp/` stays there as a text, the tip of the icon says *paused in notepad.exe*; `ą` in the other program | | |
| 34 | The same window: clear the tick, *Apply*; then *Delete*, *Close*, answer *Yes* | Everything works in Notepad again | | |
| 35 | Tray menu: look at the last position | *Exit* | | |

## Configuration window

Before start: make a copy of *configuration\Polish.ini*, e.g. *Test.ini*, and use this copy. Tests 1 to 8: keyboard only, without mouse.

| No. | Action | Expected | Result |
| --: | :----- | :------- | :----: |
| 1 | `sfconfig/` | Window with content of the file in use | |
| 2 | Press Tab until the first control is reached again | Each control is visited, from top to bottom | |
| 3 | Alt + each underlined letter (without Save) | Correct control | |
| 4 | List: Insert; type `u`, Tab, `U+016F`, Enter; `r`, Tab, `U+0159`, Enter | Two letters are added with capital ones, cursor is in Key | |
| 5 | List: choose `r`, Delete; choose `u`, Enter, change the character, Enter | Letter is removed; letter is changed | |
| 6 | Insert; key `n`, character `ȵ` (F4), then *Change*: answer No, again *Change*: answer Yes | `N` is filled in at once; information that `n` is already used; question with old and new letter; after Yes the letter on the list is replaced | |
| 7 | Input level lower than output level, Alt+S | Red text; saving is blocked with explanation | |
| 8 | Correct the level, Alt+S; type `u`, tap Shift in Notepad | Window is closed, new letter works at once | |
| 9 | Repeat 4, 5 and 8 with mouse | The same | |
| 10 | Change something, Esc, answer No, then Esc and Yes | Question; window stays; window is closed, file is not changed | |
| 11 | *Save as new file…*, then *Open…* and *New…* | New file is created and used; other file is displayed; empty window | |
| 12 | Open the window, click Notepad, type `a`, tap Shift; go back to the window, type in its fields | Functions work in Notepad and are paused in the window | |
| 13 | Compare the saved file with the copy *.bak* | Only changed parameters are different, comments are kept | |
| 14 | Insert; key `a`, Tab, F4; choose `á` with arrows, Enter | List of characters for `a` with names; `á` and `Á` are in the fields | |
| 15 | Insert; key `x`, press *…* with mouse, change the letter to `z`, double click `ž` | `x`, `ž`, `X`, `Ž` in the fields | |
| 16 | Press the second *…* (in the part *Shift before*), choose another character; open it again and press Esc | Only this field is changed; Esc changes nothing | |
| 17 | Start *ShiftFunctions.ahk* in a folder without .ini files (copy also *ShiftFunctions_Gui.ahk*, *ShiftFunctions_Manager.ahk* and the folder *InputHookManager*), answer Yes | Question, then the window; application works after saving, exits after Cancel | |
| 18 | The same, answer No | *.ahk*: application exits. *.exe*: examples are unpacked to the folder *configuration* and one of them can be chosen | |
| 19 | Start *.exe* in a folder with only one .ini file | This file is used and not changed, no other .ini files are added | |
| 20 | Start *ShiftFunctions.ahk* with the parameter `Polish.ini` | No question, *configuration\Polish.ini* is used | |
