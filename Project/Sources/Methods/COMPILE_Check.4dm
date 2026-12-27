//%attributes = {"invisible":true}
// Acceptance gate 1: compiles the whole project for both targets and writes compile.json next to
// the Project folder (/PACKAGE is the folder that contains Project/). Run it on a scratch copy:
//   tool4d --project <copy>/Project/ReMatter.4DProject --startup-method=COMPILE_Check --dataless --skip-onstartup
MESSAGES OFF
var $result : Object
$result:=Compile project(New object("targets"; New collection("arm64_macOS_lib"; "x86_64_generic")))
File("/PACKAGE/compile.json").setText(JSON Stringify($result; *))
QUIT 4D
