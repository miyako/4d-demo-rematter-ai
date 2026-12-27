//%attributes = {"invisible":true}
// Starts the tutorial again from step 1 (replay).
var $values : Object
var $result : Object
$values:=cs.TutorialService.new().restart(Form.progress)
$result:=cs.PreferencesService.new().save($values)
If ($result.success)
	TUT_Load
Else
	Form.stepForm:=$result.error
End if
