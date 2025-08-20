#Requires AutoHotkey v2.0
#SingleInstance Force
; Vim/Vimium-style leader: ",," — Windows-wide navigation, launchers & virtual desktops
; Works great on Windows 11 (Swiss QWERTZ friendly).

; =========================
; Config
; =========================
LEADER_TIMEOUT   := 0.6      ; seconds to press the command key after ",,"
DOUBLE_COMMA_MS  := 300      ; max gap (ms) between two commas to trigger leader
SHOW_HINTS       := true     ; show a tiny tooltip while waiting

; --- App paths (edit if your installs differ) ---
CHROME_EXE        := "C:\Program Files\Google\Chrome\Application\chrome.exe"
CODE_INSIDERS_EXE := "C:\Users\" A_UserName "\AppData\Local\Programs\Microsoft VS Code Insiders\Code - Insiders.exe"

; AHK v2: use EnvGet for LOCALAPPDATA
LOCALAPPDATA       := EnvGet("LOCALAPPDATA")
DISCORD_UPDATE_EXE := LOCALAPPDATA "\Discord\Update.exe"
OUTLOOK_CMD        := "outlook.exe"
TRADINGVIEW_EXE    := LOCALAPPDATA "\Programs\tradingview-desktop\TradingView.exe"

; --- URLs (fallbacks) ---
URL_TRADINGVIEW   := "https://www.tradingview.com/chart/"
URL_PERPLEXITY    := "https://www.perplexity.ai/"

; =========================
; Internal state (double-comma)
; =========================
global __dc_lastTick := 0
global __dc_pending  := false  ; true after first comma until timeout or second comma arrives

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

