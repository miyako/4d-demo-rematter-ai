//%attributes = {"invisible":true}
// Opens the preferences dialog. It is blocking: the caller continues after Save or Cancel.
var $data : Object
$data:=New object()
DIALOG("Preferences"; $data)
// The menu can open this dialog without a form in front, so the caller reads nothing from Form here.
