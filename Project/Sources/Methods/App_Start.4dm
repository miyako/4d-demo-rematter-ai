//%attributes = {"invisible":true}
// Application start. Called from the database On Startup method, and by hand for a manual launch.
// Seeds the demonstration data only when it is missing, reads the preferences, and opens the landing window.
// Failures are passed to the window as text; nothing is hidden and no fake data is shown.
var $seed : Object
var $prefs : Object
var $data : Object
var $form : Text
var $window : Integer
$seed:=cs.SeedService.new().ensure()
$prefs:=cs.PreferencesService.new().load()
$data:=New object("seedError"; $seed.error; "startupWarning"; $prefs.warning)
If ($prefs.values.landingPage="dashboard")
	$form:="Dashboard"
Else
	$form:="Workspace"
End if
$window:=Open form window($form; Plain form window)
SET WINDOW RECT(60; 60; 1300; 820)
DIALOG($form; $data; *)
