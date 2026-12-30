#Requires AutoHotkey v2.0
#SingleInstance Force

; ============================================================
; Gmail Keyboard Shortcuts for Outlook Classic
; Version: 1.1
; Author: Bin Liu
; License: GPL-3.0
; Created: 2026-12-30
; Compatibility: Microsoft 365 Outlook Classic
;
; Main window:         Main shortcuts + folder navigation
; Reading window:      Message shortcuts + folder navigation
; Composition window:  Ctrl+W = Escape only
;
; Folder navigation:
;   g-i = Inbox
;   g-s = "For Follow Up" in Search Folders
;   g-t = Sent Items
;   g-d = Drafts
;   g-j = Junk Email
;   g-x = Deleted Items
; ============================================================

SendMode "Input"

; ============================================================
; WINDOW STATE
; ============================================================

global ActiveWindowHwnd := 0
global ActiveWindowType := "other"
global FolderJumpActive := false

; ============================================================
; OUTLOOK COM
; ============================================================

GetOutlookApp() {
    try {
        return ComObjActive("Outlook.Application")
    } catch {
        return ""
    }
}

; ============================================================
; CHILD WINDOW ENUMERATION
; ============================================================

GetAllChildWindowClasses(hwnd) {
    classes := []
    callbackFunc := EnumChildWindowProc.Bind(classes)
    callbackPtr := CallbackCreate(callbackFunc, "F", 2)

    try {
        DllCall(
            "user32\EnumChildWindows",
            "Ptr", hwnd,
            "Ptr", callbackPtr,
            "Ptr", 0,
            "Int"
        )
    } finally {
        CallbackFree(callbackPtr)
    }

    return classes
}

EnumChildWindowProc(classes, childHwnd, lParam) {
    classBuf := Buffer(512, 0)
    length := DllCall(
        "user32\GetClassNameW",
        "Ptr", childHwnd,
        "Ptr", classBuf.Ptr,
        "Int", 256,
        "Int"
    )

    if length > 0
        classes.Push(StrGet(classBuf.Ptr, length, "UTF-16"))

    return 1
}

; ============================================================
; WINDOW TYPE DETECTION
;
; Returns: main / read / compose / other
; ============================================================

DetectWindowType(hwnd) {
    ; Main Outlook window
    classes := GetAllChildWindowClasses(hwnd)

    for className in classes {
        if RegExMatch(className, "i)^(SUPERGRID|OutlookGrid)")
            return "main"
    }

    ; Active window title
    try {
        activeTitle := WinGetTitle("ahk_id " hwnd)
    } catch {
        return "other"
    }

    if activeTitle = ""
        return "other"

    ; Outlook COM
    outlook := GetOutlookApp()

    if !IsObject(outlook)
        return "other"

    ; Match active window with an open Inspector
    try {
        inspectors := outlook.Inspectors

        Loop inspectors.Count {
            try {
                inspector := inspectors.Item(A_Index)

                if inspector.Caption != activeTitle
                    continue

                item := inspector.CurrentItem

                if !IsObject(item) || item.Class != 43
                    return "other"

                return item.Sent ? "read" : "compose"
            } catch {
                continue
            }
        }
    } catch {
        return "other"
    }

    return "other"
}

; ============================================================
; ACTIVE WINDOW CLASSIFICATION
; ============================================================

UpdateActiveWindow() {
    global ActiveWindowHwnd
    global ActiveWindowType

    ; Get active window
    try {
        hwnd := WinGetID("A")
    } catch {
        ActiveWindowHwnd := 0
        ActiveWindowType := "other"
        return
    }

    if !hwnd {
        ActiveWindowHwnd := 0
        ActiveWindowType := "other"
        return
    }

    ; Only Outlook windows
    try {
        process := WinGetProcessName("ahk_id " hwnd)
    } catch {
        ActiveWindowHwnd := hwnd
        ActiveWindowType := "other"
        return
    }

    if StrLower(process) != "outlook.exe" {
        ActiveWindowHwnd := hwnd
        ActiveWindowType := "other"
        return
    }

    ActiveWindowHwnd := hwnd

    try {
        ActiveWindowType := DetectWindowType(hwnd)
    } catch {
        ActiveWindowType := "other"
    }
}

