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
