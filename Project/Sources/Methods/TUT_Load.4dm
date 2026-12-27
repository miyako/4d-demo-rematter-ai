//%attributes = {"invisible":true}
// Shows the tutorial step stored in the preferences. Form method On Load of Tutorial.
var $prefs : Object
var $step : Object
$prefs:=cs.PreferencesService.new().load()
Form.progress:=$prefs.values
$step:=cs.TutorialService.new().current($prefs.values)
Form.stepCount:="Step "+String($step.index)+" of "+String($step.total)
Form.stepTitle:=$step.title
Form.stepBody:=$step.body
Form.stepForm:="Works in: "+$step.form
If ($prefs.values.tutorialCompleted)
	Form.stepForm:=Form.stepForm+"   (tutorial completed; Next or Restart to go on)"
End if
