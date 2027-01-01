# Quick info

Application name: **Shift Functions**.

Operating system: Microsoft Windows Ⓡ.

Programming language: AutoHotkey (scripting language for RPA), version 2.0 or later. The last version for AutoHotkey 1.1 is 1.3.19 (tag *v1.3.19*).

License: GNU GPL v3.x (GNU's Not Unix! General Public License).

Purpose: 
1. entering diacritic characters (e.g. Polish: ą, ć, ę, ł, ó, ń, ś, ź, ż) by pressing: basic letter and next Shift modifier. 
2. entering capital characters by pressing: Shift modifier and next basic letter.
3. toggle Caps Lock mode by pressing 3x Shift modifier.
4. minimal interfere with [Hotstrings](https://github.com/mslonik/Hotstrings) application.

Author: Maciej Słojewski (🐘), http://mslonik.pl.
<br /><br />

<details><summary>Purpose, detailed</summary>

### What are diacritic characters?

[Diacritic](https://en.wikipedia.org/wiki/Diacritic) characters are based on ordinary (basic) latin letters to distinguish them by glyphs (accent, acute, grave etc.).

For example in Polish language:

| basic         |  a  |  c  |  e  |  l  |  o  |  n  |  s  |  x  |  z  |
| :------------ | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: |
| **diacritic** |  ą  |  ć  |  ę  |  ł  |  ó  |  ń  |  ś  |  ź  |  ż  |
| **no.**       |  1  |  2  |  3  |  4  |  5  |  6  |  7  |  9  |  8  |

| basic capital         |  A  |  C  |  E  |  L  |  O  |  N  |  S  |  X  |  Z  |
| :-------------------- | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: |
| **diacritic** capital |  Ą  |  Ć  |  Ę  |  Ł  |  Ó  |  Ń  |  Ś  |  Ź  |  Ż  |
| **no.**               | 10  | 11  | 12  | 13  | 14  | 15  | 16  | 18  | 17  |

### What is the purpose?

The purpose is to enable user   enter with ease diacritic characters on his (her) keyboard.

### About PC (🖥 aka. Personal Computer) keyboard (🖮)

Computer keyboard features:

- layouts (how keys are arranged on keyboard)
- form factor (size / amount of keys)

#### Keyboard layouts

- ANSI 104 key (at form factor 100%), I would call it **typical** in former part of this article
- ISO 105 key (at form factor 100%)
- Asian
- others (e.g. Focus, JIS, HHKB, legacy AT/XT)

If you wish to know more about this subject, [check it out](https://youtu.be/zIVdOidXaOw).

#### Form factor

Form factor doesn't play a major role in the following considerations. If you wish to investigate this subject, [check it out](https://youtu.be/_EZvYNF_fuA).

### What is the challenge?

The **typical** keyboard is populatd with basic latin characters and some alphanumeric characters / symbols. There is no room for additional characters. The challenge is to fit or enable to user to enter **diacritic** characters on existing layout.

### Solutions

There are discussed two approaches

- system (operating system)
- personal

#### Operating system level

I would focus only on Microsoft Windows level. There keyboard settings are associated with language. For example for Polish language we have two presettings:

- Polish (programmers),
- Polish (typist keyboard).

Of course you can also use

- "basic" English (United States keyboard layout)

Let's examine differences taking into consideration **typical** layout.

| operating system level      |                          "basic" English                          |                                                   Polish (programmers)                                                    |                                                                                   Polish (typist keyboard)                                                                                   |
| :-------------------------- | :---------------------------------------------------------------: | :-----------------------------------------------------------------------------------------------------------------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------: |
| general tactics description | No diacritics. Only latin characters. No "dead key". AltGr = Alt. | Keyboard keycaps as for English "basic". Diacritics located "under" basic characters. Access via "dead key" (~) or AltGr. | Specific keyboard layout (keycaps) for basic layer where diacritics are directly available and AltGr for layer with additional alphanumeric keys. "Dead key" is also applied as alternative. |
| general tactics in short    |                           no diacritics                           |                                  English keycaps, concept of layer (AltGr), dead key (~)                                  |                                                                    Polish keycaps, concpet of layer (AltGr), dead key (~)                                                                    |
| dominant tactics            |                          not applicable                           |                                         English keycaps, concept of layer (AltGr)                                         |                                                                           Polish keycaps, concpet of layer (AltGr)                                                                           |

By dominant tactics I understand how people actually use keyboard to enter diacritics.

Let's sum up:

- there are not enough room to "fit them all": not enough room on hardware platform to keep all required symbols on keys,
- to enter specific keys user has to press most of the time more than one key,
- now it is the choice which keys to choose for which layer and how to organize layers.

Operating system uses the following concepts, which will be described below in details:

- layers,
- dead key(s),
- sticky keys.

<br /><br />

#### Concpet of layers

Concept of layers is well known and intuitive to anybody who uses keyboard. Even when just plain latin alphabet is used, it consists of 26 letters: ordinary and… next 26 capital. To reduce space occupied we have only 26 letters and **modifiers** (Shift keys) in order to get to capital letters. Additionally we have also key to permanently switch between both layers called CapsLock.

Only primary letters are accessible on "primary" layer. Contrary to that, what we see most of the time on keycaps are actually… capital letters what can be misleading, but improves readability of caycaps.

To enter capital letter we have to "switch" to "secondary" (or shifted) layer. We do it by "glueing" Shift key with letter we want to capitalize (shift from ordinary to capital), what usually is indicated by "+" sign, e.g. Shift + a = A.

The mechanism is to press Shift key down and then press down and release ordinary character and finally to release Shift key. Thanks to the springs within each key we need only to press it. Or, alternatively, switch the layer with CapsLock, press chosen character and press it again to return to primary layer. To make life easier and speed up process of pressing two keys concurrently, two Shift keys are available (Left and Right). User may use both hands to enter single diacritic character: one hand's finger presses Shift key, the second hand's finger presses chosen character. Interchangeably, to easier handle positions of keys to be entered.

So the layers are "alternatives" for entering information from keyboard to a PC.

Switching between layers:

- temporary switching with modifiers, means "for time when modifier key is down". So to enter few characters from other layer user must press down special key, actually pressing two keys (modifier + actual key); note that special key by itself do not produce any character,
- permanent switching, means "for time when other layer is active"; so to enter few characters from other layer user must just switch to that layer.

Keys used for temporary switching between layers are called **modifiers**. In terms of Microsoft Windows these are: Shift, Alt, Ctrl (aka Control) and Windows (aka Win).

For temporary switching example for Polish (programmers) keyboard layout to get diacritic character "ą" user can press down dedicated for that purpose right Alt (called AltGr), then press down additionally ("+") "a", then release "a" and release right Alt.

For permanent switching example is entering entire word in capital letters, e.g. "DIACRITIC". To enter that word user can switch to shift / capital layer by pressing dedicated key called CapsLock and then press ordinary letters: "diacritic". This key usually has in-built feature that it provides visual feedback to user informing which layer is active: if LED light is lit it means usually shift / capital layer is active.

<br /><br />

#### Concept of dead key(s)

Alternative solution coming from era of mechanical typewriters. The dead key is pressed and released before striking the key to be modified. In Microsoft Windows there is no indication to the user that a dead key has been struck, so the key appears dead (nothing immediately happens). The dead key temporarily changes the mapping of the keyboard for the next keystroke to enable diacritic character.

For example for Polish (programmers) keyboard layout to get diacritic character "ą" user can press "~" (nothing will appear on the screen = key pressing is "dead") and then "a". To get actually "~" on the screen, user has to press "~" twice, as the first pressing is "dead".

For more thorough explanation consult [Wikipedia](https://en.wikipedia.org/wiki/Dead_key).

<br /><br />

#### Concept of sticky keys

Sticky keys is attempt to use modifiers (Shift, Alt, Ctrl, Win) not in parallel (modifier "+" actual character), what is the default mechanism, but in serial (modifier, actual character). The difference is shown in the following table.

|         | default behaviour (parallel) | sticky keys (serial) |
| :------ | :--------------------------: | :------------------: |
|         |            Alt D             |        Alt D         |
|         |             a D              |        Alt U         |
|         |             a U              |         a D          |
|         |            Alt U             |         a U          |
| result: |              ą               |          ą           |

Again:

- parallel: two fingers at the same time,
- serial: even one finger at the same time.

Comment:

- sticky keys works only for modifiers,
- the mechanism works "forward" as pressing modifier forecasts that next key will be altered,
- it is possible to create mechanism which works "backward": after modifier key is pressed the previous key is converted into diacritic.

<br /><br />

#### Quality features

The following quality feastures are used to compare above mechanisms at operating system level for purpose of entering diacritic keys:

- how many keys have to be pressed to get diacritic character,
- do keys have to pressed concurrently,
- ergonomy: use of two fingers all the time
- dead key(s),
- sticky key(s) "forward",
- sticky key(s) "backward".

<br /><br />

#### Comparison of quality features provided by operating system

| quality feature                      | basic English | Polish programmers | Polish typist |
| :----------------------------------- | :-----------: | :----------------: | :-----------: |
| how many keys have to be pressed     |      n/a      |         2          |       1       |
| do keys have to pressed concurrently |      n/a      |        yes         |      no       |
| ergonomy: use of two fingers         |      n/a      |        yes         |      no       |
| dead key                             |      n/a      |        yes         |      yes      |
| sticky key "forward"                 |      n/a      |      yes (?)       |    yes (?)    |
| sticky key "backward"                |      n/a      |         no         |      no       |

? = untested by author, but plausible

<br /><br />

#### Personal

Pressing the secondary [AltGr = alternate graphic](https://en.wikipedia.org/wiki/AltGr_key) is probably the most widespread tactics, but quite problematic:

- There are two **Alt** key modfifiers on each keyboard, but for entering diacritics only the right one is used (AltGr), what for touch typist is unnatural.
- At typical keyboard it is not easy to reach any **Alt** key by any finger (nor pinky neither thumb).
- The dominant tactics says about pressing down the modifier and then, when modifier is pressed, pressing preliminary key and finally releasing modifier. As a consequence at least two fingers are involved, in parallel ("+"). As there is only one **AltGr** on the keyboard, sometimes two fingers of the same palm should be active. It has nothing to do with ergonomics.

Actually only **Shift** modifiers are ready to be pressed easily, but with the weakiest finger (pinky). The rest of modifiers are for incidental use and may even require looking into keyboard, what again has nothing to do with ergonomics.

Modifier keys are "dead" by definition. It means pressing them alone produce no character.

Taking into consideration above statements I've prepared the following tactics:

| tactics             | example user input | example user output | application name | my favorite |
|:------------------- |:------------------:|:-------------------:|:----------------:|:-----------:|
| dead key            |         /a         |          ą          |    Hotstrings    |             |
| hotstring           |         a^         |          ą          |    Hotstrings    |             |
| sticky key backward |      a/<Shift/>    |          ą          | Shift Functions  |      ☑      |
| dead key            |         /a         |          ą          |    Hotstrings    |             |
| double  tripple     |  aa                | ą                   |  Double Diacritic|             |



<br /><br />

#### Comparison of quality features, personal software

| quality feature                      | dead key | hotstring | sticky backward | double |
| :----------------------------------- | :------: | :-------: | :-------------: | :----: |
| how many keys have to be pressed     |    2     |     2     |        2        | 2 / 3  |
| do keys have to pressed concurrently |    no    |    no     |       no        |   no   |
| ergonomy: use of two fingers         |    no    |    no     |       no        |   no   |
| dead key                             |    no    |    no     |       no        |   no   |
| sticky key "forward"                 |   n/a    |    n/a    |       n/a       |  n/a   |
| sticky key "backward"                |   n/a    |    n/a    |       yes       |  n/a   |

<br /><br />

## Dead key (Hotstrings)

My personal modification relies on fact that dead key

- should be located in convenient area of keyboard,
- I don't mind if its pressing will be visible to user, so actually it can be "not dead".

The notion "convenient area of keyboard" means actually 4x key rows which can be easily reached without loosing contact between wrists and surface layer where keyboard is located. Taking into consideration ANSI layer and QWERTY keys layout there are actually only few good candidates: "/", "[", "]", "'". Unfortunately all of them are within reach of right pinky finger, what again (as with AltGr) destroys ergonomic symmetry. From within mentioned candidates the slash "/" seems to be the best ex equo with "'" as chances that any of them will be present within normal text are low.

The tactics can be easily realized with use of [Hotstrings](https://github.com/mslonik/Hotstrings) applcation, for whhich dedicated library [DiacriticsDeadkey_Polish.csv](https://github.com/mslonik/Hotstrings-Libraries/blob/main/DiacriticsDeadkey_Polish.csv) could be downloaded.

<br /><br />

## Hotstring (Hotstrings)

Hotstrings in form of basic letter, trigger. As a trigger always caret ("^") is aplied. For example:
a^ → ą.

This tactics can be easily realized with use of [Hotstrings](https://github.com/mslonik/Hotstrings) applcation, for whhich dedicated library [DiacriticsHotstrings.csv](https://github.com/mslonik/Hotstrings-Libraries/blob/main/DiacriticsHotstrings.csv) could be downloaded. The library uses menu to enable choice for various diacritic characters. It is useful to have such library for seldomly used diacritic characters.

<br /><br />

## Sticky key backward (Shift Functions)

The **Shift Functions** application slightly modifies the tactics:

- primary keys are pressed as usual,
- as secondary keys any **Shift** key can be used (R or L) as modifiers (sticky keys),
- **Shift** modifiers (sticky keys) are just pressed and released as any other key.

Example: a{Shift} → ą

**Remark**

Thanks to the fact application runs standalone it uses its own triggerstring recognizer. It can interfere with other scripts, so order of launching could play important role. Therefore it is advised to run this application after the main Hotstrings application.

See dedicated application [Shift Diacritics]() for further details.

<br /><br />

## Double / tripple (Double Diacritic) 
</details>

## Examples of use

<details><summary>Legend:</summary>
- S → Shift
- L → Left
- R → Right
- D → Down
- U → Up
- A → Alt
- + → concurrent pressing of two or more keys
- CS → Caps Lock 
- T → toggle
- BS → Backspace
</details>

### Function *Shift diacritics* = entering diacritic characters
by pressing: basic letter and next Shift modifier:

| Result | Usual (default) way of entering diacritic Polish characters: | When **ShiftFunctions** is enabled:  |
| ---  | ------------------------------------------------------------ | --------------------------------- |
| ą    | \<RA D\> + \<a D\> \<a U\> \<RA U\>                      | \<a D\> \<a U\> \<RS D\> \<RS U\> |
| Ą    | \<RS D\> + \<RA D\> + \<a D\> \<a U\> \<RA U\> \<RS U\>  | \<RS D\> \<RS U\> \<a D\> \<a U\> \<RS D\> \<RS U\> |

### Function *Shift Capital* = entering capital characters
by pressing: Shift modifier and next basic letter:

| Result    | Usual (default) way of entering capital characters: | When **ShiftFunctions** is enabled:   |
| ---       | --------------------------------------------------- | ------------------------------------- |
| A         | \<RS D\> + \<a D\> \<a U\> \<RS U\>             | \<RS D\> \<RS U\> \<a D\> \<a U\> |

### Function *Shift Capslock* = toggle Caps Lock mode 
by pressing 3x Shift modifier:

| Result    | Usual (default) way of entering Caps Lock mode: | When **ShiftFunctions** is enabled:   |
| ---       | --------------------------------------------------- | ------------------------------------- |
| CS T      | \<CS D\> \<CS U\>             | \<RS D\> \<RS U\> \<RS D\> \<RS U\> \<RS D\> \<RS U\> |e

### Minimal interference with [Hotstrings](https://github.com/mslonik/Hotstrings) application
or any other AutoHotkey script.

Any character modified by **ShiftFunctions** script is fed back (send back) to keyboard input buffer. Thanks to that modified characters (e.g. diacritic characters) can be part of AutoHotkey triggerstrings.

### Common keyboard with [Hotstrings](https://github.com/mslonik/Hotstrings) (InputHookManager)
Normally **ShiftFunctions** reads the keyboard itself: it blocks each letter and sends it again. If **Hotstrings** is running, too, both programs read the same keys and write at the same time.

From version 2.2.0 both can use one small helper program, [InputHookManager](https://github.com/mslonik/InputHookManager). It reads the keyboard once, asks first **ShiftFunctions** and then **Hotstrings**, and only it writes to the screen:

`keyboard → InputHookManager → ShiftFunctions → Hotstrings → screen`

To switch it on: tray menu → *Use InputHookManager*. The application is restarted. To switch it off, choose the same position again. It is off by default. The setting is saved in the configuration (.ini) file as *UseInputHookManager*.

| | Switched off | Switched on |
| :--- | :--- | :--- |
| Ordinary letters | blocked and sent again | go directly to the screen |
| Letter after tapped *Shift* | the same | held back for less than a millisecond, until **ShiftFunctions** answers |
| Order of starting **ShiftFunctions** and **Hotstrings** | important | not important |
| Functions, settings, hotstrings | | the same |

You do not have to install anything: the helper program is in the folder *InputHookManager* and inside of the executable file. It starts and closes automatically and has no icon. In the *Task Manager* it is called *AutoHotkey* or *ShiftFunctions*. It can be used also without **Hotstrings**.

## Installation
1. Install [AutoHotkey](https://www.autohotkey.com/) version 2.0 or later.
2. Download this repository: button *Code* → *Download ZIP*, or `git clone`. Keep all files together: *ShiftFunctions.ahk* needs *ShiftFunctions_Gui.ahk*, *ShiftFunctions_Manager.ahk*, *ShiftFunctions_Excluded.ahk*, *ExcludedPrograms.ahk*, *ConvertToExe.ahk* and the folders *InputHookManager* and *configuration*.
3. Run *ShiftFunctions.ahk*.
4. You will be asked to choose a configuration (.ini) file from the folder *configuration*, e.g. *Polish.ini*. If there is none, you can create it in the [configuration window](#configuration-window).

| Folder | Content |
| :----- | :------ |
| *configuration* | Configuration (.ini) files. Your own files can be here or next to *ShiftFunctions.ahk*, both places are searched. |
| *InputHookManager* | [Helper program](#common-keyboard-with-hotstrings-inputhookmanager) which reads the keyboard. |
| *tests* | [Tests](#tests), only for developers. |
| *attachments* | Pictures for this page. |

### Executable file
The executable file (*ShiftFunctions.exe*) is not stored in this repository anymore, **for security reasons**:
- it is not possible to review the content of an executable file, contrary to the script, so you would have to trust that it was really made from this code;
- an executable file in a repository could be replaced with a harmful one, and it would be difficult to notice;
- executable files made from scripts are often reported by antivirus programs, also when they are harmless.

You do not need it if AutoHotkey is installed: just run *ShiftFunctions.ahk*. If you want to have it, e.g. for a computer without AutoHotkey, make it on your own:
1. Install the compiler **Ahk2Exe**: run *AutoHotkey Dash* from the Start menu and choose *Compile*. If the compiler is missing, you are asked whether to download it.
2. Run *ShiftFunctions.ahk*, click its icon next to the clock with the right mouse button and choose *Convert to executable (.exe)*. After several seconds *ShiftFunctions.exe* (64-bit) is ready, next to the script.

The same from the command line (*cmd*), in the folder with the script. The file gets the default icon of AutoHotkey then:
```
"C:\Program Files\AutoHotkey\Compiler\Ahk2Exe.exe" /in ShiftFunctions.ahk /out ShiftFunctions.exe /base "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe"
```
All necessary files, including example .ini files, are packed into the executable file, so all files of this repository should be in the folder during compilation.

## Branches and versions
| Branch   | AutoHotkey | Content |
| :------- | :--------: | :------ |
| *master* | 2.0+       | Released version. Recommended for users. |
| *ahk-v2* | 2.0+       | Code for AutoHotkey v2: new functions are prepared and tested here, then moved to *master*. |
| *v.1.1.x* | 1.1.34+   | Code for AutoHotkey 1.1, starting from version 1.3.19. No new functions, only corrections if they are necessary. |

Each release has its tag, e.g. [v2.1.0](https://github.com/mslonik/ShiftFunctions/tree/v2.1.0) or [v1.3.19](https://github.com/mslonik/ShiftFunctions/tree/v1.3.19), the last release for AutoHotkey 1.1.

## Application control
The are available the following ways to control **ShiftFunctions** behavior, enabling / disabling :
- system tray icon – by clicking on script icon;
- command line parameters – on time of application start up;
- hotstrings – on time of running frow whichever window.

### System tray icon
Microsoft Windows 10: left click on SystemTray **<** icon (*Show hidden icons*):
![](attachments/Pastedimage20230111230254.png)

Right click on **ShiftFunctions** icon:

![](/attachments/Pastedimage20230111230320.png)

The following options are available:

![Tray menu](attachments/TrayMenu.png)

- *status* and *function Shift Capital*, *Shift Diacritics*, *Shift CapsLock*: left click toggles them (ENABLED ↔ DISABLED). Status is related to the entire application.
- *Input (MinSendLevel) value*, *Output (SendLevel) value*: cooperation with other AutoHotkey scripts. Input has to be higher than output.
- *loaded .ini file*: name of the file in use; left click to choose another one.
- *Use InputHookManager*: the keyboard is read by a [helper program](#common-keyboard-with-hotstrings-inputhookmanager), common with **Hotstrings**.
- *Excluded programs…*: programs in which everything is paused, see [Excluded programs](#excluded-programs).
- *Convert to executable (.exe)*: makes *ShiftFunctions.exe*, see [Executable file](#executable-file).
- *Configuration…*: opens the [configuration window](#configuration-window).
- *Hotstrings*: list of [hotstrings](#hotstrings).
- *Save configuration to current .ini file*: saves which functions are enabled now.
- *Reload*: starts the application again.
- The remaining options are standard ones of AutoHotkey, the last one is *Exit*. Some of them are not displayed by the executable file.

### Configuration window
Choose *Configuration…* from the tray menu or enter the hotstring *sfconfig/*. The window creates and changes configuration (.ini) files, so it is not necessary to edit them in a text editor. If there is no .ini file when the application is started, you are asked whether to open this window. If you answer *No*, **ShiftFunctions.exe** unpacks its example .ini files to the folder *configuration* and you can choose one of them. Existing .ini files are never deleted or replaced on start, and examples are not added to them.

![Configuration window](attachments/ConfigurationWindow.png)

The picture shows the content of *Polish.ini*:
1. **Configuration file**: name of the edited file. *Open…* another one or prepare a *New…* one.
2. **Functions enabled at start**: the entire application and each of its three functions.
3. **Cooperation with other scripts**: output and input level, with information whether they are correct.
4. **Diacritics**: list of all letters. The fields below show the selected one: key *a* and *Shift after* it gives *ą*; *Shift before* it gives *A* and then *Shift after* gives *Ą*. The line at the bottom explains what is entered or what is wrong.

Button *…* opens the window with characters, here for the key *a*:

![Window with characters](attachments/ChooseCharacter.png)

Everything can be done with keyboard only or with keyboard and mouse:
- *Tab* and *Alt* + underlined letter: go to a field or press a button; *Esc*: cancel.
- List of letters: arrows = choose, *Enter* = edit, *Insert* = new letter, *Delete* = remove.
- Fields: *Key* and the character entered by *Shift after* it (a, Shift → ą); *Shift before* and its *Shift after* are the same for the capital letter (Shift, a → A, Shift → Ą).
- To add letters one after another: enter key, *Tab*, enter character, *Enter*. The letter is added and the fields are ready for the next one. Capital letters are filled in automatically. Some characters, e.g. ȵ, have no capital letter: leave the field empty or choose another character.
- If the key is already on the list, *Change* replaces its letter after confirmation.
- Button *…* beside each field *Shift after* (or *F4* in this field) shows all Unicode characters based on the key, e.g. 34 characters for *a*, with their names. Choose one with arrows and *Enter* or with double click. To see characters of another letter, e.g. ź for the key *x*, change the letter at the top of this window.
- It is also possible to enter the Unicode code of a character, e.g. *U+0105* for ą.

Nothing is changed until *Save* is pressed. Then the new configuration is used at once. Comments and other parameters stay in the file and its previous version is saved with extension *.bak*. Shift functions are paused when this window is active.

### Excluded programs
Sometimes tapped Shift should do nothing, e.g. in games, where Shift means running. Choose *Excluded programs…* from the tray menu:

![Excluded programs](attachments/ExcludedPrograms.png)

1. *Add…*: choose the program from the list of running ones, or type the name of its file, e.g. *game.exe*. *OK*.
2. *Apply* saves the list and uses it at once. *Close* asks if there are changes which were not applied, *Cancel* closes the window without saving.

- As long as such a program is active, all three Shift functions are paused, and [hotstrings](#hotstrings) of **ShiftFunctions**, e.g. *sfhelp/*, stay on the screen as an ordinary text. Everything works again as soon as you go to another window. Place the mouse pointer over the icon next to the clock to see *paused in …*.
- *Title of the window contains* is optional. Use it for web pages, because all of them belong to the same program: *chrome.exe* and *My Bank*.
- A rule without a tick is kept, but not used. Without any rule nothing is checked.
- The list is saved in the configuration (.ini) file which is in use, section *ExcludedPrograms*. So another .ini file may have another list.
- [Hotstrings](https://github.com/mslonik/Hotstrings) has its own list of excluded programs, with the same window.

### Command line
- -scdisable to disable function **Shift Capital**;
- -sddisable to disable function **Shift Diacritics**;
- -sldisable to disable function **Shift CapsLock**.

Command line switches are more important than settings from the configuration (.ini) file.

For example in order to run **ShiftFunctions.exe** with *-scdisable*:
1. Prepare shortcut (.lnk extension) file. 
2. Enter *Properties* section of that file.
3. Modify *Target* field accordingly:

![](/attachments/Pastedimage20230111232751.png)

Now you can add the shortcut file e.g. to *Startup* folder.

You can also specify configuration file (.ini) as command line parameter, e.g. `ShiftFunctions.ahk Polish.ini`. Then you are not asked about the file at each start. A name without a folder is searched next to the application and in the folder *configuration*.

### Hotstrings
List of available hotstrings (like shortcuts, but without keyboard modifiers) left click on system tray, next right click icon of **ShiftFunctions** and finally left click on *Hotstrings*:

![Hotstrings](attachments/Hotstrings.png)

## Remarks
- To cancel / reset last Shift memory press immediately both Shift keys (Left Shift + Right Shift, \<LS D\> + \<RS D\>, \<LS U\> + \<RS U\>).
* You can also specify configuration file (.ini) as command line parameter.
* It is strongly recommended to run this application on operating system startup.
* For authors of other scripts: if your script replaces the last typed character, tell **ShiftFunctions** what is on the screen now. Then tapped Shift changes the correct letter into a diacritic, e.g. `s` replaced by `S` gives `Ś`. Post the message registered as *ShiftFunctions_LastCharacter* (`RegisterWindowMessage`) to the main window of **ShiftFunctions**: *wParam* = code of the new character, *lParam* = code of the last typed character or 0. [Hotstrings](https://github.com/mslonik/Hotstrings) uses it together with *InputHookManager*.
* The folder *InputHookManager* is a copy of the [repository](https://github.com/mslonik/InputHookManager) with the same name, license MIT. *ConvertToExe.ahk* and *ExcludedPrograms.ahk* are copies from [Hotstrings](https://github.com/mslonik/Hotstrings) (folder *v2\lib*), license MIT.

## Tests
All tests are in the folder *tests*:
- *SH_UnitTests.ahk*: automatic unit tests. Double click it to run all of them; no key is really pressed. They should be run after each change of *ShiftFunctions.ahk*.
- *SH_UnitTests_Gui.ahk*: the same for the configuration window. *SH_UnitTests_Excluded.ahk*: excluded programs and the tray menu. Common part of these files is in *SH_UnitTests_Common.ahk*.
- *TESTS.md*: list of tests to be done manually, with real keyboard.

## Future
- In future the same code could be used to run sticky keys with other modifiers (Alt, Windows, Control).
- Add description of .ini file.

## Change log

| Release |    Date    | Release notes                                               |
|:------- |:----------:|:----------------------------------------------------------- |
| 1.0.0   | 2022-10-31 | The first stable release.                                   |
| 1.0.1   | 2022-11-02 | Concept of few Shift functions combined in one application. |
| 1.1.0   | 2022-11-12 | Stable release, combination of new functions.               |
| 1.3.2   | 2023-01-10 | Stable release, fixed Backspace bug.                        |
| 1.3.3   | 2023-01-11 | Stable release, no known bugs.                              |
| 1.3.19  | 2026-12-26 | The last release for AutoHotkey 1.1. Fixed lost letters when Shift Capital is disabled, `#` `+` `^` `!` `{` `}` entered without Shift, saving and loading of settings, exit hotstrings, closing of messages with Enter. New switch *-sldisable*. Added unit tests. |
| 2.0.0   | 2026-12-26 | The first release for AutoHotkey v2, the same functions as in 1.3.19. |
| 2.0.1   | 2026-12-26 | Simplified code. Fixed size of diacritic letter entered after tapped Shift when CapsLock is on. |
| 2.1.0   | 2026-12-26 | Added configuration window: creating and changing of .ini files. |
| 2.1.1   | 2026-12-29 | Fixed fast typing: Shift tapped before the previous key was released was ignored, e.g. `ś` instead of `Ś` at the beginning of a word. A capital letter sent by another script does not press Shift any more. Other scripts can tell which character is the last one (message *ShiftFunctions_LastCharacter*). |
| 2.2.0   | 2026-12-30 | Tray menu → *Use InputHookManager*: one helper program reads the keyboard for **ShiftFunctions** and **Hotstrings**. Off by default. |
| 2.2.1   | 2026-12-30 | Configuration files moved to the folder *configuration*, tests to the folder *tests*. Files next to the application, and shortcuts with a name like *Polish.ini*, work as before. |
| 2.2.2   | 2027-01-01 | *InputHookManager* 1.2.0: *Tab* and *Enter* wait until **Hotstrings** has checked if they end a triggerstring. Fixed: if Shift was still held after a hotstring, e.g. one which ends with `>`, its last letter became a diacritic. |
| 2.3.0   | 2027-01-01 | Tray menu → *Excluded programs…*: everything is paused in chosen programs. Tray menu → *Convert to executable (.exe)*. *Exit* is the last position of the tray menu. *InputHookManager* 1.3.0: also **KeyboardAndMouseStats** can use it. |

<br /><br />

# Acknowledgements
🙂