; ============================================================
; CLASSIFICATION TIMER
; ============================================================

UpdateActiveWindow()
SetTimer(UpdateActiveWindow, 300)

; ============================================================
; CURRENT WINDOW TYPE
; ============================================================

GetOutlookWindowType() {
    global ActiveWindowHwnd
    global ActiveWindowType

    try {
        hwnd := WinGetID("A")
    } catch {
        return "other"
    }

    if !hwnd || hwnd != ActiveWindowHwnd
        return "other"

    try {
        process := WinGetProcessName("ahk_id " hwnd)
    } catch {
        return "other"
    }

    if StrLower(process) != "outlook.exe"
        return "other"

    return ActiveWindowType
}

; ============================================================
; FOCUSED CONTROL
; ============================================================

GetFocusedControl() {
    try {
        hwnd := ControlGetFocus("A")

        if !hwnd
            return ""

        return ControlGetClassNN(hwnd)
    } catch {
        return ""
    }
}

IsEditingControl() {
    ctrl := GetFocusedControl()

    return !!RegExMatch(
        ctrl,
        "i)^(Edit|RichEdit|ThunderRT6TextBox)"
    )
}

; ============================================================
; HOTKEY CONTEXTS
; ============================================================

; Common context: Outlook main or reading window
IsOutlookMailWindow() {
    type := GetOutlookWindowType()

    return (type = "main" || type = "read")
        && !IsEditingControl()
}

; Main window only
IsMainMailFocus() {
    global FolderJumpActive

    return !FolderJumpActive
        && GetOutlookWindowType() = "main"
        && !IsEditingControl()
}

; Main window + reading window
; Disabled while waiting for the second folder-jump key.
IsReadingContext() {
    global FolderJumpActive

    return !FolderJumpActive
        && IsOutlookMailWindow()
}

; Reading window only
IsReadInspector() {
    global FolderJumpActive

    return !FolderJumpActive
        && GetOutlookWindowType() = "read"
        && !IsEditingControl()
}

; Reading + composition windows
IsInspectorWindow() {
    global FolderJumpActive
    type := GetOutlookWindowType()

    return !FolderJumpActive
        && (type = "read" || type = "compose")
}

; Folder navigation context
; Remains active while waiting for the second key.
IsOutlookFolderContext() {
    return IsOutlookMailWindow()
}

; ============================================================
; FOLDER NAVIGATION — DIRECT OUTLOOK COM
; ============================================================

GoToOutlookFolder(folderType) {
    outlook := GetOutlookApp()

    if !IsObject(outlook)
        return

    try {
        explorer := outlook.ActiveExplorer()

        if !IsObject(explorer)
            return

        folder := outlook.Session.GetDefaultFolder(folderType)

        if !IsObject(folder)
            return

        explorer.CurrentFolder := folder
        explorer.Activate()
    } catch {
        ; Silently ignore navigation errors
    }
}

; ============================================================
; FLAGGED SEARCH FOLDER
; ============================================================

GoToFlaggedFolder() {
    outlook := GetOutlookApp()

    if !IsObject(outlook)
        return

    foundFolder := ""
    availableFolders := ""

    try {
        stores := outlook.Session.Stores

        ; Search all Outlook stores
        Loop stores.Count {
            store := stores.Item(A_Index)

            try {
                searchFolders := store.GetSearchFolders()

                Loop searchFolders.Count {
                    folder := searchFolders.Item(A_Index)
                    folderName := folder.Name

                    availableFolders .= (
                        store.DisplayName ": "
                        folderName "`n"
                    )

                    ; Find For Follow Up
                    if InStr(
                        StrLower(folderName),
                        "for follow up"
                    ) {
                        foundFolder := folder
                        break
                    }
                }
            } catch {
                continue
            }

            if IsObject(foundFolder)
                break
        }

        if !IsObject(foundFolder) {
            MsgBox(
                "Could not find the For Follow Up search folder."
                "`n`nAvailable search folders:`n"
                availableFolders,
                "Folder Navigation"
            )
            return
        }

        explorer := outlook.ActiveExplorer()
        explorer.CurrentFolder := foundFolder
        explorer.Activate()
    } catch as err {
        MsgBox(
            "Could not open the flagged folder:`n"
            err.Message,
            "Folder Navigation"
        )
    }
}

