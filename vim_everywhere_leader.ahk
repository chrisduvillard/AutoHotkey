#Requires AutoHotkey v2.0
#SingleInstance Force
; Vim/Vimium-style leader: ",," — Windows-wide navigation, launchers & virtual desktops
; Windows 11, Swiss QWERTZ friendly.

; =========================
; Config
; =========================
LEADER_TIMEOUT   := 0.6      ; seconds to press the command key after ",,"
DOUBLE_COMMA_MS  := 300      ; max gap (ms) between two commas to trigger leader
SHOW_HINTS       := true     ; show a tiny tooltip while waiting

; --- App paths (edit if your installs differ) ---
CHROME_EXE        := "C:\Program Files\Google\Chrome\Application\chrome.exe"
CODE_INSIDERS_EXE := "C:\Users\" A_UserName "\AppData\Local\Programs\Microsoft VS Code Insiders\Code - Insiders.exe"

; AHK v2: use EnvGet for LOCALAPPDATA (A_LocalAppData was removed from v2)
LOCALAPPDATA       := EnvGet("LOCALAPPDATA")
DISCORD_UPDATE_EXE := LOCALAPPDATA "\Discord\Update.exe"                  ; Discord bootstrapper
OUTLOOK_CMD        := "outlook.exe"                                       ; Classic Outlook; fallback to "outlook:" URI
TRADINGVIEW_EXE    := LOCALAPPDATA "\Programs\tradingview-desktop\TradingView.exe"

; --- URLs (fallbacks) ---
URL_TRADINGVIEW   := "https://www.tradingview.com/chart/"
URL_PERPLEXITY    := "https://www.perplexity.ai/"

; =========================
; Internal state (for double-comma)
; =========================
global __dc_lastTick := 0

; =========================
; Utilities
; =========================
ExeName(path) {
    SplitPath path, &name
    return name
}

ShowHint(text := "") {
    if !SHOW_HINTS
        return
    if (text = "") {
        ToolTip()
    } else {
        ToolTip text, A_ScreenWidth - 260, A_ScreenHeight - 70
    }
}

LeaderRead(timeout := LEADER_TIMEOUT) {
    ShowHint("leader: waiting…")
    ih := InputHook("L1 T" . timeout)  ; read exactly one key with timeout
    ih.Start()
    ih.Wait()
    ShowHint()
    return ih.Input
}

ActivateOrRun(exeOrPath, procRegex := "") {
    if (procRegex = "") {
        name := ExeName(exeOrPath)
        procRegex := "i)" . RegExReplace(name, "[\.\+\-\^\$\(\)\[\]\{\}\|\\]", "\$0")
    }
    for hwnd in WinGetList() {
        if (WinGetProcessName(hwnd) ~= procRegex) {
            WinActivate hwnd
            return true
        }
    }
    try {
        Run exeOrPath
        return true
    } catch {
        return false
    }
}

OpenChromeUrl(url) {
    global CHROME_EXE
    try {
        Run Format('"{1}" --new-tab "{2}"', CHROME_EXE, url)
    }
    for hwnd in WinGetList() {
        if (WinGetProcessName(hwnd) ~= "i)chrome") {
            WinActivate hwnd
            break
        }
    }
}

OpenOrFocusTradingView() {
    global TRADINGVIEW_EXE, URL_TRADINGVIEW
    if !ActivateOrRun(TRADINGVIEW_EXE, "i)TradingView") {
        OpenChromeUrl(URL_TRADINGVIEW)
    }
}

OpenOrFocusPerplexity() {
    global URL_PERPLEXITY
    OpenChromeUrl(URL_PERPLEXITY)
}

OpenOrFocusDiscord() {
    global DISCORD_UPDATE_EXE
    if !ActivateOrRun("Discord.exe", "i)Discord") {
        try {
            Run Format('"{1}" --processStart Discord.exe', DISCORD_UPDATE_EXE)
        }
    }
}

OpenOrFocusOutlook() {
    if !ActivateOrRun(OUTLOOK_CMD, "i)outlook") {
        try {
            Run "outlook:"  ; New Outlook (Store app) URI
        }
    }
}

ToggleLastApp() {
    Send "{Alt down}{Tab}{Alt up}"
}

CycleApps(direction := 1) {
    if (direction > 0) {
        Send "{Alt down}{Tab}{Alt up}"
    } else {
        Send "{Alt down}{Shift down}{Tab}{Shift up}{Alt up}"
    }
}

SnapLeft() {
    Send "#{Left}"
}

SnapRight() {
    Send "#{Right}"
}

SnapUp() {
    Send "#{Up}"
}

SnapDown() {
    Send "#{Down}"
}

; =========================
; Virtual Desktops (no external deps)
; =========================
VD_Prev() {
    Send "#^{Left}"         ; Win+Ctrl+Left
}

VD_Next() {
    Send "#^{Right}"        ; Win+Ctrl+Right
}

VD_New() {
    Send "#^{d}"            ; Win+Ctrl+D
}

VD_Close() {
    Send "#^{F4}"           ; Win+Ctrl+F4
}

