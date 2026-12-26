# Manual tests

*SH_UnitTests.ahk* checks the logic, but it does not press real keys. This list covers the rest: real keyboard, the InputHook and other applications.

Before start: exit any running ShiftFunctions, run *SH_UnitTests.ahk* (all tests have to pass), then run *ShiftFunctions.ahk* with *Polish.ini* and open Notepad. "Tap" means: press and release alone.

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
| 26 | Everyday work for one day, together with Hotstrings application | No problems | | |
