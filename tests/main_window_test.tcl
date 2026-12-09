# Main window rebuild after an update
source [file join [file dirname [info script]] lib.tcl]
LoadProcs $env(OMB_TEST_APP)

# like UISetup's Rotate row: .rotb is a child of . packed in a gridded frame
grid [ttk::label .logo]
frame .rot
ttk::button .rotb
pack .rotb -in .rot
grid .rot
menu .mbar
. configure -menu .mbar
toplevel .o1
toplevel .mirror1
update idletasks
MainWindowClear
Check "only toplevels left" [lsort [winfo children .]] {.mirror1 .o1}
Check "no menu bar" [. cget -menu] ""
# recreating them works
frame .rot
ttk::button .rotb
pack .rotb -in .rot
Check "recreated" [winfo exists .rotb] 1
