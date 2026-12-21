#Requires AutoHotkey v2.0
#SingleInstance Force
CoordMode("Pixel", "Screen")
CoordMode("Mouse", "Screen")
SendMode("Input")

; ==============================================================================
;  AFK MACRO BETA - Snipe for Animals (Roblox)
;  Created by mysoul
;
;  Hotkeys:
;    F1 / F3 = Start / Stop
;    F2 / F4 = Quit
;    F6      = Record / Save Sell Path
;    F7      = Record / Save Training Dummy Path
;    F8      = Sample Target Color Under Cursor
;    F9      = Toggle Range Training
; ==============================================================================

global ConfigFile := A_ScriptDir "\mysoul_sfa_config.ini"
global TargetWindow := "ahk_exe RobloxPlayerBeta.exe"

; Runtime States
global IsRunning := false
global CurrentState := "IDLE"
global StateTimer := 0
global RunStartTime := 0
global WalkStartTime := 0
global ResetAttempts := 0
global ScopeStuckStart := 0
global MovementWatchStart := 0
global InScopeView := false
global ShotFired := false
global TrackingTarget := false
global PostHuntClicked := false
global ContinueAfterHunt := false
global RangeReady := false
global AimLeveled := false
global SweepOffset := 0
global SweepDirection := 1
global HuntsCompleted := 0
global SellQueued := false
global EquipQueued := false
global TrainingActive := false
global TrainPhase := ""
global TrainEndTime := 0
global NextTrainTime := 0
global LastTrainFire := 0
global LastX2Check := 0
global LastX2Click := 0
global OCRProcessId := DllCall("GetCurrentProcessId", "UInt")
global OCRBasePath := A_Temp "\AFK_RarityOCR_" OCRProcessId
global OCRRegionPath := OCRBasePath "\region.txt"
global OCRWorkerScriptPath := OCRBasePath "\AFK_Macro_RarityOCR.ps1"
global OCRCapturePath := OCRBasePath "\capture.png"
global OCRResultPath := OCRBasePath "\result.txt"
global OCRErrorPath := OCRBasePath "\error.txt"
global OCRStopPath := OCRBasePath "\stop.txt"
global OCRWorkerPid := 0
global OCRRegionSpec := ""
global OCRLastSequence := 0
global OCRResultX := 0
global OCRResultY := 0
global OCRWords := []
global OCRResultFresh := false
global OCRCandidateSequence := 0
global OCRCandidateName := ""
global OCRCandidateX := 0
global OCRCandidateY := 0
global OCRCandidateCount := 0

; Stats
global StatShots := 0
global StatX2 := 0
global StatEquips := 0
global StatSells := 0
global SettingsScrollPos := 0
global SettingsScrollMax := 0
global SettingsScrollPage := 0
global SettingsScrollTop := 66
global SettingsScrollBottom := 326
global SettingsScrollSourceTop := 66
global SettingsScrollContentBottom := 326
global SettingsControlOrigins := Map()
global SettingsWheelPos := 0
global SettingsWheelMax := 0
global SettingsWheelBases := Map()
global HeldMoveKeys := Map("w", false, "a", false, "s", false, "d", false,
    "Up", false, "Down", false, "Left", false, "Right", false)

; Rarity Definitions
global Rarities := [
    {Name: "COMMON",    Hex: "A7A7A7", Enabled: false, Prio: 9},
    {Name: "UNCOMMON",  Hex: "58C95C", Enabled: false, Prio: 8},
    {Name: "RARE",      Hex: "58A6FF", Enabled: false, Prio: 7},
    {Name: "EPIC",      Hex: "C878FF", Enabled: false, Prio: 6},
    {Name: "LEGENDARY", Hex: "FFC857", Enabled: false, Prio: 5},
    {Name: "SECRET",   Hex: "9A9BA8", Enabled: true,  Prio: 4},
    {Name: "ANCIENT",  Hex: "D2A862", Enabled: true,  Prio: 2},
    {Name: "MYTHIC",   Hex: "E8673C", Enabled: false, Prio: 5},
    {Name: "DIVINE",   Hex: "FFD6EC", Enabled: false, Prio: 3},
    {Name: "ETHEREAL", Hex: "EAE0FF", Enabled: true,  Prio: 1},
    {Name: "COSMIC",   Hex: "FF57FF", Enabled: true,  Prio: 1},
    {Name: "ETERNAL",  Hex: "0EB4F8", Enabled: true,  Prio: 1}
]

; Area Floor Colors
global BiomeFloors := Map(
    "Auto",         [],
    "Farm",         [0x36CD0F, 0x4CE713],
    "Forest",       [0x72CE04, 0x94E805],
    "Savanna",      [0xCFD302, 0xE5E903],
    "Jungle",       [0x04D48A, 0x0DEDAB],
    "Desert",       [0xE1E16B, 0xF5F598],
    "Snow",         [0x9DE8FC, 0x4FAFE3],
    "Swamp",        [0x81C806, 0x50B009],
    "Ocean",        [0x00E0E6, 0x02C7DB],
    "Deep Sea",     [0x0611F7, 0x0C1BFC],
    "Dino",         [0x5AD204, 0x80D310],
    "Circus",       [0xE2D402, 0xF8F106],
    "Spooky",       [0x860FF3, 0x9A27FD],
    "Volcano",      [0xB34132, 0x9D351D],
    "Sakura",       [0x55C720, 0x71E12A],
    "Robot City",   [0x037CCD, 0x09AFE4],
    "Kingdom",      [0x14CCCC, 0x34E3DD],
    "Myth",         [0x64D4D0, 0x84ECE8],
    "Alien Planet", [0xFE21FF, 0xFF10FF]
)
global ActiveFloorColors := []

; Configurable Settings
global Opt := Map(
    "HuntEnabled",   true,
    "X2Enabled",     true,
    "AutoWalk",      true,
    "AutoEquip",     true,
    "AutoSell",      false,
    "SellEvery",     1,
    "InstantShot",   true,
    "FloorLock",     false,
    "SelectedBiome", "Auto",
    "HoldOutSec",    0,
    "AimGain",       30,
    "LabelOffsetY",  40,
    "AimHeightPx",   60,
    "HoldWMs",       10000,
    "SweepSpeed",    10,
    "SweepWidth",    400,
    "RespawnMs",     7000,
    "WalkZoom",      8,
    "WalkTilt",      0,
    "TrainMinutes",  10,
    "TrainInterval", 25,
    "AutoBlizzard",  true,
    "X2Color",       "FFF80C",
    "X2Tol",         35,
    "Opacity",       230,
    "Sounds",        true,
    "UpdateUrl",     "https://raw.githubusercontent.com/tobiev34/afk-macro-updates/master/AFK_Macro_V2_mysoul.ahk",
    "SellPath",      "0:d:1|2500:d:0|4969:s:1|5172:s:0|5700:end:0",
    "TrainPath",     ""
)

; Path Recording State
global IsRecording := false
global RecType := ""
global RecBuffer := ""
global RecStart := 0
global RecKeyMap := Map()

LoadConfig()
Opt["InstantShot"] := true
CheckForScriptUpdate(false)

; ==============================================================================
;  MAIN GUI
; ==============================================================================
C_BG := "0E0E14", C_PANEL := "171722", C_FIELD := "222230", C_ACCENT := "7C4DFF"
C_GREEN := "1E9E5A", C_RED := "B3263A", C_TXT := "F4F4F8", C_SUB := "8A8A9C", C_DIM := "58586E"

MainGui := Gui("+AlwaysOnTop -Caption +ToolWindow", "AFK Macro Beta - mysoul,pigeon")
MainGui.BackColor := C_BG
MainGui.MarginX := 14, MainGui.MarginY := 0

MainGui.AddText("x0 y0 w244 h3 Background" C_ACCENT)
MainGui.SetFont("s12 bold c" C_TXT, "Segoe UI")
lblTitle := MainGui.AddText("x12 y10 w118 h22 0x200", "AFK MACRO")
lblTitle.OnEvent("Click", (*) => PostMessage(0xA1, 2, , , "ahk_id " MainGui.Hwnd))

MainGui.SetFont("s7 bold cFFFFFF", "Segoe UI")
MainGui.AddText("x+2 yp+5 w24 h15 Center 0x200 Background" C_ACCENT, "BETA")

MainGui.SetFont("s10 c" C_SUB, "Segoe UI")
btnQuit := MainGui.AddText("x198 y8 w34 h24 Center 0x200", "✕")
btnQuit.OnEvent("Click", (*) => ExitMacro())

MainGui.SetFont("s7 c" C_DIM, "Segoe UI")
lblCredit := MainGui.AddText("x12 y34 w218 h12", "Created by mysoul")
lblCredit.OnEvent("Click", (*) => PostMessage(0xA1, 2, , , "ahk_id " MainGui.Hwnd))

; Status Box
StatusStripe := MainGui.AddText("x12 y52 w4 h34 BackgroundFF5A6A")
MainGui.SetFont("s9 bold cFF5A6A", "Segoe UI")
StatusLabel := MainGui.AddText("x+0 yp w150 h34 0x200 Background" C_PANEL, "   STOPPED")
MainGui.SetFont("s9 c" C_SUB, "Consolas")
TimerLabel := MainGui.AddText("x+0 yp w54 h34 Right 0x200 Background" C_PANEL, "00:00  ")

MainGui.SetFont("s7 c" C_SUB, "Segoe UI")
SubInfoLabel := MainGui.AddText("x12 y90 w218 h14", "Ready to hunt")

; Stat Tiles
TileCtrls := Map()
for idx, label in ["SHOTS", "x2", "EQUIP", "SELLS"] {
    xPos := idx = 1 ? "x12 y108" : "x+3 yp"
    MainGui.SetFont("s11 bold c" C_TXT, "Segoe UI")
    TileCtrls[label] := MainGui.AddText(xPos " w51 h20 Center 0x200 Background" C_PANEL, "0")
}
for idx, label in ["SHOTS", "x2", "EQUIP", "SELLS"] {
    xPos := idx = 1 ? "x12 y128" : "x+3 yp"
    MainGui.SetFont("s6 bold c" C_DIM, "Segoe UI")
    MainGui.AddText(xPos " w51 h12 Center Background" C_PANEL, label)
}

; Feature Toggles
MainGui.AddText("x12 y148 w218 h1 Background242432")
MainGui.SetFont("s7 bold c" C_DIM, "Segoe UI")
MainGui.AddText("x12 y154 w218", "FEATURES")

MainGui.SetFont("s8 bold cFFFFFF", "Segoe UI")
btnHuntToggle := MainGui.AddText("x12 y170 w107 h24 Center 0x200 Background" (Opt["HuntEnabled"] ? C_GREEN : "3A2A30"), "HUNT: " (Opt["HuntEnabled"] ? "ON" : "OFF"))
btnHuntToggle.OnEvent("Click", (*) => ToggleOption("HuntEnabled", btnHuntToggle, "HUNT"))

