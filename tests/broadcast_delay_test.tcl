# Broadcast delay: the focused window's keys aren't delayed (Ctrl held through a Ctrl-~ swap
# must go up there before the next real key, else M is Ctrl-M), the other windows' are
source [file join [file dirname [info script]] lib.tcl]
LoadProcs $env(OMB_TEST_APP)
array set rrSentDown {}
array set rrPendingMods {}
array set sentDown {}
array set bcPending {}
array set bcLastT {}
array set bcLag {}
set bcToken 0
array set hotkeyCombo {}
array set broadcastMap {}
array set rotDown {}
array set excludedKeyCode {}
set rotateCode {}
set rrExcludes {}

proc Debug {msg} {}
array set held {}
proc twapi::GetAsyncKeyState {code} {global held; expr {[info exists held($code)] ? 0x8000 : 0}}
proc SendToClients {data} {}
proc RefreshFocusHandle {n} {}
set focused 1
proc FocusIn {} {global focused; return $focused}
set posted {}
proc PostKeyMessage {i code up} {global posted; lappend posted [list $i $code $up]}

array set settings {rrInterval 1000000 rrDeferModifiers 1 rrExcludeWindowsOn 0 rrExcludeWindows {}
    broadcastDelay 100 broadcastDelayModifiersFlush 0}
foreach i {1 2 3} {
    set slot2handle($i) w$i
    set slot2focus($i) f$i
}
ResetIgnoredKeys {}
set rrLastFocus 1
set rrLastCode [GetKeyboardState]
proc Step {} {RRCheck; global rrTaskId; after cancel $rrTaskId}
proc Wait {ms} {after $ms {set ::waited 1}; vwait ::waited}

set LCTRL 162
# a key broadcast to 2 and 3, delayed, then Ctrl-~ swaps to 2 while 2's posts are still pending
set held(27) 1
Step
unset held(27)
Step
set held($LCTRL) 1
Step
Check "esc delayed" $posted {}
set focused 2
Step
Check "swap: 2's pending esc first, then ctrl down, now" $posted [list {2 27 0} {2 27 1} [list 2 $LCTRL 0]]
set posted {}
unset held($LCTRL)
Step
Check "ctrl up to the focused window not delayed" $posted [list [list 2 $LCTRL 1]]
Wait 400
Check "3's esc still delayed" $posted [list [list 2 $LCTRL 1] {3 27 0} {3 27 1}]
Check "nothing left" [list [array size bcPending] [array size sentDown]] {0 0}

# Toggle: the sign flips (value kept), pending keys go out at once when turning it off
proc SaveSettings {} {}
set rrOn 0
set posted {}
set focused 1
set held(27) 1
Step
Check "esc down delayed" $posted {}
BroadcastDelayToggle
Check "toggle off: negative" $settings(broadcastDelay) -100
Check "toggle off: pending downs sent" [lsort $posted] [list {2 27 0} {3 27 0}]
set posted {}
unset held(27)
Step
Check "esc up right away" [lsort $posted] [list {2 27 1} {3 27 1}]
BroadcastDelayToggle
Check "toggle on: value back" $settings(broadcastDelay) 100
set settings(broadcastDelay) 0
BroadcastDelayToggle
Check "toggle on without a value: 250 ms" $settings(broadcastDelay) 250
set settings(broadcastDelay) 100

# Mouse broadcast clicks: delayed per window too, posted at the window's spot, no cursor move
array set settings {numWindows 3 mouseBroadcastUsePostMessage 1 mouseBroadcastDelay 0 layoutMirrored 0
    layoutStacked 0 1,size {1000 500} 2,size {200 100} 3,size {400 200}
    1,posXY {0 0} 2,posXY {1000 0} 3,posXY {1000 100}}
foreach i {1 2 3} {
    set slot2position($i) $i
}
set clicks {}
proc twapi::PostMessage {w msg wp lp} {global clicks; lappend clicks [list $w [format 0x%04X $msg] $wp $lp]}
set moved 0
proc twapi::move_mouse {x y} {incr ::moved}
BroadcastClick 1 0.5 0.5 left {10 10}
Check "click delayed" [list $clicks $moved] {{} 0}
Wait 400
set l2 [expr {(50<<16)+100}]
set l3 [expr {(100<<16)+200}]
Check "2's click" [lsearch -all -inline -index 0 $clicks w2] [list "w2 0x0200 0 $l2" "w2 0x0201 1 $l2" "w2 0x0202 0 $l2"]
Check "3's click" [lsearch -all -inline -index 0 $clicks w3] [list "w3 0x0200 0 $l3" "w3 0x0201 1 $l3" "w3 0x0202 0 $l3"]
set clicks {}
BroadcastClick 2 0.5 0.5 right {10 10}
set settings(broadcastDelay) -100
BroadcastClick 1 0.5 0.5 left {10 10}
Check "no delay: cursor clicks, then back" $moved 3
Wait 400
Check "delayed right click still sent after the toggle" [lrange [lsearch -all -inline -index 0 $clicks w3] end-2 end] \
    [list "w3 0x0200 0 $l3" "w3 0x0204 2 $l3" "w3 0x0205 0 $l3"]
