# AutoHotkey JSON Hotkey Listener

A lightweight **AutoHotkey v2** script that registers global hotkeys from a **JSON configuration file**. Add, remove, or edit shortcuts without touching the script itself.

---

## Features

* Load application hotkeys from `config.json`
* Launch `.exe` files and `.lnk` shortcuts
* Reload script & config via hotkey
* Open script or JSON in your editor
* Show a list of registered shortcuts
* Media keys support (play/pause, next, previous)

---

## Requirements

* Windows
* **AutoHotkey v2**

* AutoHotkey (v2): https://www.autohotkey.com/

---

## Installation

1. Clone or download the repository
2. Edit `config.json`
3. Run `hotkeys_v2.ahk`

(Optional: add the script to Windows autostart)

---

## config.json – Example

```json
{
  "hotkey": "^!n",
  "path": "C:\\Program Files\\Notepad++\\notepad++.exe",
  "name": "Open Notepad++"
}
```

All application shortcuts are stored inside:

```json
"shortcuts": [ { ... }, { ... } ]
```

---

## Script Control Hotkeys

```json
"hotkey_showList": "^!l",
"hotkey_reload": "^!r",
"hotkey_editScript": "^!e",
"hotkey_editJson": "^!j",
"hotkey_exit": "^!x"
```

---

## Media Hotkeys

```json
"media_play_pause": "^!DOWN",
"media_next": "^!RIGHT",
"media_prev": "^!LEFT"
```

---

## Editor Configuration

```json
"editor_path": "C:\\Path\\To\\Your\\Editor.exe"
```

Used for opening the script and the JSON config via hotkey.

---

## AutoHotkey Hotkey Syntax

| Symbol | Key   |
| ------ | ----- |
| `^`    | Ctrl  |
| `!`    | Alt   |
| `+`    | Shift |
| `#`    | Win   |

Example: `^!n` → Ctrl + Alt + N

---

## License

MIT (see LICENSE file)
