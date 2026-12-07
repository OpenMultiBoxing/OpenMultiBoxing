# Our windows' positions are per profile, and end up mostly on screen
source [file join [file dirname [info script]] lib.tcl]
LoadProcs $env(OMB_TEST_APP) {set SETTINGS_*}

# moved into the work area only when less than half of it is on the monitors
set mons [list [list -extent {0 0 1920 1080} -workarea {0 0 1920 1040}] \
    [list -extent {1920 0 3840 1080} -workarea {1920 0 3840 1080}]]
Check "on screen" [OnScreenShift {100 100 500 400} $mons] {0 0}
Check "across monitors" [OnScreenShift {1800 100 2100 400} $mons] {0 0}
Check "half on each" [OnScreenShift {1700 700 2100 1100} $mons] {0 0}
Check "mostly below" [OnScreenShift {100 900 500 1300} $mons] {0 -260}
Check "mostly right" [OnScreenShift {3700 100 4100 400} $mons] {-260 0}
Check "far away" [OnScreenShift {5000 5000 5400 5300} $mons] {-1560 -4220}
Check "far left" [OnScreenShift {-900 100 -500 400} $mons] {900 0}
Check "too big" [OnScreenShift {-100 -1000 2000 50} $mons] {100 1000}

set app_dir [file normalize [file join $env(TEMP) profile_positions_test_[pid]]]
file mkdir $app_dir
set SETTINGS_FILE [file join $app_dir $SETTINGS_BASE]
set isPaused 0
set prevOL 0
proc UpdateProfilesMenu {} {}
proc Debug {msg} {}
proc AfterSettings {} {}
proc ResetAll {} {}
proc MirrorsRebuild {} {}
proc ReadSettings {path} {
    set f [open $path]
    set content [read $f]
    close $f
    return [lindex $content 3]
}
proc WriteFile {path content} {
    set f [open $path w]
    puts -nonewline $f $content
    close $f
}
proc Position {tw} {
    regexp {\+-?\d+\+-?\d+$} [wm geometry $tw] p
    return $p
}
proc Settle {} {
    update
    after 300
    update
}

set fakeMonitors [list [list -extent {0 0 2560 1440} -workarea {0 0 2560 1400}]]
WriteFile $SETTINGS_FILE "array set settings \{\n\tnumWindows\t4\n\tprofile\tDefault\n\tprofiles\t\{Default Raid\}\n\tlayoutGeometry\t300x200+100+100\n\}\n"
WriteFile [ProfileFileName Raid] "array set settings \{\n\tnumWindows\t5\n\tlayoutGeometry\t300x200+600+300\n\}\n"
array set settings {mirrors {} layoutMirrored 0 layoutFixedSpots 0}
LoadSettings
Check "default loaded" $loadedProfile Default

wm withdraw .
label .logo
toplevel .w
pack [frame .w.f -width 200 -height 100]
RememberGeometry .w layoutGeometry
Settle
Check "default position" [Position .w] +100+100
wm geometry .w +150+120
Settle

set settings(profile) Raid
LoadProfile
Settle
Check "raid position" [Position .w] +600+300
Check "default's position saved" [regexp {\+150\+120$} [dict get [ReadSettings $SETTINGS_FILE] layoutGeometry]] 1
Check "default's other settings kept" [dict get [ReadSettings $SETTINGS_FILE] numWindows] 4
Check "raid settings loaded" $settings(numWindows) 5

# a setting changed but not saved stays so, the position is saved
wm geometry .w +620+310
Settle
set settings(numWindows) 6
set settings(profile) Default
LoadProfile
Settle
Check "back to default position" [Position .w] +150+120
Check "raid's position saved" [regexp {\+620\+310$} [dict get [ReadSettings [ProfileFileName Raid]] layoutGeometry]] 1
Check "raid's unsaved setting not saved" [dict get [ReadSettings [ProfileFileName Raid]] numWindows] 5

# saved with other monitors: brought back on screen
WriteFile [ProfileFileName Raid] "array set settings \{\n\tlayoutGeometry\t300x200+5000+3000\n\}\n"
set settings(profile) Raid
LoadProfile
Settle
lassign [twapi::get_window_coordinates [list [wm frame .w] HWND]] l t r b
Check "on screen right" [expr {$r <= 2560 && $l >= 0}] 1
Check "on screen bottom" [expr {$b <= 1400 && $t >= 0}] 1

# a window opened later goes where it was in this profile
destroy .w
set settings(hotkeysGeometry) 300x200+400+500
set settings(profile) Default
LoadProfile
Check "closed window's position saved" [dict get [ReadSettings [ProfileFileName Raid]] hotkeysGeometry] 300x200+400+500

# same profile reloaded: no move
toplevel .w
RememberGeometry .w layoutGeometry
Settle
wm geometry .w +170+130
Settle
LoadProfile
Settle
Check "same profile stays" [Position .w] +170+130

destroy .w
destroy .logo
unset fakeMonitors
file delete -force $app_dir
