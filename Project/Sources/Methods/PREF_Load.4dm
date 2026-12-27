//%attributes = {"invisible":true}
// Fills the preferences dialog from the stored values. Form method On Load of Preferences.
var $prefs : Object
$prefs:=cs.PreferencesService.new().load()
Form.baseValues:=$prefs.values
Form.appearance:=PREF_Choice(New collection("System"; "Light"; "Dark"); New collection("system"; "light"; "dark"); $prefs.values.appearance)
Form.landing:=PREF_Choice(New collection("Workspace"; "Dashboard"); New collection("workspace"; "dashboard"); $prefs.values.landingPage)
Form.accent:=PREF_Choice(New collection("Blue"; "Green"; "Amber"); New collection("blue"; "green"; "amber"); $prefs.values.accent)
Form.density:=PREF_Choice(New collection("Comfortable"; "Compact"); New collection("comfortable"; "compact"); $prefs.values.density)
Form.errorText:=$prefs.warning
