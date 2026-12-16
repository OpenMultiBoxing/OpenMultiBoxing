# Focus follows mouse: Windows' own setting from before is left alone until the checkbox/hotkey turns ours on,
# then restored when ours is off, while paused (mouse outside the game windows) and at exit; the checkbox
# (mouseFollow) keeps the user's choice, which applies again when the mouse is back in a game window
source [file join [file dirname [info script]] lib.tcl]
LoadProcs $env(OMB_TEST_APP)

proc Debug {msg} {}
set ffm {}
set delays {}
proc SetFocusFollowMouse {v} {global ffm; lappend ffm $v}
proc SetMouseDelay {v} {global delays; lappend delays $v}
set winFfm 0
set winDelay 0
proc GetFocusFollowMouse {} {global winFfm; set winFfm}
proc GetMouseDelay {} {global winDelay; set winDelay}
proc Reset {} {
    global ffm delays
    set ffm {}
    set delays {}
}
# what PeriodicChecks calls besides the pause
proc FirstFreeSlot {} {return ""}
proc CheckWindowsExist {} {}
proc IsOurs {w} {return 0}
proc OverlayToggle {} {}
proc OverlayUpdate {} {}
proc RRToggle {} {}
proc Focus {wh} {}
proc AddMouseToRRLabel {} {}
# (mirrors hidden while paused)
set mirrorsRefreshed {}
proc MirrorsRefreshAll {} {global mirrorsRefreshed isPaused; lappend mirrorsRefreshed $isPaused}
set pauseNow 0
proc ShouldPause {} {global pauseNow; list $pauseNow 0}

array set settings {autoCapture 0 mouseWatchInterval 0 mouseOutsideWindowsPauses 1 showOverlay 0
    mouseInsideGameWindowFocuses 0 mouseDelay 0 mouseFocusOffAtExit 1}
set hasRR 0
set hasBR 0
set rrOn 0
set mouseBroadcast 0
set networkPause 0
set lastFocusWindow 1

# Exit before the startup read Windows' setting (another copy running): nothing changed, no error
RevertMouseFollow
Check "exit before start" [list $ffm $delays] {{} {}}
set isPaused 0
set pauseSchedule {}

# the user's own setting (on, 200 ms), never turned on by us: untouched
set winFfm 1
set winDelay 200
InitMouseFollow
Check "own setting: checkbox off" $mouseFollow 0
Check "own setting: saved" $mouseOrig {1 200}
set pauseNow 1
PeriodicChecks
set pauseNow 0
PeriodicChecks
PeriodicChecks
Check "mirrors refreshed on pause changes" $mirrorsRefreshed {1 0}
UpdateMouseFollow
RevertMouseFollow
Check "own setting: untouched" [list $ffm $delays] {{} {}}
# reloads and profile switches keep it
set winDelay 0
InitMouseFollow
Check "init again: still saved" $mouseOrig {1 200}

# turned on: ours, then the user's back while paused
set mouseFollow 1
UpdateMouseFollow
Check "on: ours" [list $ffm $delays] {1 0}
Reset
set pauseNow 1
PeriodicChecks
Check "paused: user's setting back" [list $ffm $delays] {1 200}
Check "paused: checkbox still on" $mouseFollow 1
Reset
set pauseNow 0
PeriodicChecks
Check "back in game: ours again" [list $ffm $delays] {1 0}

# unchecking while paused: stays the user's when back in game
set pauseNow 1
PeriodicChecks
Reset
set mouseFollow 0
UpdateMouseFollow
Check "unchecked while paused" [list $ffm $delays] {1 200}
Reset
set pauseNow 0
PeriodicChecks
Check "stays the user's back in game" $ffm {}

# checking while paused: only applies once back in game
set pauseNow 1
PeriodicChecks
Reset
set mouseFollow 1
UpdateMouseFollow
Check "checked while paused: not yet" [list $ffm $delays] {1 200}
Reset
set pauseNow 0
PeriodicChecks
Check "checked while paused: on back in game" [list $ffm $delays] {1 0}

# not paused: checkbox applies right away
Reset
set mouseFollow 0
UpdateMouseFollow
Check "unchecked in game" [list $ffm $delays] {1 200}

# exit restores the user's setting, even when on
set mouseFollow 1
UpdateMouseFollow
Reset
RevertMouseFollow
Check "restored at exit" [list $ffm $delays] {1 200}

# exit while paused, keeping it on at exit (mouseFocusOffAtExit 0)
set settings(mouseFocusOffAtExit) 0
set pauseNow 1
PeriodicChecks
Reset
RevertMouseFollow
Check "kept on at exit" [list $ffm $delays] {1 0}
Reset
set mouseFollow 0
RevertMouseFollow
Check "off: user's at exit" [list $ffm $delays] {1 200}

# broadcasting leaves it alone (the real RRUpdate), also paused and back in game
set pauseNow 0
PeriodicChecks
set mouseFollow 1
UpdateMouseFollow
proc RRToggle {} {global rrOn; set rrOn [expr {!$rrOn}]; RRUpdate}
proc ReleaseBroadcastKeys {} {}
proc RRIndicatorLabel {} {return B}
proc RRKeysListChange {} {}
proc RRreadAllKeys {} {}
proc GetKeyboardState {} {}
proc PendHeldModifiers {} {}
set settings(rrInterval) 100000
set hasRR 1
Reset
RRToggle
Check "broadcasting: untouched" [list $mouseFollow $ffm $delays] {1 {} {}}
set pauseNow 1
PeriodicChecks
Check "paused broadcasting: user's" [list $rrOn $mouseFollow $ffm $delays] {0 1 1 200}
Reset
set pauseNow 0
PeriodicChecks
Check "back in game: broadcasting and ours" [list $rrOn $mouseFollow $ffm $delays] {1 1 1 0}
Reset
RevertMouseFollow
Check "broadcasting: kept on at exit" $ffm 1
RRToggle
Check "broadcasting off: untouched" $mouseFollow 1
set hasRR 0
set mouseFollow 0
UpdateMouseFollow

