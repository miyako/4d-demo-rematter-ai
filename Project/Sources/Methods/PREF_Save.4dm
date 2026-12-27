//%attributes = {"invisible":true}
// Validates the dialog choices and stores them. Tutorial progress is kept from the stored values.
// Called by the Save button; on success the dialog closes with OK = 1.
var $values : Object
var $result : Object
var $appearance : Collection
var $landing : Collection
var $accent : Collection
var $density : Collection
$appearance:=New collection("system"; "light"; "dark")
$landing:=New collection("workspace"; "dashboard")
$accent:=New collection("blue"; "green"; "amber")
$density:=New collection("comfortable"; "compact")
$values:=OB Copy(Form.baseValues)
$values.appearance:=$appearance[Form.appearance.index]
$values.landingPage:=$landing[Form.landing.index]
$values.accent:=$accent[Form.accent.index]
$values.density:=$density[Form.density.index]
$result:=cs.PreferencesService.new().save($values)
If ($result.success)
	Form.errorText:=""
	ACCEPT
Else
	Form.errorText:=$result.error
End if