; ============================================================
; G + SECOND KEY FOLDER NAVIGATION
; Outlook main + reading windows only
; ============================================================

#HotIf IsOutlookFolderContext()

g::
{
    global FolderJumpActive

    FolderJumpActive := true
    SetTimer(ResetFolderJump, -1200)
}

; Second key: temporarily takes priority over normal shortcuts
#HotIf FolderJumpActive && IsOutlookFolderContext()

i::
{
    GoToOutlookFolder(6)       ; Inbox
    ResetFolderJump()
}

s::
{
    GoToFlaggedFolder()        ; "For Follow Up" in Search Folders
    ResetFolderJump()
}

t::
{
    GoToOutlookFolder(5)       ; Sent Items
    ResetFolderJump()
}

d::
{
    GoToOutlookFolder(16)      ; Drafts
    ResetFolderJump()
}

j::
{
    GoToOutlookFolder(23)      ; Junk Email
    ResetFolderJump()
}

x::
{
    GoToOutlookFolder(3)       ; Deleted Items
    ResetFolderJump()
}

#HotIf

ResetFolderJump() {
    global FolderJumpActive
    FolderJumpActive := false
}

; ============================================================
; NAVIGATION HELPER
; ============================================================

MoveSelection(direction, extend := false) {
    if direction = "down"
        Send extend ? "+{Down}" : "{Down}"
    else
        Send extend ? "+{Up}" : "{Up}"
}

; ============================================================
; MAIN + READING WINDOW SHORTCUTS
; ============================================================

#HotIf IsReadingContext()

; ARCHIVE
e::Send "{Backspace}"

; REPLY / FORWARD
r::Send "^r"
a::Send "^+r"
f::Send "^f"

; MESSAGE MANAGEMENT
+3::Send "^d"                  ; Delete
+i::Send "^q"                  ; Mark read
+u::Send "^u"                  ; Mark unread
v::Send "^+v"                  ; Move message
z::Send "^z"                   ; Undo

; CATEGORIZE
l::
{
    Send "{Alt down}h{Alt up}"
    Sleep 150
    Send "g"
}

; REPORT MENU
+1::
{
    Send "{Alt down}h{Alt up}"
    Sleep 150
    Send "r1"
}

; ============================================================
; MAIN WINDOW SHORTCUTS
; ============================================================

#HotIf IsMainMailFocus()

; COMPOSE
c::Send "^n"

; NAVIGATION
j::MoveSelection("down")
k::MoveSelection("up")
+j::MoveSelection("down", true)
+k::MoveSelection("up", true)
o::Send "^o"

; MESSSAGE OPERATION
s::Send "{Insert}"             ; Star / flag
x::Send "^{Space}"             ; Selection

; SEARCH / MENUS
/::Send "^e"
.::Send "+{F10}"

; EXPAND / COLLAPSE
`;::Send "{Right}"
+`;::Send "{Left}"

; ============================================================
; READING WINDOW SHORTCUTS
; ============================================================

#HotIf IsReadInspector()

u::Send "{Esc}"                ; Close current window
s::Send "^+g"                  ; Custom flag


; ============================================================
; READING + COMPOSITION WINDOWS
; ============================================================

#HotIf IsInspectorWindow()

^f::Send "{F4}"                ; Find and replace
^w::Send "{Esc}"               ; Close current window

; ============================================================
; END
; ============================================================

#HotIf
