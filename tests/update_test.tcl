# Latest release info, compact or indented JSON (GitHub sends both)
source [file join [file dirname [info script]] lib.tcl]
LoadProcs $env(OMB_TEST_APP)

set dl https://github.com/OpenMultiBoxing/OpenMultiBoxing/releases/download/v1.2.3
set compact "{\"tag_name\":\"v1.2.3\",\"name\":\"v1.2.3: fixes\",\"assets\":\[{\"name\":\"OpenMultiBoxing-v1.2.3.tcl\",\"browser_download_url\":\"$dl/OpenMultiBoxing-v1.2.3.tcl\"},{\"name\":\"OpenMultiBoxing-v1.2.3.zip\",\"browser_download_url\":\"$dl/OpenMultiBoxing-v1.2.3.zip\"}\],\"body\":\"- one\\r\\n- two\"}"
set indented "{\n  \"tag_name\": \"v1.2.3\",\n  \"name\": \"v1.2.3: fixes\",\n  \"assets\": \[\n    {\n      \"name\": \"OpenMultiBoxing-v1.2.3.tcl\",\n      \"browser_download_url\": \"$dl/OpenMultiBoxing-v1.2.3.tcl\"\n    },\n    {\n      \"name\": \"OpenMultiBoxing-v1.2.3.zip\",\n      \"browser_download_url\": \"$dl/OpenMultiBoxing-v1.2.3.zip\"\n    }\n  \],\n  \"body\": \"- one\\r\\n- two\"\n}\n"
set expected [list $dl/OpenMultiBoxing-v1.2.3.tcl "v1.2.3: fixes" "- one\n- two"]
Check "compact" [ReleaseInfo $compact] $expected
Check "indented" [ReleaseInfo $indented] $expected
Check "no tcl" [lindex [ReleaseInfo {{"message":"API rate limit exceeded"}}] 0] ""