btnX2Toggle := MainGui.AddText("x+4 yp w107 h24 Center 0x200 Background" (Opt["X2Enabled"] ? C_GREEN : "3A2A30"), "x2: " (Opt["X2Enabled"] ? "ON" : "OFF"))
btnX2Toggle.OnEvent("Click", (*) => ToggleOption("X2Enabled", btnX2Toggle, "x2 CLICK"))

; Action Buttons
MainGui.SetFont("s9 bold cFFFFFF", "Segoe UI")
btnStart := MainGui.AddText("x12 y202 w107 h32 Center 0x200 Background" C_GREEN, "▶  START")
btnStart.OnEvent("Click", (*) => StartMacro())

btnStop := MainGui.AddText("x+4 yp w107 h32 Center 0x200 Background" C_RED, "■  STOP")
btnStop.OnEvent("Click", (*) => StopMacro())

MainGui.SetFont("s8 bold cFFFFFF", "Segoe UI")
btnTest := MainGui.AddText("x12 y238 w107 h26 Center 0x200 Background" C_PANEL, "TEST SCAN")
btnTest.OnEvent("Click", (*) => RunDiagnostics())

btnSettings := MainGui.AddText("x+4 yp w107 h26 Center 0x200 Background" C_PANEL, "⚙  SETTINGS")
btnSettings.OnEvent("Click", (*) => ToggleSettings())

MainGui.AddText("x12 y272 w218 h1 Background242432")
MainGui.SetFont("s7 c" C_DIM, "Segoe UI")
MainGui.AddText("x12 y278 w218 h12 Center", "F1 Start · F2 Quit · F6 Sell · F7 Train")
MainGui.AddText("x12 y292 w218 h8")

; ==============================================================================
;  SETTINGS GUI
; ==============================================================================
SetGui := Gui("+AlwaysOnTop -Caption +ToolWindow +0x200000 +Owner" MainGui.Hwnd, "Settings - mysoul")
SetGui.BackColor := C_BG
SetGui.MarginX := 14, SetGui.MarginY := 10
sAccent := SetGui.AddText("x0 y0 w280 h3 Background" C_ACCENT)

SetGui.SetFont("s10 bold c" C_TXT, "Segoe UI")
sHead := SetGui.AddText("x14 y10 w220 h24 0x200", "SETTINGS")
sHead.OnEvent("Click", (*) => PostMessage(0xA1, 2, , , "ahk_id " SetGui.Hwnd))

SetGui.SetFont("s10 c" C_SUB, "Segoe UI")
sClose := SetGui.AddText("x246 y10 w32 h24 Center 0x200", "✕")
sClose.OnEvent("Click", (*) => SaveAndCloseSettings())

Tabs := SetGui.AddTab3("x14 y25 w262 h620", ["Targets", "Automation", "Aim & Walk", "Extra"])
Tabs.OnEvent("Change", ShowTab)

; --- TAB 1: TARGETS ---
Tabs.UseTab(1)
SetGui.SetFont("s7 bold c" C_SUB, "Segoe UI")
SetGui.AddText("x24 y70 w160", "RARITY TARGETS")
SetGui.AddText("x196 y70 w66", "PRIORITY")

RarityCtrls := []
for i, r in Rarities {
    yRow := 88 + (i - 1) * 19
    SetGui.SetFont("s8 bold cFFFFFF", "Segoe UI")
    b := SetGui.AddText("x24 y" yRow " w164 h18 Center 0x200 Background" (r.Enabled ? C_GREEN : "3A2A30"), r.Name ": " (r.Enabled ? "ON" : "OFF"))
    b.OnEvent("Click", ToggleRarity.Bind(i))
    SetGui.SetFont("s8 c" C_TXT, "Segoe UI")
    p := SetGui.AddEdit("x196 y" yRow " w34 h18 Number Limit1 Center -E0x200 Background" C_FIELD, r.Prio)
    sw := SetGui.AddText("x236 y" yRow " w26 h18 Background" r.Hex)
    RarityCtrls.Push({Btn: b, Prio: p, Swatch: sw})
}

SetGui.SetFont("s8 bold cFFFFFF", "Segoe UI")
btnShotMode := SetGui.AddText("x24 y380 w238 h24 Center 0x200 Background" C_PANEL, "MODE: " (Opt["InstantShot"] ? "INSTANT" : "TRACK THEN SHOOT"))
btnShotMode.OnEvent("Click", (*) => ToggleOption("InstantShot", btnShotMode, "MODE", "INSTANT", "TRACK THEN SHOOT"))

btnFloorLock := SetGui.AddText("x24 y408 w126 h24 Center 0x200 Background" (Opt["FloorLock"] ? C_GREEN : C_PANEL), "FLOOR LOCK: " (Opt["FloorLock"] ? "ON" : "OFF"))
btnFloorLock.OnEvent("Click", (*) => ToggleOption("FloorLock", btnFloorLock, "FLOOR LOCK"))

biomeList := []
for k, _ in BiomeFloors
    biomeList.Push(k)
SetGui.SetFont("s8 c" C_TXT, "Segoe UI")
ddlBiome := SetGui.AddDropDownList("x154 y408 w108 r12 Background" C_FIELD, biomeList)
ddlBiome.Text := Opt["SelectedBiome"]
ddlBiome.OnEvent("Change", UpdateSelectedBiome)

SetGui.SetFont("s8 c" C_TXT, "Segoe UI")
SetGui.AddText("x24 y438 w164 h22 0x200", "Hold out for best (sec):")
edHoldOut := SetGui.AddEdit("x196 y438 w66 h22 Number -E0x200 Background" C_FIELD, Opt["HoldOutSec"])

; --- TAB 2: AUTOMATION ---
Tabs.UseTab(2)
SetGui.SetFont("s8 bold cFFFFFF", "Segoe UI")
btnAutoWalk := SetGui.AddText("x24 y74 w238 h26 Center 0x200 Background" (Opt["AutoWalk"] ? C_GREEN : C_PANEL), "AUTO RESPAWN & WALK: " (Opt["AutoWalk"] ? "ON" : "OFF"))
btnAutoWalk.OnEvent("Click", (*) => ToggleOption("AutoWalk", btnAutoWalk, "AUTO RESPAWN & WALK"))

btnAutoEquip := SetGui.AddText("x24 y106 w238 h26 Center 0x200 Background" (Opt["AutoEquip"] ? C_GREEN : C_PANEL), "AUTO EQUIP BEST: " (Opt["AutoEquip"] ? "ON" : "OFF"))
btnAutoEquip.OnEvent("Click", (*) => ToggleOption("AutoEquip", btnAutoEquip, "AUTO EQUIP BEST"))

btnAutoSell := SetGui.AddText("x24 y138 w150 h26 Center 0x200 Background" (Opt["AutoSell"] ? C_GREEN : C_PANEL), "AUTO SELL: " (Opt["AutoSell"] ? "ON" : "OFF"))
btnAutoSell.OnEvent("Click", (*) => ToggleOption("AutoSell", btnAutoSell, "AUTO SELL"))

SetGui.SetFont("s8 c" C_TXT, "Segoe UI")
SetGui.AddText("x180 y140 w36 h22 0x200", "Every:")
edSellEvery := SetGui.AddEdit("x218 y140 w44 h22 Number -E0x200 Background" C_FIELD, Opt["SellEvery"])

SetGui.SetFont("s8 bold cFFFFFF", "Segoe UI")
btnRecSell := SetGui.AddText("x24 y174 w238 h26 Center 0x200 Background" C_PANEL, "RECORD SELL PATH (F6)")
btnRecSell.OnEvent("Click", (*) => TogglePathRecord("sell"))

btnRecTrain := SetGui.AddText("x24 y206 w238 h26 Center 0x200 Background" C_PANEL, "RECORD DUMMY PATH (F7)")
btnRecTrain.OnEvent("Click", (*) => TogglePathRecord("train"))

btnAutoBlizz := SetGui.AddText("x24 y244 w238 h26 Center 0x200 Background" (Opt["AutoBlizzard"] ? C_GREEN : C_PANEL), "AUTO BLIZZARD TRAIN: " (Opt["AutoBlizzard"] ? "ON" : "OFF"))
btnAutoBlizz.OnEvent("Click", (*) => ToggleOption("AutoBlizzard", btnAutoBlizz, "AUTO BLIZZARD TRAIN"))

SetGui.SetFont("s8 c" C_TXT, "Segoe UI")
SetGui.AddText("x24 y278 w164 h22 0x200", "Train duration (min):")
edTrainMin := SetGui.AddEdit("x196 y278 w66 h22 Number -E0x200 Background" C_FIELD, Opt["TrainMinutes"])

SetGui.AddText("x24 y306 w164 h22 0x200", "Repeat interval (min):")
edTrainInt := SetGui.AddEdit("x196 y306 w66 h22 Number -E0x200 Background" C_FIELD, Opt["TrainInterval"])

; --- TAB 3: AIM & WALK ---
Tabs.UseTab(3)
SetGui.SetFont("s8 c" C_TXT, "Segoe UI")
AddNumSetting(74,  "Aim speed:",          "AimGain",      &edAimGain)
AddNumSetting(104, "Aim below label:",    "LabelOffsetY", &edOffsetY)
AddNumSetting(134, "Aim floor height:",   "AimHeightPx",  &edHeightPx)
AddNumSetting(164, "Hold forward range (ms):", "HoldWMs", &edHoldW)
AddNumSetting(194, "Sweep speed:",        "SweepSpeed",   &edSweepSpd)
AddNumSetting(224, "Sweep width:",        "SweepWidth",   &edSweepWid)
AddNumSetting(254, "Respawn wait (ms):",  "RespawnMs",    &edRespawn)
AddNumSetting(284, "Camera zoom out:",    "WalkZoom",     &edZoom)
AddNumSetting(314, "Camera tilt down:",   "WalkTilt",     &edTilt)

; --- TAB 4: EXTRA ---
Tabs.UseTab(4)
SetGui.SetFont("s8 c" C_TXT, "Segoe UI")
SetGui.AddText("x24 y76 w110 h22 0x200", "x2 Hand Hex:")
edX2Hex := SetGui.AddEdit("x140 y76 w66 h22 Limit6 Uppercase -E0x200 Background" C_FIELD, Opt["X2Color"])
SetGui.SetFont("s8 bold cFFFFFF", "Segoe UI")
btnPickX2 := SetGui.AddText("x212 y76 w50 h22 Center 0x200 Background" C_PANEL, "PICK")
btnPickX2.OnEvent("Click", (*) => PickColorFromMouse(edX2Hex, "X2Color"))

SetGui.SetFont("s8 c" C_TXT, "Segoe UI")
AddNumSetting(108, "x2 Tolerance:", "X2Tol", &edX2Tol)

SetGui.AddText("x24 y144 w238 h20", "Window Opacity:")
sldAlpha := SetGui.AddSlider("x24 y164 w238 h24 Range130-255 NoTicks", Opt["Opacity"])
sldAlpha.OnEvent("Change", (*) => (Opt["Opacity"] := sldAlpha.Value, WinSetTransparent(Opt["Opacity"], MainGui), WinSetTransparent(Opt["Opacity"], SetGui)))