GoToDesktopIndex(idx) {
    if (idx < 1) {
        return
    }
    ; Go far-left safely (extra presses ignored by Windows)
    Loop 20 {
        Send "#^{Left}"
    }
    ; Step right to the target (idx - 1)
    Loop (idx - 1) {
        Send "#^{Right}"
    }
}

; =========================
; Double-comma leader detection
;  ~,  = pass-through comma (typing stays normal)
;  On fast double-press: erase the two commas and enter leader mode
; =========================
~,:: {
    global __dc_lastTick, DOUBLE_COMMA_MS
    now := A_TickCount
    if (now - __dc_lastTick <= DOUBLE_COMMA_MS) {
        __dc_lastTick := 0
        ; Remove the two commas we just typed:
        Send "{BS 2}"
        ; Read the command key:
        key := LeaderRead()
        if (key = "") {
            return
        }

        ; ----- App switching -----
        if (key = "p") {
            ToggleLastApp()                          ; ,,p
        } else if (key = "n") {
            CycleApps(1)                             ; ,,n
        } else if (key = "N") {
            CycleApps(-1)                            ; ,,N

        ; ----- Window management (Vim hjkl) -----
        } else if (key = "h") {
            SnapLeft()                               ; ,,h
        } else if (key = "j") {
            SnapDown()                               ; ,,j
        } else if (key = "k") {
            SnapUp()                                 ; ,,k
        } else if (key = "l") {
            SnapRight()                              ; ,,l
        } else if (key = "w") {
            Send "!{F4}"                             ; ,,w

        ; ----- Clipboard / edit -----
        } else if (key = "y") {
            Send "^c"                                ; ,,y
        } else if (key = "v") {
            Send "^v"                                ; ,,v
        } else if (key = "d") {
            Send "^x"                                ; ,,d
        } else if (key = "u") {
            Send "^z"                                ; ,,u
        } else if (key = "r") {
            Send "^y"                                ; ,,r

        ; ----- Launch / focus -----
        } else if (key = "b") {
            ActivateOrRun(CHROME_EXE, "i)chrome")    ; ,,b  Chrome
        } else if (key = "c") {
            ActivateOrRun(CODE_INSIDERS_EXE, "i)Code - Insiders") ; ,,c VS Code Insiders
        } else if (key = "d") {
            OpenOrFocusDiscord()                     ; ,,d  Discord
        } else if (key = "o") {
            OpenOrFocusOutlook()                     ; ,,o  Outlook
        } else if (key = "v") {
            OpenOrFocusTradingView()                 ; ,,v  TradingView (desktop or web)
        } else if (key = "q") {
            OpenOrFocusPerplexity()                  ; ,,q  Perplexity (web)

        ; ----- Search -----
        } else if (key = "/") {
            Send "#s"                                ; ,,/  Windows Search
        } else if (key = "f") {
            Send "#s"                                ; ,,f  Windows Search (alias)

        ; ----- Virtual desktops -----
        } else if (key = ".") {
            VD_Next()                                ; ,,.  next desktop
        } else if (key = ",") {
            VD_Prev()                                ; ,,,  previous desktop
        } else if (key = "+") {
            VD_New()                                 ; ,,+  new desktop
        } else if (key = "-") {
            VD_Close()                               ; ,,-  close current desktop
        } else if (key = "1") {
            GoToDesktopIndex(1)                      ; ,,1
        } else if (key = "2") {
            GoToDesktopIndex(2)                      ; ,,2
        } else if (key = "3") {
            GoToDesktopIndex(3)                      ; ,,3
        } else if (key = "4") {
            GoToDesktopIndex(4)                      ; ,,4
        } else if (key = "5") {
            GoToDesktopIndex(5)                      ; ,,5
        } else if (key = "6") {
            GoToDesktopIndex(6)                      ; ,,6
        }
    } else {
        ; First comma: record time and let it pass through (typed normally).
        __dc_lastTick := now
        ; Clear the stale timestamp if no second comma arrives soon.
        SetTimer(DoubleCommaClear, -DOUBLE_COMMA_MS)
    }
}

DoubleCommaClear() {
    global __dc_lastTick
    __dc_lastTick := 0
}

; =========================
; Cheat sheet: Win+Ctrl+H
; =========================
#^h:: {
    help := "
( LTrim
Leader: ,,
───────────────────────────
Switching
  ,,p              previous app (Alt-Tab toggle)
  ,,n / ,,N        cycle apps next / prev

Windows
  ,,h / ,,j / ,,k / ,,l   snap left / down / up / right
  ,,w              close window

Clipboard
  ,,y / ,,v / ,,d  copy / paste / cut
  ,,u / ,,r        undo / redo

Launch / Focus
  ,,b              Chrome
  ,,c              VS Code Insiders
  ,,d              Discord
  ,,o              Outlook
  ,,v              TradingView (desktop or web)
  ,,q              Perplexity (web)

Search
  ,,/ or ,,f       Windows Search

Virtual Desktops
  ,,. / ,,,        next / previous desktop
  ,,+ / ,,-        new / close desktop
  ,,1 … ,,6        jump to desktop #1 … #6
)"
    MsgBox help, "Vim Everywhere — Cheat Sheet"
}
