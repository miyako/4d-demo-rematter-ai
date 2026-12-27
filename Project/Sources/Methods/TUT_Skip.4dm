//%attributes = {"invisible":true}
// Marks the tutorial as skipped. Business records are not touched.
var $values : Object
var $result : Object
$values:=cs.TutorialService.new().skip(Form.progress)
$result:=cs.PreferencesService.new().save($values)
If ($result.success)
	TUT_Load
Else
	Form.stepForm:=$result.error
End if
