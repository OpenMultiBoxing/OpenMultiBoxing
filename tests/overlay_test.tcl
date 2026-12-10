# The X/Y of the overlay config move the indicators on window 1's overlay, RR/broadcast on or not
source [file join [file dirname [info script]] lib.tcl]
LoadProcs $env(OMB_TEST_APP)

proc SaveSettings {} {global saved; incr saved}
set saved 0
toplevel .o1
ttk::label .o1.rr -text "x"
place .o1.rr -in .o1 -relx 0.5 -rely 0.7 -anchor c
array set settings {rrIndicator,x 0.2 rrIndicator,y 0.9}
OverlayIndicatorPlace
array set pi [place info .o1.rr]
Check "moved" [list $pi(-relx) $pi(-rely) $saved] {0.2 0.9 1}

set settings(rrIndicator,x) "abc"
OverlayIndicatorPlace
array set pi [place info .o1.rr]
Check "invalid value ignored, not saved" [list $pi(-relx) $pi(-rely) $saved] {0.2 0.9 1}
destroy .o1

# The overlay numbers follow the positions, also when a lost window was involved
proc Debug {msg} {}
proc Update {wh x y w h top} {return 0}
proc MirrorsRefreshAll {} {}
proc UpdateHandles {} {}
proc UpdateForegroundMode {} {}
proc RegisterPerWindowHotkey {args} {}
proc FindFocusHandle {args} {}
proc LayoutMirrored {} {return 0}
listbox .lbw
ttk::button .b2
array set settings {numWindows 3 layoutFixedSpots 0 layoutStacked 0 overlayClickable 1 showOverlay 1}
for {set i 1} {$i <= 3} {incr i} {
    set settings($i,posXY) [list [expr {$i*10}] 0]
    set settings($i,size) {10 10}
    toplevel .o$i
    ttk::label .o$i.l
    ttk::label .o$i.rr
}
array set slot2handle {1 w1 2 w2 3 w3}
array set slot2position {1 1 2 2 3 3}
set maxNumW 4
set pos "0 0"
set windowSize "10 10"
set stayOnTop 0
proc Labels {} {
    list [.o1.l cget -text] [.o2.l cget -text] [.o3.l cget -text]
}
SetAsMainInt 3
Check "3 main" [Labels] {3 2 1}
WindowLost 1
SetAsMainInt 2
Check "2 main, lost 1 in its area" [Labels] {2 1 3}
set nextWindow 1
PostCapture w1 "OMB 1"
Check "1 recaptured in its own area" [Labels] {1 2 3}
Check "click on 2's number" [bind .o2.l <ButtonPress>] {SetAsMain 2}