MaximizeWindow() {
    WinMaximize "A"   ; maximize active window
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
; Mouse-less power features
; =========================

; ------- Home-row Mouse Mode -------
global __mouse_mode := false

StartMouseMode() {
    global __mouse_mode := true
    ToolTip "Mouse mode: h/j/k/l move · u=Left · o=Right · i=Middle · =/- wheel · Esc to exit", A_ScreenWidth-520, A_ScreenHeight-70
}
EndMouseMode() {
    global __mouse_mode := false
    ToolTip()
}
; v2-correct: absolute move (no 4th param). Reads current cursor & offsets.
MouseStep(dx, dy) {
    step := 12
    if GetKeyState("Shift","P")
        step *= 3
    MouseGetPos &mx, &my
    MouseMove mx + dx*step, my + dy*step, 0
}

#HotIf __mouse_mode
h:: MouseStep(-1, 0)
j:: MouseStep( 0, 1)
k:: MouseStep( 0,-1)
l:: MouseStep( 1, 0)
u:: Click "Left"
o:: Click "Right"
i:: Click "Middle"
=:: Send "{WheelUp 3}"
-:: Send "{WheelDown 3}"
Esc:: EndMouseMode()
Enter:: EndMouseMode()
#HotIf

; ------- Scroll Mode -------
global __scroll_mode := false

StartScrollMode() {
    global __scroll_mode := true
    ToolTip "Scroll mode: j/k vertical · h/l horizontal · Shift=fast · Esc to exit", A_ScreenWidth-480, A_ScreenHeight-70
}
EndScrollMode() {
    global __scroll_mode := false
    ToolTip()
}
SendScroll(axis, amount) {
    speed := GetKeyState("Shift","P") ? 9 : 3
    if (axis = "v" && amount > 0) {
        Send "{WheelDown " speed "}"
    } else if (axis = "v") {
        Send "{WheelUp " speed "}"
    } else if (axis = "h" && amount > 0) {
        Send "{WheelRight " speed "}"
    } else {
        Send "{WheelLeft " speed "}"
    }
}
#HotIf __scroll_mode
j:: SendScroll("v", +1)
k:: SendScroll("v", -1)
h:: SendScroll("h", -1)
l:: SendScroll("h", +1)
Esc:: EndScrollMode()
Enter:: EndScrollMode()
#HotIf

; ------- Plain-text paste -------
PastePlain() {
    clipSaved := ClipboardAll()
    text := Clipboard  ; current text only
    Clipboard := text
    Send "^v"
    Sleep 30
    Clipboard := clipSaved
}

; ------- Pointer centering -------
CenterMouseOnActive(highlight := false) {
    WinGetPos &x, &y, &w, &h, "A"
    MouseMove x + w//2, y + h//2, 0
    if highlight {
        ToolTip "◉", x + w//2, y + h//2
        SetTimer ClearToolTip, -300
    }
}
ClearToolTip() {
    ToolTip()
}

; ------- Focus next/prev control -------
FocusNext() {
    Send "{Tab}"
}
FocusPrev() {
    Send "+{Tab}"
}

; ------- Move window to another monitor -------
MoveWindowToMonitor(dir := "left") {
    if (dir = "left") {
        Send "#+{Left}"   ; Win+Shift+Left
    } else {
        Send "#+{Right}"  ; Win+Shift+Right
    }
}

; =========================
; Double-comma leader detection (safe: Outlook won't archive)
;   First comma -> start timer; if no second comma, send a literal comma.
;   Second comma within window -> eat both & enter leader mode.
; =========================
,:: {
    global __dc_lastTick, __dc_pending, DOUBLE_COMMA_MS
    now := A_TickCount

    if (__dc_pending && (now - __dc_lastTick <= DOUBLE_COMMA_MS)) {
        ; second comma: consume + leader mode
        __dc_pending := false
        __dc_lastTick := 0

        key := LeaderRead()
        if (key = "") {
            return
        }

        ; ----- App switching -----
        if (key = "p") {
            ToggleLastApp()
        } else if (key = "n") {
            CycleApps(1)
        } else if (key = "N") {
            CycleApps(-1)

        ; ----- Window management -----
        } else if (key = "h") {
            SnapLeft()
        } else if (key = "j") {
            SnapDown()
        } else if (key = "k") {
            SnapUp()
        } else if (key = "l") {
            SnapRight()
        } else if (key = "m") {
            MaximizeWindow()
        } else if (key = "w") {
            Send "!{F4}"

        ; ----- Clipboard / edit -----
        } else if (key = "y") {
            Send "^c"
        } else if (key = "v") {
            Send "^v"
        } else if (key = "d") {
            Send "^x"
        } else if (key = "u") {
            Send "^z"
        } else if (key = "r") {
            Send "^y"

        ; ----- Launch / focus -----
        } else if (key = "b") {
            ActivateOrRun(CHROME_EXE, "i)chrome")
        } else if (key = "c") {
            ActivateOrRun(CODE_INSIDERS_EXE, "i)Code - Insiders")
        } else if (key = "d") {
            OpenOrFocusDiscord()
        } else if (key = "o") {
            OpenOrFocusOutlook()
        } else if (key = "v") {
            OpenOrFocusTradingView()
        } else if (key = "q") {
            OpenOrFocusPerplexity()

        ; ----- Search -----
        } else if (key = "/") {
            Send "#s"
        } else if (key = "f") {
            Send "#s"

        ; ----- Virtual desktops -----
        } else if (key = ".") {
            VD_Next()
        } else if (key = ",") {
            VD_Prev()
        } else if (key = "+") {
            VD_New()
        } else if (key = "-") {
            VD_Close()
        } else if (key = "1") {
            GoToDesktopIndex(1)
        } else if (key = "2") {
            GoToDesktopIndex(2)
        } else if (key = "3") {
            GoToDesktopIndex(3)
        } else if (key = "4") {
            GoToDesktopIndex(4)
        } else if (key = "5") {
            GoToDesktopIndex(5)
        } else if (key = "6") {
            GoToDesktopIndex(6)

        ; ----- Mouse / scroll modes -----
        } else if (key = ";") {
            StartMouseMode()                 ; ,,; mouse mode (Esc to exit)
        } else if (key = "s") {
            StartScrollMode()                ; ,,s scroll mode (Esc to exit)

        ; ----- Plain paste -----
        } else if (key = "P") {
            PastePlain()                     ; ,,P paste as plain text

        ; ----- Pointer jump / focus nav / monitor moves -----
        } else if (key = "g") {
            CenterMouseOnActive(false)       ; ,,g center pointer
        } else if (key = "G") {
            CenterMouseOnActive(true)        ; ,,G center + highlight
        } else if (key = "]") {
            FocusNext()                      ; ,,] next focusable control
        } else if (key = "[") {
            FocusPrev()                      ; ,,[ previous focusable control
        } else if (key = "H") {
            MoveWindowToMonitor("left")      ; ,,H move window to left monitor
        } else if (key = "L") {
            MoveWindowToMonitor("right")     ; ,,L move window to right monitor
        }
    } else {
        ; first comma
        __dc_pending := true
        __dc_lastTick := now
        SetTimer SendPendingComma, -DOUBLE_COMMA_MS
    }
}

SendPendingComma() {
    global __dc_pending
    if (__dc_pending) {
        __dc_pending := false
        ; No second comma arrived -> type a literal comma
        Send ","
    }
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
  ,,m              maximize / full window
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

Mouse & Scroll
  ,,;              Mouse mode (Esc to exit)
  ,,s              Scroll mode (Esc to exit)
  ,,P              Paste as plain text
  ,,g / ,,G        Center pointer / +highlight
  ,,] / ,,[        Next / previous focusable control
  ,,H / ,,L        Move window to left/right monitor
)"
    MsgBox help, "Vim Everywhere — Cheat Sheet"
}
