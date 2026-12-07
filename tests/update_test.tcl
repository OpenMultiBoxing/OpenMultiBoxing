# Latest release info, compact or indented JSON (GitHub sends both)
source [file join [file dirname [info script]] lib.tcl]
LoadProcs $env(OMB_TEST_APP)

if {[string match *WowOpenBox* $env(OMB_TEST_APP)]} {
    set dl https://github.com/WowOpenBox/WowOpenBox/releases/download/v1.2.3
    set script WowOpenBox-v1.2.3.tkapp
} else {
    set dl https://github.com/OpenMultiBoxing/OpenMultiBoxing/releases/download/v1.2.3
    set script OpenMultiBoxing-v1.2.3.tcl
}
set compact "{\"tag_name\":\"v1.2.3\",\"name\":\"v1.2.3: fixes\",\"assets\":\[{\"name\":\"$script\",\"browser_download_url\":\"$dl/$script\"},{\"name\":\"app-v1.2.3.zip\",\"browser_download_url\":\"$dl/app-v1.2.3.zip\"}\],\"body\":\"- one\\r\\n- two\"}"
set indented "{\n  \"tag_name\": \"v1.2.3\",\n  \"name\": \"v1.2.3: fixes\",\n  \"assets\": \[\n    {\n      \"name\": \"$script\",\n      \"browser_download_url\": \"$dl/$script\"\n    },\n    {\n      \"name\": \"app-v1.2.3.zip\",\n      \"browser_download_url\": \"$dl/app-v1.2.3.zip\"\n    }\n  \],\n  \"body\": \"- one\\r\\n- two\"\n}\n"
set expected [list $dl/$script "v1.2.3: fixes" "- one\n- two"]
Check "compact" [ReleaseInfo $compact] $expected
Check "indented" [ReleaseInfo $indented] $expected
Check "no update" [lindex [ReleaseInfo {{"message":"API rate limit exceeded"}}] 0] ""
