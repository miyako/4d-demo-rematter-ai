//%attributes = {"invisible":true}
// Moves the tutorial by one step (negative = back) and stores the new position.
#DECLARE($delta : Integer)
var $tutorial : cs.TutorialService
var $values : Object
var $result : Object
$tutorial:=cs.TutorialService.new()
$values:=$tutorial.move(Form.progress; $delta)
$result:=cs.PreferencesService.new().save($values)
If ($result.success)
	TUT_Load
Else
	Form.stepForm:=$result.error
End if