SetGui.SetFont("s8 bold cFFFFFF", "Segoe UI")
btnSounds := SetGui.AddText("x24 y204 w238 h26 Center 0x200 Background" (Opt["Sounds"] ? C_GREEN : C_PANEL), "SOUND EFFECTS: " (Opt["Sounds"] ? "ON" : "OFF"))
btnSounds.OnEvent("Click", (*) => ToggleOption("Sounds", btnSounds, "SOUND EFFECTS"))
SetGui.SetFont("s8 c" C_TXT, "Segoe UI")
SetGui.AddText("x24 y238 w238 h18", "SCRIPT UPDATE URL:")
edUpdateUrl := SetGui.AddEdit("x24 y258 w238 h24 -E0x200 Background" C_FIELD, Opt["UpdateUrl"])
SetGui.SetFont("s8 bold cFFFFFF", "Segoe UI")
btnCheckUpdate := SetGui.AddText("x24 y288 w238 h26 Center 0x200 Background" C_PANEL, "CHECK FOR UPDATE")
btnCheckUpdate.OnEvent("Click", (*) => CheckForScriptUpdate(true))

Tabs.UseTab()
SetGui.SetFont("s9 bold cFFFFFF", "Segoe UI")
btnSave := SetGui.AddText("x14 y664 w262 h32 Center 0x200 Background" C_ACCENT, "SAVE & CLOSE")
btnSave.OnEvent("Click", (*) => SaveAndCloseSettings())

SetGui.OnEvent("Close", (*) => SaveAndCloseSettings())
ShowTab()

MainGui.Show("x" (A_ScreenWidth - 250) " y240 h300")
WinSetTransparent(Opt["Opacity"], MainGui)
UpdateTargetSummary()

; ==============================================================================
;  HOTKEYS
; ==============================================================================
F1:: IsRunning ? StopMacro() : StartMacro()
F3:: IsRunning ? StopMacro() : StartMacro()
F2:: ExitMacro()
F4:: ExitMacro()
F6:: TogglePathRecord("sell")
F7:: TogglePathRecord("train")
F8:: SamplePixelUnderMouse()
F9:: ToggleTrainingMode()
F11:: CheckForScriptUpdate(true)

; ==============================================================================
;  CORE ENGINE
; ==============================================================================
StartMacro() {
    global IsRunning, CurrentState, StateTimer, RunStartTime, WalkStartTime, ScopeStuckStart, MovementWatchStart, ResetAttempts, InScopeView, ShotFired, RangeReady, AimLeveled, ContinueAfterHunt
    if IsRunning
        return
    SyncSettingsFromGui()
    SaveConfig()
    if !WinExist(TargetWindow) {
        SetBanner("ROBLOX NOT FOUND", "FFB547")
        BeepFeedback(250, 200)
        return
    }
    SetGui.Hide()
    WinActivate(TargetWindow)
    IsRunning := true
    RunStartTime := A_TickCount
    CurrentState := "INIT"
    StateTimer := A_TickCount
    WalkStartTime := StateTimer
    ScopeStuckStart := 0
    MovementWatchStart := StateTimer
    ResetAttempts := 0
    ContinueAfterHunt := false
    InScopeView := false
    ShotFired := false
    RangeReady := false
    AimLeveled := false
    BeepFeedback(880, 90)
    SetBanner("RUNNING", "3DDC84")
    SetTimer(MainLoop, 12)
    SetTimer(SmoothSweep, 25)
    SetTimer(ClockTick, 1000)
}

StopMacro(msg := "STOPPED") {
    global IsRunning, TrainingActive
    IsRunning := false
    TrainingActive := false
    SetTimer(MainLoop, 0)
    SetTimer(SmoothSweep, 0)
    SetTimer(ClockTick, 0)
    ReleaseAllKeys()
    StopOCRWorker()
    SetBanner(msg, msg = "STOPPED" ? "FF5A6A" : "FFB547")
    BeepFeedback(440, 90)
}

