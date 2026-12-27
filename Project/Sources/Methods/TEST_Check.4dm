//%attributes = {"invisible":true}
// Records one acceptance check. $checks is a collection owned by TEST_Run.
// A check that fails is printed to the log, so a failed run shows what broke without a debugger.
#DECLARE($checks : Collection; $name : Text; $passed : Boolean; $detail : Text)
var $entry : Object
$entry:=New object("name"; $name; "passed"; $passed; "detail"; $detail)
$checks.push($entry)
If ($passed)
	LOG EVENT(Into system standard outputs; "[PASS] "+$name+" "+$detail+Char(Line feed))
Else
	LOG EVENT(Into system standard outputs; "[FAIL] "+$name+" "+$detail+Char(Line feed))
End if
