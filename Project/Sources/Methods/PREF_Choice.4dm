//%attributes = {"invisible":true}
// Builds the data of an object-based drop-down: its labels and the index of the stored key.
#DECLARE($labels : Collection; $keys : Collection; $current : Text) : Object
var $index : Integer
$index:=$keys.indexOf($current)
If ($index<0)
	$index:=0
End if
return New object("values"; $labels; "index"; $index)