MainLoop() {
    global CurrentState, StateTimer, WalkStartTime, ScopeStuckStart, MovementWatchStart, ResetAttempts, InScopeView, ShotFired, RangeReady, AimLeveled, PostHuntClicked, ContinueAfterHunt, TrackingTarget
    global SweepOffset, SweepDirection, HuntsCompleted, SellQueued, EquipQueued, TrainingActive, TrainPhase
    global TrainEndTime, NextTrainTime, LastTrainFire, LastX2Check, LastX2Click
    global StatShots, StatX2, StatEquips, StatSells, ActiveFloorColors

    if !IsRunning
        return
    if !WinExist(TargetWindow) {
        StopMacro("ROBLOX CLOSED")
        return
    }
    if !WinActive(TargetWindow) {
        SetOCRRegion(0, 0, 0, 0)
        return
    }

    now := A_TickCount
    if (InScopeView && ScopeStuckStart && now - ScopeStuckStart >= 60000)
        || (!InScopeView && CurrentState = "WALK_LINE" && MovementWatchStart && now - MovementWatchStart >= 60000) {
        SetBanner("AUTO RESET · NO PROGRESS", "FFB547")
        ExecuteRespawn()
        Sleep(Opt["RespawnMs"])
        if !IsRunning
            return
        ReleaseAllKeys()
        InScopeView := false
        ShotFired := false
        RangeReady := false
        AimLeveled := false
        TrackingTarget := false
        ContinueAfterHunt := false
        ScopeStuckStart := 0
        MovementWatchStart := A_TickCount
        StateTimer := MovementWatchStart
        CurrentState := "PREP_CAMERA"
        return
    }

    if TrackingTarget
        return

    WinGetClientPos(&wx, &wy, &ww, &wh, TargetWindow)
    scale := wh / 1080
    cx := wx + ww // 2
    cy := wy + wh // 2
    ; 1. Background x2 Reward Clicker
    if Opt["X2Enabled"] && (now - LastX2Check > 350) && (now - LastX2Click > 500) {
        LastX2Check := now
        if CheckAndClickX2(wx, wy, ww, wh) {
            StatX2 += 1
            LastX2Click := now
            RefreshStats()
            return
        }
    }

    ; 2. Range Training Mode (F9 or Blizzard)
    if TrainingActive {
        SetOCRRegion(0, 0, 0, 0)
        HandleTraining(wx, wy, ww, wh, cx, cy, scale)
        return
    }
    if NextTrainTime && now >= NextTrainTime && !InScopeView && CurrentState != "POST_HUNT" && Opt["TrainPath"] != "" {
        BeginTraining(Opt["TrainMinutes"] * 60000)
        return
    }

    ; 3. Detect Scope State
    scopeOpen := IsSniperScopeOpen(wx, wy, ww, wh)

    if !scopeOpen {
        SetOCRRegion(0, 0, 0, 0)
        if InScopeView {
            InScopeView := false
            ShotFired := false
            RangeReady := false
            AimLeveled := false
            HuntsCompleted += 1
            EquipQueued := true
            CurrentState := "POST_HUNT"
            StateTimer := now
            PostHuntClicked := false
            ContinueAfterHunt := true
            SetBanner("HUNT FINISHED", "3DDC84")
        }

        if !Opt["HuntEnabled"] {
            SetBanner(Opt["X2Enabled"] ? "WATCHING x2" : "IDLE", "3DDC84")
            return
        }
        if !Opt["AutoWalk"] {
            SetBanner("WAITING FOR SCOPE", "3DDC84")
            return
        }

        HandleWorldMovement(wx, wy, ww, wh, cx, cy, scale)
        return
    }

    ; 4. Inside Sniper Scope
    if !Opt["HuntEnabled"] {
        SetOCRRegion(0, 0, 0, 0)
        return
    }

    if !InScopeView {
        ReleaseAllKeys()
        InScopeView := true
        ScopeStuckStart := now
        ContinueAfterHunt := false
        ShotFired := false
        RangeReady := false
        AimLeveled := false
        SweepOffset := 0
        SweepDirection := 1
        ResetAttempts := 0
        StateTimer := now
        SetBanner("SCOPE ACTIVE", "3DDC84")
        return
    }

    if ShotFired {
        SetOCRRegion(0, 0, 0, 0)
        return
    }

    if !RangeReady {
        RangeReady := true
        if Opt["HoldWMs"] > 0 {
            SetBanner("SETTING RANGE", "3DDC84")
            Send("{w down}")
            Send("{Up down}")
            Sleep(Opt["HoldWMs"])
            Send("{w up}")
            Send("{Up up}")
            Sleep(80)
            DllCall("mouse_event", "UInt", 0x0008, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
            Sleep(40)
            lowerRemain := ClampVal(Round(50 * scale), 20, 75)
            while lowerRemain > 0 {
                lowerStep := Min(12, lowerRemain)
                DllCall("mouse_event", "UInt", 0x0001, "Int", 0, "Int", lowerStep, "UInt", 0, "UPtr", 0)
                lowerRemain -= lowerStep
                Sleep(12)
            }
            DllCall("mouse_event", "UInt", 0x0010, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
        }
        return
    }

    if !AimLeveled {
        AimLeveled := true
        SetBanner("LEVELING AIM", "3DDC84")
        AlignPitchToFloor(cx, cy, scale)
        if Opt["FloorLock"]
            SampleFloorUnderCrosshair(cx, cy, scale)
        return
    }

    activeRarityCount := 0
    for r in Rarities
        if r.Enabled
            activeRarityCount += 1
    if activeRarityCount = 0 {
        SetBanner("NO RARITIES ENABLED", "FF5A6A")
        return
    }

    ; Search for matching rarity label near crosshair
    rad := Round(300 * scale)
    if ScanForRarity(cx, cy, rad, scale, &targetX, &targetY, &rarityName) {
        if PrioOf(rarityName) > LowestActivePrio() && (now - StateTimer < Opt["HoldOutSec"] * 1000) {
            SetBanner("HOLDING FOR BETTER", "F2B705")
        } else if Opt["FloorLock"] && ActiveFloorColors.Length > 0 && !VerifyGroundMatch(targetX, targetY, scale) {
            SetBanner("SKIPPED OTHER AREA", "F2B705")
        } else {
            if Opt["InstantShot"] {
                DllCall("mouse_event", "UInt", 0x0002, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
                DllCall("mouse_event", "UInt", 0x0004, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
                ShotFired := true
                StatShots += 1
                RefreshStats()
                BeepFeedback(1500, 110)
                SetBanner("SHOT " rarityName "!", "A98BFF")
                return
            }
            SetBanner("TRACKING " rarityName, "F2B705")
            if TrackAndFire(cx, cy, scale, rarityName) {
                ShotFired := true
                StatShots += 1
                RefreshStats()
                BeepFeedback(1500, 110)
                SetBanner("SHOT " rarityName "!", "A98BFF")
            } else {
                AimLeveled := false
            }
            return
        }
    }

    SetBanner("SCANNING...", "3DDC84")
}

SmoothSweep() {
    global SweepOffset, SweepDirection, TrackingTarget
    if !IsRunning || !InScopeView || ShotFired || TrackingTarget || !RangeReady || !AimLeveled || Opt["InstantShot"]
        return
    limit := Max(30, Opt["SweepWidth"])
    step := Max(1, Round(Opt["SweepSpeed"] * 0.12)) * SweepDirection
    DllCall("mouse_event", "UInt", 0x0001, "Int", step, "Int", 0, "UInt", 0, "UPtr", 0)
    SweepOffset += step
    if Abs(SweepOffset) >= limit
        SweepDirection := SweepOffset > 0 ? -1 : 1
}

; ==============================================================================
;  MOVEMENT, SELLING & EQUIPPING
; ==============================================================================
HandleWorldMovement(wx, wy, ww, wh, cx, cy, scale) {
    global CurrentState, StateTimer, WalkStartTime, ScopeStuckStart, MovementWatchStart, ResetAttempts, SellQueued, EquipQueued, HuntsCompleted, StatEquips, StatSells, PostHuntClicked, ContinueAfterHunt
    now := A_TickCount

    if CurrentState = "POST_HUNT" {
        if now - StateTimer < 4500 {
            SetBanner("CATCH REVEAL...", "3DDC84")
            if !PostHuntClicked && now - StateTimer >= 1000 {
                PostHuntClicked := true
                ClickAt(cx, wy + Round(wh * 0.92))
            }
            return
        }
        PostHuntClicked := false
        ContinueAfterHunt := false
        SetBanner("RESPAWNING AFTER SHOT", "3DDC84")
        ResetAttempts += 1
        ExecuteRespawn()
        Sleep(Opt["RespawnMs"])
        if !IsRunning
            return
        CurrentState := "PREP_CAMERA"
        return
    }

    if CurrentState = "INIT" {
        if ResetAttempts >= 3 {
            StopMacro("STUCK · STOPPED")
            return
        }
        if Opt["AutoEquip"] && EquipQueued {
            SetBanner("EQUIPPING BEST", "3DDC84")
            if TriggerEquipBest(wx, wy, ww, wh, scale) {
                StatEquips += 1
                RefreshStats()
            }
            EquipQueued := false
        }
        if Opt["AutoSell"] && !SellQueued && HuntsCompleted >= Opt["SellEvery"]
            SellQueued := true

        if SellQueued && Opt["SellPath"] != "" {
            ContinueAfterHunt := false
            SetBanner("RESPAWNING", "3DDC84")
            ResetAttempts += 1
            ExecuteRespawn()
            Sleep(Opt["RespawnMs"])
            if !IsRunning
                return
            CurrentState := "SELL_ROUTE"
        } else if ContinueAfterHunt && !SellQueued {
            WalkStartTime := now
            CurrentState := "WALK_LINE"
        } else {
            ContinueAfterHunt := false
            SetBanner("RESPAWNING", "3DDC84")
            ResetAttempts += 1
            ExecuteRespawn()
            Sleep(Opt["RespawnMs"])
            if !IsRunning
                return
            CurrentState := "PREP_CAMERA"
        }
        return
    }

    if CurrentState = "SELL_ROUTE" {
        SetBanner("WALKING TO SELL", "3DDC84")
        if !PlayRecordedPath(Opt["SellPath"])
            return
        Sleep(400)
        Send("e")
        Sleep(800)
        if ClickSellAllButton(wx, wy, ww, wh, scale) {
            StatSells += 1
            RefreshStats()
            BeepFeedback(1320, 120)
        }
        HuntsCompleted := 0
        SellQueued := false
        ExecuteRespawn()
        Sleep(Opt["RespawnMs"])
        CurrentState := "PREP_CAMERA"
        return
    }

    if CurrentState = "PREP_CAMERA" {
        SetBanner("ADJUSTING CAMERA", "3DDC84")
        MouseGlide(cx, cy)
        Sleep(40)
        if Opt["WalkZoom"] > 0 {
            Send("{WheelDown " Opt["WalkZoom"] "}")
            Sleep(120)
        }
        if Opt["WalkTilt"] > 0 {
            DllCall("mouse_event", "UInt", 0x0008, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
            Sleep(40)
            rem := Opt["WalkTilt"]
            while rem > 0 {
                dy := Min(25, rem)
                DllCall("mouse_event", "UInt", 0x0001, "Int", 0, "Int", dy, "UInt", 0, "UPtr", 0)
                rem -= dy
                Sleep(10)
            }
            DllCall("mouse_event", "UInt", 0x0010, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
        }
        WalkStartTime := A_TickCount
        MovementWatchStart := WalkStartTime
        CurrentState := "WALK_LINE"
        return
    }

    if CurrentState = "WALK_LINE" {
        if now - WalkStartTime > 14000
            WalkStartTime := now
        if Opt["SelectedBiome"] != "Auto" && BiomeFloors.Has(Opt["SelectedBiome"]) {
            ActiveFloorColors := BiomeFloors[Opt["SelectedBiome"]].Clone()
            if VerifyBiomeAtCrosshair(cx, cy, scale) {
                if HeldMoveKeys["Up"] {
                    Send("{Up up}")
                    HeldMoveKeys["Up"] := false
                }
                if HeldMoveKeys["Down"] {
                    Send("{Down up}")
                    HeldMoveKeys["Down"] := false
                }
                MovementWatchStart := now
                SetBanner("STOPPED · " Opt["SelectedBiome"], "3DDC84")
                return
            }
        }
        if Opt["SelectedBiome"] = "Auto"
            SetBanner("AUTO · MOVING BACKWARD ON PAD", "3DDC84")
        else
            SetBanner(ContinueAfterHunt ? "RETURNING TO AREA" : "MOVING FORWARD TO " Opt["SelectedBiome"], "3DDC84")

        if Opt["SelectedBiome"] = "Auto" {
            if HeldMoveKeys["Up"] {
                Send("{Up up}")
                HeldMoveKeys["Up"] := false
            }
            HoldMoveKeys(false, false, true, false)
            if HeldMoveKeys["Down"] != true
                Send("{Down down}")
            HeldMoveKeys["Down"] := true
        } else {
            if HeldMoveKeys["Down"] {
                Send("{Down up}")
                HeldMoveKeys["Down"] := false
            }
            HoldMoveKeys(false, false, false, false)
            if HeldMoveKeys["Up"] != true
                Send("{Up down}")
            HeldMoveKeys["Up"] := true
        }
        for key in ["Left", "Right"] {
            if HeldMoveKeys.Has(key) && HeldMoveKeys[key] {
                Send("{" key " up}")
                HeldMoveKeys[key] := false
            }
        }
    }
}

HandleTraining(wx, wy, ww, wh, cx, cy, scale) {
    global TrainingActive, TrainPhase, TrainEndTime, LastTrainFire, InScopeView, ShotFired, RangeReady, AimLeveled, CurrentState
    now := A_TickCount

    if TrainPhase = "RESET" {
        SetBanner("TRAIN: RESPAWN", "7FD3FF")
        ExecuteRespawn()
        Sleep(Opt["RespawnMs"])
        TrainPhase := "WALK"
        return
    }
    if TrainPhase = "WALK" {
        SetBanner("TRAIN: TO DUMMY", "7FD3FF")
        if !PlayRecordedPath(Opt["TrainPath"])
            return
        Sleep(300)
        Send("e")
        Sleep(1000)
        MouseGlide(cx, cy)
        TrainPhase := "SHOOT"
        return
    }
    if TrainPhase = "SHOOT" {
        if now >= TrainEndTime {
            TrainPhase := "FINISH"
            return
        }
        if now - LastTrainFire >= 160 {
            FireSniper()
            LastTrainFire := now
        }
        rem := Max(0, (TrainEndTime - now) // 1000)
        SetBanner(Format("TRAINING · {}:{:02}", rem // 60, Mod(rem, 60)), "7FD3FF")
        return
    }
    if TrainPhase = "FINISH" {
        SetBanner("TRAIN COMPLETE", "7FD3FF")
        ExecuteRespawn()
        Sleep(Opt["RespawnMs"])
        TrainingActive := false
        TrainPhase := ""
        InScopeView := false
        ShotFired := false
        RangeReady := false
        AimLeveled := false
        CurrentState := "PREP_CAMERA"
    }
}

; ==============================================================================
;  VISION & TARGETING
; ==============================================================================
IsSniperScopeOpen(wx, wy, ww, wh) {
    cx := wx + ww // 2
    cy := wy + wh // 2
    scale := wh / 1080
    radius := Max(100, Round(300 * scale))
    arm := Round(270 * scale)
    sideOffset := Max(4, Round(8 * scale))
    capture := CaptureScreenRegion(cx - radius, cy - radius, radius * 2 + 1, radius * 2 + 1)

    crosshairPoints := [
        {X: cx - arm, Y: cy, SideX: 0, SideY: sideOffset},
        {X: cx + arm, Y: cy, SideX: 0, SideY: sideOffset},
        {X: cx, Y: cy - arm, SideX: sideOffset, SideY: 0},
        {X: cx, Y: cy + arm, SideX: sideOffset, SideY: 0}
    ]
    lineHits := 0
    for point in crosshairPoints {
        linePixel := Brightness(GetCapturedPixel(capture, point.X, point.Y))
        sidePixel := Brightness(GetCapturedPixel(capture, point.X + point.SideX, point.Y + point.SideY))
        if linePixel < 45 && sidePixel - linePixel > 20
            lineHits += 1
    }

    centerPixel := Brightness(GetCapturedPixel(capture, cx, cy))
    return lineHits >= 3 && centerPixel > 25
}

ScanForRarity(cx, cy, rad, scale, &outX, &outY, &outName, filterName := "", refX := 0, refY := 0) {
    global OCRResultFresh, OCRWords, OCRResultX, OCRResultY, OCRLastSequence
    global OCRCandidateSequence, OCRCandidateName, OCRCandidateX, OCRCandidateY, OCRCandidateCount
    OCRResultFresh := false
    if !EnsureOCRWorker()
        return false

    SetOCRRegion(cx - rad, cy - rad, rad * 2 + 1, rad * 2 + 1)
    if !ReadOCRResult()
        return false

    bestPrio := 99, bestDist := 99999999, found := false
    anchorX := refX ? refX : cx
    anchorY := refY ? refY : cy
    for word in OCRWords {
        text := NormalizeOCRWord(word.Text)
        for item in Rarities {
            if !item.Enabled || (filterName != "" && item.Name != filterName)
                continue
            if text != item.Name
                continue

            x := OCRResultX + word.X + word.Width // 2
            y := OCRResultY + word.Y + word.Height // 2
            dist := (x - anchorX) ** 2 + (y - anchorY) ** 2
            if refX && refY && dist > Max(90, Round(180 * scale)) ** 2
                continue
            itemPrio := EffectiveRarityPriority(item)
            if !found || itemPrio < bestPrio || (itemPrio = bestPrio && dist < bestDist) {
                found := true
                bestPrio := itemPrio
                bestDist := dist
                outX := x
                outY := y
                outName := item.Name
            }
        }
    }
    if OCRCandidateSequence = OCRLastSequence
        return OCRCandidateCount >= 2 && found

    OCRCandidateSequence := OCRLastSequence
    if !found {
        OCRCandidateName := ""
        OCRCandidateCount := 0
        return false
    }

    stableRadius := Max(45, Round(80 * scale))
    if OCRCandidateName = outName && (outX - OCRCandidateX) ** 2 + (outY - OCRCandidateY) ** 2 <= stableRadius ** 2
        OCRCandidateCount += 1
    else {
        OCRCandidateName := outName
        OCRCandidateCount := 1
    }
    OCRCandidateX := outX
    OCRCandidateY := outY
    return OCRCandidateCount >= 2
}

EnsureOCRWorker() {
    global OCRBasePath, OCRRegionPath, OCRCapturePath, OCRResultPath, OCRErrorPath, OCRStopPath
    global OCRProcessId, OCRWorkerPid, OCRLastSequence, OCRWords, OCRRegionSpec
    global OCRCandidateSequence, OCRCandidateName, OCRCandidateX, OCRCandidateY, OCRCandidateCount
    if OCRWorkerPid {
        if ProcessExist(OCRWorkerPid) {
            if !FileExist(OCRStopPath)
                return true
            ProcessWaitClose(OCRWorkerPid, 2)
            if ProcessExist(OCRWorkerPid)
                return false
        }
        OCRWorkerPid := 0
        if FileExist(OCRErrorPath)
            return ReportOCRError(FileRead(OCRErrorPath, "UTF-8"))
    }

    DirCreate(OCRBasePath)
    for path in [OCRRegionPath, OCRCapturePath, OCRResultPath, OCRResultPath ".tmp", OCRResultPath ".bak", OCRErrorPath, OCRStopPath]
        if FileExist(path)
            FileDelete(path)

    OCRLastSequence := 0
    OCRWords := []
    OCRRegionSpec := ""
    OCRCandidateSequence := 0
    OCRCandidateName := ""
    OCRCandidateX := 0
    OCRCandidateY := 0
    OCRCandidateCount := 0
    FileAppend(GetOCRWorkerScript(), OCRWorkerScriptPath, "UTF-8")
    command := Format(
        '"{1}\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -STA -ExecutionPolicy Bypass -File "{2}" -RegionPath "{3}" -CapturePath "{4}" -ResultPath "{5}" -StopPath "{6}" -ErrorPath "{7}" -OwnerPid {8}',
        A_WinDir, OCRWorkerScriptPath, OCRRegionPath, OCRCapturePath, OCRResultPath, OCRStopPath, OCRErrorPath, OCRProcessId
    )
    Run(command, A_ScriptDir, "Hide", &OCRWorkerPid)
    return true
}


GetOCRWorkerScript() {
    return "
(
param([string]$RegionPath, [string]$CapturePath, [string]$ResultPath, [string]$StopPath, [string]$ErrorPath, [int]$OwnerPid)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null = [Windows.Globalization.Language, Windows.Globalization, ContentType=WindowsRuntime]
$null = [Windows.Storage.StorageFile, Windows.Storage, ContentType=WindowsRuntime]
$null = [Windows.Storage.FileAccessMode, Windows.Storage, ContentType=WindowsRuntime]
$null = [Windows.Storage.Streams.IRandomAccessStream, Windows.Storage, ContentType=WindowsRuntime]
$null = [Windows.Graphics.Imaging.BitmapDecoder, Windows.Graphics.Imaging, ContentType=WindowsRuntime]
$null = [Windows.Media.Ocr.OcrEngine, Windows.Media.Ocr, ContentType=WindowsRuntime]
$utf8 = New-Object System.Text.UTF8Encoding($false)
$tab = [char]9
$newline = [Environment]::NewLine
$script:Utf8 = $utf8
$script:AsTaskMethod = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.IsGenericMethod -and $_.GetParameters().Count -eq 1 } | Select-Object -First 1
function Await-Operation([object]$Operation, [type]$ResultType) {
    $task = $script:AsTaskMethod.MakeGenericMethod($ResultType).Invoke($null, @($Operation))
    return $task.GetAwaiter().GetResult()
}
function Write-Result([string]$Text) {
    $tmp = $ResultPath + '.tmp'
    [IO.File]::WriteAllText($tmp, $Text, $script:Utf8)
    for ($attempt = 0; $attempt -lt 20; $attempt++) {
        try {
            if ([IO.File]::Exists($ResultPath)) {
                [IO.File]::Replace($tmp, $ResultPath, $ResultPath + '.bak')
            }
            else {
                [IO.File]::Move($tmp, $ResultPath)
            }
            return
        }
        catch [System.Management.Automation.MethodInvocationException] {
            if ($_.Exception.InnerException -isnot [System.IO.IOException] -or $attempt -ge 19) {
                throw
            }
            Start-Sleep -Milliseconds 10
        }
    }
}
try {
    $engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
    if (!$engine) {
        $language = [Windows.Globalization.Language]::new('en-US')
        $engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage($language)
    }
    if (!$engine) {
        throw 'Windows OCR is unavailable. Install an English OCR language pack.'
    }
    $sequence = 0
    while (!(Test-Path -LiteralPath $StopPath)) {
        if (!(Get-Process -Id $OwnerPid -ErrorAction SilentlyContinue)) {
            break
        }
        $spec = [IO.File]::ReadAllText($RegionPath).Trim()
        $parts = $spec.Split(',')
        if ($parts.Length -ne 4) {
            throw 'The OCR region file is invalid.'
        }
        $x = [int]$parts[0]
        $y = [int]$parts[1]
        $width = [int]$parts[2]
        $height = [int]$parts[3]
        if ($width -gt 0 -and $height -gt 0) {
            $bitmap = [System.Drawing.Bitmap]::new($width, $height)
            $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
            try {
                $graphics.CopyFromScreen($x, $y, 0, 0, [System.Drawing.Size]::new($width, $height))
                if ([IO.File]::Exists($CapturePath)) {
                    [IO.File]::Delete($CapturePath)
                }
                $bitmap.Save($CapturePath, [System.Drawing.Imaging.ImageFormat]::Png)
            }
            finally {
                $graphics.Dispose()
                $bitmap.Dispose()
            }
            $storageFile = Await-Operation ([Windows.Storage.StorageFile]::GetFileFromPathAsync($CapturePath)) ([Windows.Storage.StorageFile])
            $stream = Await-Operation ($storageFile.OpenAsync([Windows.Storage.FileAccessMode]::Read)) ([Windows.Storage.Streams.IRandomAccessStream])
            $decoder = Await-Operation ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($stream)) ([Windows.Graphics.Imaging.BitmapDecoder])
            $softwareBitmap = Await-Operation ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
            $ocrResult = Await-Operation ($engine.RecognizeAsync($softwareBitmap)) ([Windows.Media.Ocr.OcrResult])
            $wordRecords = New-Object System.Collections.Generic.List[string]
            foreach ($line in $ocrResult.Lines) {
                foreach ($word in $line.Words) {
                    $text = [regex]::Replace([string]$word.Text, '[\x00-\x1F]', ' ').Trim()
                    if ($text) {
                        $bounds = $word.BoundingRect
                        $wordRecords.Add($text + $tab + [string][int][Math]::Floor($bounds.X) + $tab + [string][int][Math]::Floor($bounds.Y) + $tab + [string][int][Math]::Ceiling($bounds.Width) + $tab + [string][int][Math]::Ceiling($bounds.Height))
                    }
                }
            }
            $sequence += 1
            $payload = [string]$sequence + $tab + [string]$x + $tab + [string]$y + $newline + [string]::Join($newline, $wordRecords) + $newline
            Write-Result $payload
            $softwareBitmap.Dispose()
            $stream.Dispose()
        }
        Start-Sleep -Milliseconds 30
    }
}
catch {
    [IO.File]::WriteAllText($ErrorPath, $_.Exception.ToString(), $utf8)
    exit 1
}
)"
}

SetOCRRegion(x, y, width, height) {
    global OCRWorkerPid, OCRRegionPath, OCRRegionSpec
    global OCRCandidateSequence, OCRCandidateName, OCRCandidateX, OCRCandidateY, OCRCandidateCount
    if !OCRWorkerPid
        return
    spec := Format("{},{},{},{}", Round(x), Round(y), Round(width), Round(height))
    if spec = OCRRegionSpec
        return
    file := FileOpen(OCRRegionPath, "w", "UTF-8-RAW")
    if !file
        throw Error("Unable to set the OCR capture region.")
    file.Write(spec)
    file.Close()
    OCRRegionSpec := spec
    OCRCandidateSequence := 0
    OCRCandidateName := ""
    OCRCandidateX := 0
    OCRCandidateY := 0
    OCRCandidateCount := 0
}

ReadOCRResult() {
    global OCRWorkerPid, OCRResultPath, OCRErrorPath, OCRResultFresh
    global OCRLastSequence, OCRResultX, OCRResultY, OCRWords
    OCRResultFresh := false
    if FileExist(OCRErrorPath)
        return ReportOCRError(FileRead(OCRErrorPath, "UTF-8"))
    if !OCRWorkerPid || !ProcessExist(OCRWorkerPid) {
        if OCRWorkerPid
            return ReportOCRError("The OCR worker stopped unexpectedly.")
        return false
    }
    if !FileExist(OCRResultPath)
        return false

    resultText := ""
    Loop 8 {
        try {
            resultText := FileRead(OCRResultPath, "UTF-8")
            break
        } catch OSError as err {
            if A_Index = 8
                throw err
            Sleep(10)
        }
    }
    if resultText = ""
        return false

    lines := StrSplit(resultText, "`n", "`r")
    header := StrSplit(lines[1], "`t")
    if header.Length < 3
        throw Error("The OCR worker returned an invalid result header.")
    sequence := Integer(header[1])
    if sequence <= OCRLastSequence
        return false

    OCRLastSequence := sequence
    OCRResultX := Integer(header[2])
    OCRResultY := Integer(header[3])
    OCRWords := []
    for index, line in lines {
        if index = 1 || line = ""
            continue
        fields := StrSplit(line, "`t")
        if fields.Length < 5
            continue
        OCRWords.Push({
            Text: fields[1],
            X: Integer(fields[2]),
            Y: Integer(fields[3]),
            Width: Integer(fields[4]),
            Height: Integer(fields[5])
        })
    }
    OCRResultFresh := true
    return true
}

ReportOCRError(message) {
    StopMacro("OCR FAILED")
    MsgBox("Rarity OCR failed:`n`n" message)
    return false
}

NormalizeOCRWord(text) {
    text := StrUpper(RegExReplace(text, "[^A-Za-z0-9]", ""))
    text := StrReplace(text, "0", "O")
    text := StrReplace(text, "1", "I")
    return StrReplace(text, "5", "S")
}

StopOCRWorker() {
    global OCRWorkerPid, OCRBasePath, OCRRegionPath, OCRCapturePath, OCRResultPath
    global OCRErrorPath, OCRStopPath, OCRRegionSpec, OCRLastSequence, OCRWords, OCRResultFresh
    global OCRCandidateSequence, OCRCandidateName, OCRCandidateX, OCRCandidateY, OCRCandidateCount
    if OCRWorkerPid && ProcessExist(OCRWorkerPid) {
        SetOCRRegion(0, 0, 0, 0)
        FileAppend("stop", OCRStopPath, "UTF-8-RAW")
        ProcessWaitClose(OCRWorkerPid, 3)
        if ProcessExist(OCRWorkerPid)
            return
    }

    OCRWorkerPid := 0
    OCRRegionSpec := ""
    OCRLastSequence := 0
    OCRWords := []
    OCRResultFresh := false
    OCRCandidateSequence := 0
    OCRCandidateName := ""
    OCRCandidateX := 0
    OCRCandidateY := 0
    OCRCandidateCount := 0
    for path in [OCRRegionPath, OCRCapturePath, OCRResultPath, OCRResultPath ".tmp", OCRResultPath ".bak", OCRErrorPath, OCRStopPath]
        if FileExist(path)
            FileDelete(path)
    if DirExist(OCRBasePath)
        DirDelete(OCRBasePath)
}

CaptureScreenRegion(x, y, width, height) {
    if width <= 0 || height <= 0
        throw ValueError("Screen capture dimensions must be positive.")

    screenDC := DllCall("GetDC", "Ptr", 0, "Ptr")
    if !screenDC
        throw Error("Unable to acquire the screen device context.")

    memoryDC := 0
    bitmap := 0
    oldBitmap := 0
    try {
        memoryDC := DllCall("gdi32\CreateCompatibleDC", "Ptr", screenDC, "Ptr")
        if !memoryDC
            throw Error("Unable to create a compatible device context.")

        bitmap := DllCall("gdi32\CreateCompatibleBitmap", "Ptr", screenDC, "Int", width, "Int", height, "Ptr")
        if !bitmap
            throw Error("Unable to create a screen capture bitmap.")

        oldBitmap := DllCall("gdi32\SelectObject", "Ptr", memoryDC, "Ptr", bitmap, "Ptr")
        if !oldBitmap
            throw Error("Unable to select the screen capture bitmap.")

        if !DllCall("gdi32\BitBlt", "Ptr", memoryDC, "Int", 0, "Int", 0, "Int", width, "Int", height,
            "Ptr", screenDC, "Int", x, "Int", y, "UInt", 0x00CC0020, "Int")
            throw Error("Unable to copy the screen into the capture bitmap.")

        DllCall("gdi32\SelectObject", "Ptr", memoryDC, "Ptr", oldBitmap, "Ptr")
        oldBitmap := 0

        bitmapInfo := Buffer(40, 0)
        NumPut("UInt", 40, bitmapInfo, 0)
        NumPut("Int", width, bitmapInfo, 4)
        NumPut("Int", -height, bitmapInfo, 8)
        NumPut("UShort", 1, bitmapInfo, 12)
        NumPut("UShort", 32, bitmapInfo, 14)

        pixels := Buffer(width * height * 4, 0)
        rowsCopied := DllCall("gdi32\GetDIBits", "Ptr", memoryDC, "Ptr", bitmap, "UInt", 0, "UInt", height,
            "Ptr", pixels, "Ptr", bitmapInfo, "UInt", 0, "Int")
        if rowsCopied != height
            throw Error("Unable to read pixels from the capture bitmap.")
    } finally {
        if oldBitmap
            DllCall("gdi32\SelectObject", "Ptr", memoryDC, "Ptr", oldBitmap, "Ptr")
        if bitmap
            DllCall("gdi32\DeleteObject", "Ptr", bitmap)
        if memoryDC
            DllCall("gdi32\DeleteDC", "Ptr", memoryDC)
        DllCall("ReleaseDC", "Ptr", 0, "Ptr", screenDC, "Int")
    }

    return {X: x, Y: y, Width: width, Height: height, Pixels: pixels}
}

GetCapturedPixel(capture, x, y) {
    px := x - capture.X
    py := y - capture.Y
    if px < 0 || px >= capture.Width || py < 0 || py >= capture.Height
        return 0

    pixel := NumGet(capture.Pixels, (py * capture.Width + px) * 4, "UInt")
    return pixel & 0xFFFFFF
}

TrackAndFire(cx, cy, scale, targetName) {
    global TrackingTarget, OCRResultFresh
    rad := Round(320 * scale)
    tol := Max(8, Round(14 * scale))
    gain := Opt["AimGain"] / 100
    misses := 0
    anchorX := 0
    anchorY := 0

    TrackingTarget := true
    try {
        Loop 200 {
            if !IsRunning
                return false
            if !WinActive(TargetWindow) {
                SetOCRRegion(0, 0, 0, 0)
                return false
            }
            if !ScanForRarity(cx, cy, rad, scale, &lx, &ly, &_, targetName, anchorX, anchorY) {
                if OCRResultFresh {
                    misses += 1
                    if misses > 12
                        return false
                }
                Sleep(12)
                continue
            }
            misses := 0
            if !anchorX {
                anchorX := lx
                anchorY := ly
            } else {
                anchorX := Round(anchorX * 0.65 + lx * 0.35)
                anchorY := Round(anchorY * 0.65 + ly * 0.35)
            }
            errX := anchorX - cx
            errY := (anchorY + Round(Opt["LabelOffsetY"] * scale)) - cy
            if Abs(errX) <= tol && Abs(errY) <= tol {
                FireSniper()
                return true
            }
            dx := ClampVal(Round(errX * gain), -24, 24)
            dy := ClampVal(Round(errY * gain), -24, 24)
            DllCall("mouse_event", "UInt", 0x0001, "Int", dx, "Int", dy, "UInt", 0, "UPtr", 0)
            Sleep(18)
        }
        return false
    } finally {
        TrackingTarget := false
    }
}

AlignPitchToFloor(cx, cy, scale) {
    wantY := -Round(Opt["AimHeightPx"] * scale)
    searchBottom := cy - Max(18, Round(20 * scale))
    Loop 20 {
        if !IsRunning
            return
        if !PixelSearch(&_, &fy, cx - Round(220 * scale), cy - Round(350 * scale), cx + Round(220 * scale), searchBottom, 0xE83030, 45)
            return
        err := (fy - cy) - wantY
        if Abs(err) <= Round(15 * scale)
            return
        dy := ClampVal(Round(err * 0.35), -50, 50)
        DllCall("mouse_event", "UInt", 0x0001, "Int", 0, "Int", dy, "UInt", 0, "UPtr", 0)
        Sleep(60)
    }
}

SampleFloorUnderCrosshair(cx, cy, scale) {
    global ActiveFloorColors
    biome := Opt["SelectedBiome"]
    if biome != "Auto" && BiomeFloors.Has(biome) {
        knownColors := BiomeFloors[biome]
        sampledColors := []
        knownMatch := false
        for dx in [-45, 0, 45]
            sampledColors.Push(PixelGetColor(cx + Round(dx * scale), cy + Round(24 * scale)))
        for c in sampledColors
            for fc in knownColors
                if ColorDist(c, fc) <= 55 {
                    knownMatch := true
                    break
                }
        if knownMatch
            ActiveFloorColors := knownColors.Clone()
        else
            ActiveFloorColors := sampledColors
        return
    }
    ActiveFloorColors := []
    for dx in [-40, 0, 40]
        ActiveFloorColors.Push(PixelGetColor(cx + Round(dx * scale), cy + Round(24 * scale)))
}

VerifyGroundMatch(lx, ly, scale) {
    gy := ly + Round(55 * scale)
    for dx in [-45, 45] {
        c := PixelGetColor(lx + Round(dx * scale), gy)
        for fc in ActiveFloorColors {
            if ColorDist(c, fc) <= 55
                return true
        }
    }
    return false
}

VerifyBiomeAtCrosshair(cx, cy, scale) {
    samples := []
    for gyOffset in [24, 40, 55, 70, 85] {
        gy := cy + Round(gyOffset * scale)
        for dx in [-90, -45, 0, 45, 90] {
            samples.Push(PixelGetColor(cx + Round(dx * scale), gy))
        }
    }

    selectedBiome := Opt["SelectedBiome"]
    if selectedBiome = "Auto" || !BiomeFloors.Has(selectedBiome)
        return false

    selectedScore := 0
    runnerUpScore := 0
    for biomeName, floorColors in BiomeFloors {
        if biomeName = "Auto"
            continue
        zoneScore := 0
        for c in samples {
            matched := false
            for fc in floorColors {
                if ColorDist(c, fc) <= 55 {
                    matched := true
                    break
                }
            }
            if matched
                zoneScore += 1
        }
        if biomeName = selectedBiome
            selectedScore := zoneScore
        else if zoneScore > runnerUpScore
            runnerUpScore := zoneScore
    }

    return selectedScore >= 6 && selectedScore >= runnerUpScore + 2
}

LocateOrangeLine(wx, wy, ww, wh, cx, cy, scale, &lx, &ly) {
    return PixelSearch(&lx, &ly, wx + Round(ww * 0.15), wy + Round(wh * 0.20), wx + Round(ww * 0.85), wy + Round(wh * 0.85), 0xFF9E1B, 42)
}

CheckAndClickX2(wx, wy, ww, wh) {
    col := Integer("0x" Opt["X2Color"])
    if PixelSearch(&hx, &hy, wx + Round(ww * 0.05), wy + Round(wh * 0.15), wx + Round(ww * 0.95), wy + Round(wh * 0.90), col, Opt["X2Tol"]) {
        ClickAt(hx, hy)
        return true
    }
    return false
}

TriggerEquipBest(wx, wy, ww, wh, scale) {
    ; Click orange paw icon on right edge
    if PixelSearch(&px, &py, wx + Round(ww * 0.90), wy + Round(wh * 0.30), wx + ww - 5, wy + Round(wh * 0.70), 0xFF9E18, 35) {
        ClickAt(px, py)
        Sleep(700)
        ; Click lime EQUIP BEST button
        if PixelSearch(&ex, &ey, wx + Round(ww * 0.55), wy + Round(wh * 0.45), wx + ww - 10, wy + wh - 15, 0x4CE622, 45) {
            ClickAt(ex + Round(25 * scale), ey + Round(12 * scale))
            Sleep(500)
            return true
        }
    }
    return false
}

ClickSellAllButton(wx, wy, ww, wh, scale) {
    if PixelSearch(&sx, &sy, wx + Round(ww * 0.25), wy + Round(wh * 0.35), wx + Round(ww * 0.80), wy + Round(wh * 0.80), 0x4CE622, 45) {
        ClickAt(sx + Round(25 * scale), sy + Round(12 * scale))
        Sleep(650)
        ClickAt(sx + Round(25 * scale), sy + Round(12 * scale))
        Sleep(600)
        return true
    }
    return false
}

; ==============================================================================
;  PATH RECORDING & PLAYBACK
; ==============================================================================
TogglePathRecord(kind) {
    global IsRecording, RecType, RecBuffer, RecStart, RecKeyMap
    if IsRecording {
        SetTimer(RecordSampler, 0)
        IsRecording := false
        for k, down in RecKeyMap
            if down
                RecBuffer .= (A_TickCount - RecStart) ":" k ":0|"
        if RecStart = 0 || !InStr(RecBuffer, ":1|") {
            SetBanner("NO MOVEMENT RECORDED", "FF5A6A")
            BeepFeedback(250, 200)
            return
        }
        RecBuffer .= (A_TickCount - RecStart) ":end:0"
        if kind = "train" {
            Opt["TrainPath"] := RecBuffer
            SetBanner("DUMMY PATH SAVED", "3DDC84")
        } else {
            Opt["SellPath"] := RecBuffer
            SetBanner("SELL PATH SAVED", "3DDC84")
        }
        SaveConfig()
        BeepFeedback(1320, 120)
        return
    }
    if IsRunning
        StopMacro()
    if !WinExist(TargetWindow)
        return
    WinActivate(TargetWindow)
    Sleep(200)
    RecType := kind
    RecBuffer := ""
    RecStart := 0
    RecKeyMap := Map("w", false, "a", false, "s", false, "d", false, "Space", false)
    ExecuteRespawn()
    IsRecording := true
    SetBanner("REC " StrUpper(kind) " · PRESS " (kind = "train" ? "F7" : "F6"), "FF5A6A")
    BeepFeedback(880, 90)
    SetTimer(RecordSampler, 10)
}

RecordSampler() {
    global RecBuffer, RecStart, RecKeyMap
    for k, prev in RecKeyMap.Clone() {
        curr := GetKeyState(k, "P")
        if curr != prev {
            if RecStart = 0 {
                if !curr
                    continue
                RecStart := A_TickCount
            }
            RecBuffer .= (A_TickCount - RecStart) ":" k ":" (curr ? 1 : 0) "|"
            RecKeyMap[k] := curr
        }
    }
}

PlayRecordedPath(pathStr) {
    t0 := A_TickCount
    for token in StrSplit(pathStr, "|") {
        parts := StrSplit(token, ":")
        if parts.Length < 3
            continue
        while A_TickCount - t0 < Integer(parts[1]) {
            if !IsRunning {
                ReleaseAllKeys()
                return false
            }
            Sleep(5)
        }
        if parts[2] = "end"
            break
        Send("{" parts[2] (parts[3] = "1" ? " down}" : " up}"))
    }
    ReleaseAllKeys()
    return true
}

ToggleTrainingMode() {
    global TrainingActive, TrainPhase
    if TrainingActive {
        TrainPhase := "FINISH"
        return
    }
    BeginTraining(Opt["TrainMinutes"] * 60000)
}

BeginTraining(durationMs) {
    global TrainingActive, TrainPhase, TrainEndTime, NextTrainTime
    if Opt["TrainPath"] = "" {
        TogglePathRecord("train")
        return
    }
    if !IsRunning
        StartMacro()
    if !IsRunning
        return
    ReleaseAllKeys()
    TrainingActive := true
    TrainPhase := "RESET"
    TrainEndTime := A_TickCount + durationMs
    NextTrainTime := Opt["TrainInterval"] > 0 ? A_TickCount + Opt["TrainInterval"] * 60000 : 0
    SetBanner("TRAINING STARTED", "7FD3FF")
}

; ==============================================================================
;  COLOR & INPUT HELPERS
; ==============================================================================
Brightness(c) => (((c >> 16) & 0xFF) + ((c >> 8) & 0xFF) + (c & 0xFF)) / 3

ColorDist(c1, c2) {
    return Abs(((c1 >> 16) & 0xFF) - ((c2 >> 16) & 0xFF))
         + Abs(((c1 >> 8) & 0xFF) - ((c2 >> 8) & 0xFF))
         + Abs((c1 & 0xFF) - (c2 & 0xFF))
}

PrioOf(name) {
    for r in Rarities
        if r.Name = name
            return EffectiveRarityPriority(r)
    return 99
}

LowestActivePrio() {
    best := 99
    for r in Rarities
        if r.Enabled
            best := Min(best, EffectiveRarityPriority(r))
    return best
}

EffectiveRarityPriority(item) => item.Prio - (item.Name = "COSMIC" ? 1 : 0)

ExecuteRespawn() {
    global ScopeStuckStart, MovementWatchStart
    ReleaseAllKeys()
    Send("{Esc}")
    Sleep(550)
    Send("r")
    Sleep(500)
    Send("{Enter}")
    ScopeStuckStart := 0
    MovementWatchStart := A_TickCount
}

CheckForScriptUpdate(manual := false) {
    global Opt
    url := Trim(Opt["UpdateUrl"])
    if url = "" {
        if manual
            MsgBox("No update URL is configured yet.", "Script Update")
        return
    }

    tempScript := A_ScriptFullPath ".update"
    try {
        Download(url, tempScript)
        currentText := FileRead(A_ScriptFullPath, "UTF-8")
        updateText := FileRead(tempScript, "UTF-8")
    } catch Error as err {
        if FileExist(tempScript)
            FileDelete(tempScript)
        if manual
            MsgBox("Update download failed:`n" err.Message, "Script Update")
        return
    }

    if updateText = currentText {
        FileDelete(tempScript)
        if manual
            MsgBox("The script is already up to date.", "Script Update")
        return
    }

    updaterBat := A_Temp "\AFK_Macro_update_" DllCall("GetCurrentProcessId", "UInt") ".cmd"
    batText := '@echo off`r`ntimeout /t 2 /nobreak >nul`r`ncopy /y "' tempScript '" "' A_ScriptFullPath '" >nul`r`nstart "" "' A_ScriptFullPath '"`r`ndel "%~f0" >nul`r`n'
    FileDelete(updaterBat)
    FileAppend(batText, updaterBat, "UTF-8")
    Run(updaterBat)
    ExitApp()
}

FireSniper() {
    DllCall("mouse_event", "UInt", 0x0002, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
    Sleep(35)
    DllCall("mouse_event", "UInt", 0x0004, "Int", 0, "Int", 0, "UInt", 0, "UPtr", 0)
}

ClickAt(x, y) {
    MouseGlide(x, y)
    Sleep(20)
    Click()
}

MouseGlide(x, y) {
    MouseGetPos(&startX, &startY)
    distance := Sqrt((x - startX) ** 2 + (y - startY) ** 2)
    if distance = 0
        return

    steps := Min(20, Max(6, Round(distance / 25)))
    Loop steps {
        progress := A_Index / steps
        easedProgress := progress * progress * (3 - 2 * progress)
        nextX := Round(startX + (x - startX) * easedProgress)
        nextY := Round(startY + (y - startY) * easedProgress)
        MouseMove(nextX, nextY, 0)
        Sleep(5)
    }
}

HoldMoveKeys(w, a, s, d) {
    global HeldMoveKeys
    want := Map("w", w, "a", a, "s", s, "d", d)
    for k, state in want {
        if HeldMoveKeys[k] != state {
            Send("{" k (state ? " down}" : " up}"))
            HeldMoveKeys[k] := state
        }
    }
}

HoldArrowKey(direction) {
    global HeldMoveKeys
    HoldMoveKeys(false, false, false, false)
    for key in ["Up", "Down", "Left", "Right"] {
        state := key = direction
        if HeldMoveKeys[key] != state {
            Send("{" key (state ? " down}" : " up}"))
            HeldMoveKeys[key] := state
        }
    }
}

ReleaseAllKeys() {
    global HeldMoveKeys
    for k in ["w", "a", "s", "d", "Up", "Down", "Left", "Right", "Space"] {
        try Send("{" k " up}")
        if HeldMoveKeys.Has(k)
            HeldMoveKeys[k] := false
    }
}

ClampVal(v, lo, hi) => v < lo ? lo : v > hi ? hi : v

; ==============================================================================
;  UI & SETTINGS PERSISTENCE
; ==============================================================================
AddNumSetting(yPos, labelText, optKey, &editCtrl) {
    SetGui.AddText("x24 y" yPos " w164 h22 0x200", labelText)
    editCtrl := SetGui.AddEdit("x196 y" yPos " w66 h22 Number -E0x200 Background" C_FIELD, Opt[optKey])
}

ToggleOption(key, btnCtrl, prefix, onLabel := "ON", offLabel := "OFF") {
    Opt[key] := !Opt[key]
    btnCtrl.Text := prefix ": " (Opt[key] ? onLabel : offLabel)
    if onLabel = "ON" {
        btnCtrl.Opt("Background" (Opt[key] ? C_GREEN : (key = "HuntEnabled" || key = "X2Enabled" ? "3A2A30" : C_PANEL)))
        btnCtrl.Redraw()
    }
    BeepFeedback(1400, 20)
}

ToggleRarity(idx, *) {
    r := Rarities[idx]
    r.Enabled := !r.Enabled
    ctrl := RarityCtrls[idx].Btn
    ctrl.Text := r.Name ": " (r.Enabled ? "ON" : "OFF")
    ctrl.Opt("Background" (r.Enabled ? C_GREEN : "3A2A30"))
    ctrl.Redraw()
    UpdateTargetSummary()
    BeepFeedback(1400, 20)
}

UpdateTargetSummary() {
    names := []
    for r in Rarities
        if r.Enabled
            names.Push(r.Name)
    SubInfoLabel.Text := names.Length ? "Hunting: " JoinArr(names, " · ") : "No targets selected"
}

JoinArr(arr, sep) {
    out := ""
    for i, v in arr
        out .= (i > 1 ? sep : "") v
    return out
}

SetBanner(txt, col) {
    StatusLabel.Opt("c" col)
    StatusLabel.Text := "   " txt
    StatusStripe.Opt("Background" col)
    StatusStripe.Redraw()
}

RefreshStats() {
    TileCtrls["SHOTS"].Text := StatShots
    TileCtrls["x2"].Text := StatX2
    TileCtrls["EQUIP"].Text := StatEquips
    TileCtrls["SELLS"].Text := StatSells
}

ClockTick() {
    if !IsRunning
        return
    sec := (A_TickCount - RunStartTime) // 1000
    TimerLabel.Text := Format("{:02}:{:02}  ", sec // 60, Mod(sec, 60))
}

ToggleSettings() {
    if IsRunning
        StopMacro()
    if DllCall("IsWindowVisible", "Ptr", SetGui.Hwnd) {
        SaveAndCloseSettings()
        return
    }
    MainGui.GetPos(&gx, &gy, &gw)
    settingsHeight := 720
    sx := gx - 290 < 0 ? gx + gw + 8 : gx - 290
    sx := ClampVal(sx, 10, Max(10, A_ScreenWidth - 290))
    sy := Max(10, A_ScreenHeight - settingsHeight - 10)
    SetGui.Show("x" sx " y" sy " w280 h" settingsHeight)
    ShowTab()
    WinSetTransparent(Opt["Opacity"], SetGui)
}

ShowTab(*) {
    global SetGui
    scrollInfo := Buffer(28, 0)
    NumPut("UInt", 28, scrollInfo, 0)
    NumPut("UInt", 0x17, scrollInfo, 4)
    NumPut("Int", 0, scrollInfo, 8)
    NumPut("Int", 0, scrollInfo, 12)
    NumPut("UInt", 0, scrollInfo, 16)
    NumPut("Int", 0, scrollInfo, 20)
    DllCall("SetScrollInfo", "Ptr", SetGui.Hwnd, "Int", 1, "Ptr", scrollInfo, "Int", true, "Int")
}

HandleSettingsVScroll(wParam, lParam, msg, hwnd) {
    global SetGui, SettingsScrollPos, SettingsScrollMax, SettingsScrollPage
    if hwnd != SetGui.Hwnd
        return

    code := wParam & 0xFFFF
    if code = 0
        ScrollSettingsTo(SettingsScrollPos - 24)
    else if code = 1
        ScrollSettingsTo(SettingsScrollPos + 24)
    else if code = 2
        ScrollSettingsTo(SettingsScrollPos - SettingsScrollPage)
    else if code = 3
        ScrollSettingsTo(SettingsScrollPos + SettingsScrollPage)
    else if code = 5 {
        scrollInfo := Buffer(28, 0)
        NumPut("UInt", 28, scrollInfo, 0)
        NumPut("UInt", 0x10, scrollInfo, 4)
        DllCall("GetScrollInfo", "Ptr", SetGui.Hwnd, "Int", 1, "Ptr", scrollInfo, "Int")
        ScrollSettingsTo(NumGet(scrollInfo, 24, "Int"))
    } else {
        return
    }
    return 0
}

HandleSettingsMouseWheel(wParam, lParam, msg, hwnd) {
    global SetGui, SettingsScrollPos
    MouseGetPos(&mouseX, &mouseY, &mouseHwnd)
    if !mouseHwnd
        return
    rootHwnd := DllCall("GetAncestor", "Ptr", mouseHwnd, "UInt", 2, "Ptr")
    if rootHwnd != SetGui.Hwnd
        return

    delta := (wParam >> 16) & 0xFFFF
    if delta >= 0x8000
        delta -= 0x10000
    if delta = 0
        return 0

    notches := Max(1, Abs(delta) // 120)
    ScrollSettingsTo(SettingsScrollPos + (delta > 0 ? -30 : 30) * notches)
    return 0
}

ScrollSettingsTo(newPos) {
    global SetGui, Tabs, btnSave, SettingsScrollPos, SettingsScrollMax
    global SettingsScrollTop, SettingsScrollBottom, SettingsScrollSourceTop, SettingsScrollContentBottom
    newPos := ClampVal(newPos, 0, SettingsScrollMax)
    delta := SettingsScrollPos - newPos
    if delta {
        scrollRect := Buffer(16, 0)
        NumPut("Int", 14, scrollRect, 0)
        NumPut("Int", SettingsScrollSourceTop, scrollRect, 4)
        NumPut("Int", 276, scrollRect, 8)
        NumPut("Int", SettingsScrollContentBottom, scrollRect, 12)
        clipRect := Buffer(16, 0)
        NumPut("Int", 14, clipRect, 0)
        NumPut("Int", SettingsScrollTop, clipRect, 4)
        NumPut("Int", 276, clipRect, 8)
        NumPut("Int", SettingsScrollBottom, clipRect, 12)
        DllCall("user32\ScrollWindowEx", "Ptr", SetGui.Hwnd, "Int", 0, "Int", delta,
            "Ptr", scrollRect, "Ptr", clipRect, "Ptr", 0, "Ptr", 0, "UInt", 0x1 | 0x2 | 0x4, "Ptr")
        RestoreSettingsFixedControls()
    }

    SettingsScrollPos := newPos
    scrollInfo := Buffer(28, 0)
    NumPut("UInt", 28, scrollInfo, 0)
    NumPut("UInt", 0x4, scrollInfo, 4)
    NumPut("Int", newPos, scrollInfo, 20)
    DllCall("SetScrollInfo", "Ptr", SetGui.Hwnd, "Int", 1, "Ptr", scrollInfo, "Int", true, "Int")
}

RecordSettingsControlOrigins() {
    global SettingsControlOrigins
    for hwnd in GetSettingsControlHwnds() {
        rect := Buffer(16, 0)
        if !DllCall("GetWindowRect", "Ptr", hwnd, "Ptr", rect, "Int")
            throw Error("Unable to read a Settings control position.")

        topLeft := Buffer(8, 0)
        bottomRight := Buffer(8, 0)
        NumPut("Int", NumGet(rect, 0, "Int"), topLeft, 0)
        NumPut("Int", NumGet(rect, 4, "Int"), topLeft, 4)
        NumPut("Int", NumGet(rect, 8, "Int"), bottomRight, 0)
        NumPut("Int", NumGet(rect, 12, "Int"), bottomRight, 4)
        DllCall("ScreenToClient", "Ptr", SetGui.Hwnd, "Ptr", topLeft, "Int")
        DllCall("ScreenToClient", "Ptr", SetGui.Hwnd, "Ptr", bottomRight, "Int")
        x := NumGet(topLeft, 0, "Int")
        y := NumGet(topLeft, 4, "Int")
        SettingsControlOrigins[hwnd] := {
            X: x,
            Y: y,
            Width: NumGet(bottomRight, 0, "Int") - x,
            Height: NumGet(bottomRight, 4, "Int") - y
        }
    }
}

GetSettingsControlHwnds() {
    global SetGui
    detectHiddenWasEnabled := A_DetectHiddenWindows = "On"
    DetectHiddenWindows(true)
    try {
        return WinGetControlsHwnd("ahk_id " SetGui.Hwnd)
    } finally {
        DetectHiddenWindows(detectHiddenWasEnabled)
    }
}

NormalizeSettingsControlPositions() {
    global SettingsControlOrigins
    for hwnd, origin in SettingsControlOrigins {
        DllCall("SetWindowPos", "Ptr", hwnd, "Ptr", 0, "Int", origin.X, "Int", origin.Y,
            "Int", origin.Width, "Int", origin.Height, "UInt", 0x14, "Int")
    }
}

RestoreSettingsFixedControls() {
    global sAccent, sHead, sClose, Tabs, btnSave, SettingsControlOrigins
    for ctrl in [sAccent, sHead, sClose, Tabs, btnSave] {
        origin := SettingsControlOrigins[ctrl.Hwnd]
        DllCall("SetWindowPos", "Ptr", ctrl.Hwnd, "Ptr", 0, "Int", origin.X, "Int", origin.Y,
            "Int", origin.Width, "Int", origin.Height, "UInt", 0x14, "Int")
    }
}

SaveAndCloseSettings() {
    SyncSettingsFromGui()
    SaveConfig()
    SetGui.Hide()
}

SyncSettingsFromGui() {
    for i, r in Rarities
        r.Prio := Integer(RarityCtrls[i].Prio.Value || 5)
    Opt["SelectedBiome"] := ddlBiome.Text
    Opt["HoldOutSec"]    := Integer(edHoldOut.Value || 0)
    Opt["SellEvery"]     := Max(1, Integer(edSellEvery.Value || 1))
    Opt["TrainMinutes"]  := Max(1, Integer(edTrainMin.Value || 10))
    Opt["TrainInterval"] := Integer(edTrainInt.Value || 25)
    Opt["AimGain"]       := Integer(edAimGain.Value || 30)
    Opt["LabelOffsetY"]  := Integer(edOffsetY.Value || 40)
    Opt["AimHeightPx"]   := Integer(edHeightPx.Value || 60)
    Opt["HoldWMs"]       := edHoldW.Value = "" ? 10000 : Integer(edHoldW.Value)
    Opt["SweepSpeed"]    := Integer(edSweepSpd.Value || 10)
    Opt["SweepWidth"]    := Integer(edSweepWid.Value || 400)
    Opt["RespawnMs"]     := Integer(edRespawn.Value || 7000)
    Opt["WalkZoom"]      := Integer(edZoom.Value || 8)
    Opt["WalkTilt"]      := edTilt.Value = "" ? 0 : Integer(edTilt.Value)
    Opt["X2Color"]       := RegExMatch(edX2Hex.Value, "^[0-9A-Fa-f]{6}$") ? edX2Hex.Value : "FFF80C"
    Opt["X2Tol"]         := Integer(edX2Tol.Value || 35)
    Opt["UpdateUrl"]     := Trim(edUpdateUrl.Value)
}

UpdateSelectedBiome(*) {
    global Opt, ddlBiome
    Opt["SelectedBiome"] := ddlBiome.Text
}

SaveConfig() {
    for r in Rarities {
        IniWrite(r.Enabled ? 1 : 0, ConfigFile, "Rarities", r.Name "_On")
        IniWrite(r.Prio, ConfigFile, "Rarities", r.Name "_Prio")
    }
    for k, v in Opt
        IniWrite(v is Integer ? v : String(v), ConfigFile, "Config", k)
}

LoadConfig() {
    for r in Rarities {
        r.Enabled := IniRead(ConfigFile, "Rarities", r.Name "_On", r.Enabled ? 1 : 0) = 1
        r.Prio := Integer(IniRead(ConfigFile, "Rarities", r.Name "_Prio", r.Prio))
    }
    for k, v in Opt {
        raw := IniRead(ConfigFile, "Config", k, "")
        if raw != ""
            Opt[k] := (v is Integer && (v = 0 || v = 1) && (k ~= "Enabled|Auto|Shot|Lock|Blizzard|Sounds")) ? (raw = "1") : (v is Integer ? Integer(raw) : raw)
    }
}

PickColorFromMouse(targetEdit, optKey) {
    Loop 3 {
        ToolTip("Hover over target color... " (4 - A_Index))
        Sleep(1000)
    }
    MouseGetPos(&mx, &my)
    hex := Format("{:06X}", PixelGetColor(mx, my))
    targetEdit.Value := hex
    Opt[optKey] := hex
    ToolTip()
    BeepFeedback(1320, 120)
}

SamplePixelUnderMouse() {
    MouseGetPos(&mx, &my)
    col := PixelGetColor(mx, my)
    ToolTip("Sampled Color: " Format("0x{:06X}", col) " at (" mx ", " my ")")
    SetTimer(() => ToolTip(), -2500)
}

RunDiagnostics() {
    if !WinExist(TargetWindow) {
        MsgBox("Roblox window is not open.", "Test Scan - mysoul")
        return
    }
    WinActivate(TargetWindow)
    Sleep(300)
    WinGetClientPos(&wx, &wy, &ww, &wh, TargetWindow)
    scale := wh / 1080
    scope := IsSniperScopeOpen(wx, wy, ww, wh)
    found := false
    deadline := A_TickCount + 5000
    while A_TickCount < deadline {
        found := ScanForRarity(wx + ww // 2, wy + wh // 2, Round(300 * scale), scale, &lx, &ly, &rName)
        if found

            break
        Sleep(50)
    }
    line := LocateOrangeLine(wx, wy, ww, wh, wx + ww // 2, wy + wh // 2, scale, &_, &_)
    StopOCRWorker()
    MsgBox("Scope Open: " (scope ? "Yes" : "No")
        . "`nTarget Near Crosshair: " (found ? rName : "None")
        . "`nOrange Line Visible: " (line ? "Yes" : "No")
        . "`nClient Size: " ww "x" wh, "Test Scan - mysoul")
}

BeepFeedback(freq, dur) {
    if Opt["Sounds"]
        SoundBeep(freq, dur)
}

ExitMacro() {
    ReleaseAllKeys()
    StopOCRWorker()
    ExitApp()
}
