; -------- JSON LIBRARY FOR AHK v2 --------
; Source: https://www.autohotkey.com/boards/viewtopic.php?t=91412

class JSON
{
    static Load(&text, args*) => JSON.Parse(text, args*)
    static Parse(text, args*)
    {
        try value := JSON._parse_value(&text := Trim(text, "`t `n `r"))
        catch as err {
            throw Error("JSON parse error: " err.Message)
        }
        return value
    }

    static _parse_value(&text)
    {
        c := SubStr(text, 1, 1)
        if (c = "{")
            return JSON._parse_object(&text)
        if (c = "[")
            return JSON._parse_array(&text)
        if (c = "`"")
            return JSON._parse_string(&text)
        return JSON._parse_primitive(&text)
    }

    static _parse_object(&text)
    {
        obj := Map()
        text := SubStr(text, 2)
        JSON._trim(&text)

        if (SubStr(text, 1, 1) = "}") {
            text := SubStr(text, 2)
            return obj
        }

        loop {
            key := JSON._parse_string(&text)
            JSON._trim(&text)
            if (SubStr(text, 1, 1) != ":")
                throw Error("Expected ':' in object")
            text := SubStr(text, 2)
            JSON._trim(&text)

            value := JSON._parse_value(&text)
            obj[key] := value
            JSON._trim(&text)

            c := SubStr(text, 1, 1)
            if (c = "}")
                break
            if (c != ",")
                throw Error("Expected ',' in object")
            text := SubStr(text, 2)
            JSON._trim(&text)
        }

        text := SubStr(text, 2)
        return obj
    }

    static _parse_array(&text)
    {
        arr := []
        text := SubStr(text, 2)
        JSON._trim(&text)

        if (SubStr(text, 1, 1) = "]") {
            text := SubStr(text, 2)
            return arr
        }

        loop {
            arr.Push(JSON._parse_value(&text))
            JSON._trim(&text)
            c := SubStr(text, 1, 1)
            if (c = "]")
                break
            if (c != ",")
                throw Error("Expected ',' in array")
            text := SubStr(text, 2)
            JSON._trim(&text)
        }

        text := SubStr(text, 2)
        return arr
    }

    static _parse_string(&text)
    {
        text := SubStr(text, 2)
        out := ""
        loop {
            c := SubStr(text, 1, 1)
            if (c = "")
                throw Error("Unterminated string")
            if (c = "`"") {
                text := SubStr(text, 2)
                return out
            }
            if (c = "\") {
                text := SubStr(text, 2)
                c := SubStr(text, 1, 1)
            }
            out .= c
            text := SubStr(text, 2)
        }
    }

    static _parse_primitive(&text)
    {
        if RegExMatch(text, "^-?\d+(\.\d+)?", &m) {
            text := SubStr(text, m.Len + 1)
            return m[0]
        }
        if (SubStr(text, 1, 4) = "true") {
            text := SubStr(text, 5)
            return true
        }
        if (SubStr(text, 1, 5) = "false") {
            text := SubStr(text, 6)
            return false
        }
        if (SubStr(text, 1, 4) = "null") {
            text := SubStr(text, 5)
            return ""
        }
        throw Error("Invalid JSON primitive")
    }

    static _trim(&text)
    {
        text := Trim(text, "`t `n `r")
    }
}

; --------------------------------------

#Requires AutoHotkey v2.0
#SingleInstance Force

global configPath := A_ScriptDir "\config.json"
global config := Map()
global hotkeylist := "Available shortcuts:`n`n"

LoadConfig()
RegisterHotkeys()


; --------------------------
; FUNCTIONS
; --------------------------

LoadConfig() {
    global config, configPath

    if !FileExist(configPath) {
        MsgBox "config.json not found:`n" configPath
        ExitApp
    }

    try {
        raw := FileRead(configPath, "UTF-8")
        config := JSON.Parse(raw)
    }
    catch as err {
        MsgBox "JSON ERROR:`n" err.Message
        ExitApp
    }
}

RunProgram(path, *) {
    Run path
}

RegisterHotkeys() {
    global config, hotkeylist

    CreateDynamicHotkeys()

    ; --- user-defined shortcuts ---
    hotkeylist .= "`nUser-defined Shortcuts:`n"

    for item in config["shortcuts"] {
        display := FormatHk(item["hotkey"])
        hotkeylist .= display " → " item["name"] "`n"
    }

    ; --- internal shortcuts ---
    hotkeylist .= "`nInternal Shortcuts:`n"

    RegisterInternalHotkeys()


    ShowStartupTrayTip()
}

CreateDynamicHotkeys() {
    global config

    for item in config["shortcuts"] {
        hk := item["hotkey"]
        path := item["path"]

        try {
            Hotkey(hk, RunProgram.Bind(path))
        }
        catch as err {
            MsgBox "Failed hotkey " hk ":`n" err.Message
        }
    }
}

RegisterInternalHotkeys() {
    global config, hotkeylist

    Hotkey config["hotkey_reload"], (*) => ReloadScript()
    hotkeylist .= FormatHk(config["hotkey_reload"]) " → Reload Script`n"
    Hotkey config["hotkey_editScript"], (*) => EditScript()
    hotkeylist .= FormatHk(config["hotkey_editScript"]) " → Edit Script`n"
    Hotkey config["hotkey_editJson"], (*) => EditJson()
    hotkeylist .= FormatHk(config["hotkey_editJson"]) " → Edit JSON`n"
    Hotkey config["hotkey_exit"], (*) => ExitScript()
    hotkeylist .= FormatHk(config["hotkey_exit"]) " → Exits the Script`n"
    Hotkey config["media_play_pause"], (*) => PlayPauseMedia()
    hotkeylist .= FormatHk(config["media_play_pause"]) " → Play or Pause Media`n"
    Hotkey config["media_next"], (*) => SkipMedia()
    hotkeylist .= FormatHk(config["media_next"]) " → Skip to next Media`n"
    Hotkey config["media_prev"], (*) => PreviousMedia()
    hotkeylist .= FormatHk(config["media_prev"]) " → Go to previous Media`n"
    Hotkey config["hotkey_showList"], (*) => ShowShortcutList()
    hotkeylist .= FormatHk(config["hotkey_showList"]) " → Show Shortcut List`n"
}

ReloadScript() {
    Reload()
}

PlayPauseMedia() {
    Send "{Media_Play_Pause}"
}

SkipMedia() {
    Send "{Media_Next}"
}

PreviousMedia() {
    Send "{Media_Prev}"
}


ShowShortcutList() {
    MsgBox hotkeylist
}


FormatHk(hk) {
    ; Replace AHK symbols with readable names
    hk := StrReplace(hk, "+", "Shift+")
    hk := StrReplace(hk, "^", "Ctrl+")
    hk := StrReplace(hk, "!", "Alt+")
    hk := StrReplace(hk, "#", "Win+")
    hk := StrReplace(hk, ">!", "Right Alt+")
    hk := StrReplace(hk, "<!", "Left Alt+")
    hk := StrReplace(hk, ">^", "Right Ctrl+")
    hk := StrReplace(hk, "<^", "Left Ctrl+")

    ; Remove trailing " + " if it exists
    if (SubStr(hk, -2) = " + ")
        hk := SubStr(hk, 1, StrLen(hk) - 3)

    return hk
}


EditScript() {
    global config
    Run(config["editor_path"] " `"" A_ScriptFullPath "`"")
}

EditJson() {
    global config
    global configPath
    Run(config["editor_path"] " `"" configPath "`"")
}

ExitScript() {
    ExitApp()
}

ShowStartupTrayTip() {
    global config
    TrayTip "Shortcuts loaded",
        "Press " FormatHk(config["hotkey_showList"]) " to view shortcuts."
}