# mouse broadcast in message mode: turns it off, back on when stopped only if it was on before
set settings(mouseBroadcastUsePostMessage) 1
Reset
MouseBroadcast
MouseBroadcast
Check "mouse broadcast, was off: stays off" [list $mouseBroadcast $mouseFollow $ffm] {0 0 {}}
set mouseFollow 1
UpdateMouseFollow
Reset
MouseBroadcast
Check "mouse broadcast, was on: off" [list $mouseBroadcast $mouseFollow $ffm $delays] {1 0 1 200}
Reset
MouseBroadcast
Check "mouse broadcast stopped: back on" [list $mouseBroadcast $mouseFollow $ffm $delays] {0 1 1 0}
set settings(mouseBroadcastUsePostMessage) 0
Reset
MouseBroadcast
MouseBroadcast
Check "mouse broadcast, not message mode: untouched" [list $mouseFollow $ffm] {1 {}}
set mouseFollow 0
UpdateMouseFollow

# started while kept on by a previous run (on with our delay): restoring turns it off
set pauseNow 0
PeriodicChecks
unset mouseOrig mouseFollow
set winFfm 1
set winDelay 0
InitMouseFollow
Check "left on: checkbox on" $mouseFollow 1
set settings(mouseFocusOffAtExit) 1
Reset
RevertMouseFollow
Check "left on: off at exit" [list $ffm $delays] {0 500}
Reset
set mouseFollow 0
UpdateMouseFollow
Check "left on: unchecking turns off" [list $ffm $delays] {0 500}

# off at start: turned on then off restores off with the user's delay
unset mouseOrig mouseFollow
set winFfm 0
set winDelay 0
InitMouseFollow
Check "off with 0 delay: checkbox off" $mouseFollow 0
set mouseFollow 1
UpdateMouseFollow
Reset
set mouseFollow 0
UpdateMouseFollow
Check "off with 0 delay: back off" [list $ffm $delays] {0 0}

# reload from an older version (mouseFollow and mouseDelay set, no mouseOrig)
unset mouseOrig
set mouseFollow 1
set mouseDelay 300
InitMouseFollow
Reset
RevertMouseFollow
Check "older version: off with its delay" [list $ffm $delays] {0 300}

# Alt-Tab to one of our windows with the mouse still over a game window: paused (else focus follows mouse
# gives the game window back at the next mouse move) and our windows raised, until another window is in front
# or the mouse leaves the game windows
array set ours {g1 3 g2 4 omb 1 clip 1 overlay 2}
proc IsOurs {w} {global ours; expr {[info exists ours($w)] ? $ours($w) : 0}}
proc ::twapi::get_foreground_window {} {global fgNow; set fgNow}
proc RefreshFocusHandle {n} {}
proc LayoutMirrored {} {return 0}
set raised {}
proc RaiseOurWindows {fg} {global raised; lappend raised $fg}
set mouseOrig {1 200}
set mouseTouched 1
set mouseFollow 1
set pauseNow 0
set fgNow g1
PeriodicChecks
Reset
set fgNow omb
PeriodicChecks
Check "alt-tab to ours: paused, raised" [list $isPaused $ffm $delays $raised] {1 1 200 omb}
PeriodicChecks
Check "alt-tab to ours: raised once" $raised omb
Reset
set fgNow g1
PeriodicChecks
Check "back to the game: resumed" [list $isPaused $ffm $delays] {0 1 0}
# mouse to our window and back: the usual pause, focus follows mouse back in the game
set fgNow omb
PeriodicChecks
set pauseNow 1
PeriodicChecks
Reset
set pauseNow 0
PeriodicChecks
Check "mouse back in game: resumed" [list $isPaused $ffm $delays] {0 1 0}
# one of ours in front with the mouse on it (e.g. a click opening a window): the usual pause, not raised
set raised {}
set pauseNow 1
set fgNow clip
PeriodicChecks
set pauseNow 0
PeriodicChecks
Check "click on ours: not raised" [list $isPaused $raised] {0 {}}
# other apps and the borderless ones (overlays): not paused
foreach w {other overlay g2} {
    set fgNow $w
    PeriodicChecks
}
Check "other windows: not paused" [list $isPaused $raised] {0 {}}

# Raising our windows: keeps their order, the foreground one on top, borderless ones untouched
LoadProcs $env(OMB_TEST_APP)
proc IsOurs {w} {return 0}
proc Debug {msg} {}
update
foreach t {.ra .rb .rc} {
    toplevel $t
    update
}
toplevel .ro
wm withdraw .ro
wm overrideredirect .ro 1
wm deiconify .ro
update
raise .ro
update
RaiseOurWindows [twapi::tkpath_to_hwnd .ra]
update
set order [lsearch -all -inline -regexp [wm stackorder .] {^\.r}]
Check "raised in order, foreground on top" $order {.ro .rb .rc .ra}
foreach t {.ra .rb .rc .ro} {destroy $t}
