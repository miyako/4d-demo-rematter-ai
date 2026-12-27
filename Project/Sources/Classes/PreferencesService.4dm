// User preferences (appearance, default landing page, accent, density, tutorial progress).
// They are stored in a JSON file outside the business database, so changing them never touches
// business data or printed documents.
property folder : 4D.Folder
property file : 4D.File

Class constructor($folder : 4D.Folder)
	If ($folder=Null)
		This.folder:=Folder(fk user preferences folder).folder("ReMatter")
	Else
		This.folder:=$folder
	End if
	This.file:=This.folder.file("preferences.json")

Function defaults() : Object
	var $values : Object
	$values:=New object()
	$values.appearance:="system"
	$values.landingPage:="workspace"
	$values.accent:="blue"
	$values.density:="comfortable"
	$values.tutorialStep:=1
	$values.tutorialCompleted:=False
	return $values

// Returns {values, warning}. A missing file gives the defaults silently; an unreadable file gives
// the defaults plus a warning the UI must show, so a damaged file is never hidden.
Function load() : Object
	var $result : Object
	var $stored : Object
	var $defaults : Object
	var $key : Text
	$defaults:=This.defaults()
	$result:=New object("values"; $defaults; "warning"; "")
	If (Not(This.file.exists))
		return $result
	End if
	Try
		$stored:=JSON Parse(This.file.getText())
	Catch
		$stored:=Null
	End try
	If ($stored=Null)
		$result.warning:="The preferences file could not be read, so the defaults are in use."
		return $result
	End if
	For each ($key; $defaults)
		If ($stored[$key]#Null)
			$defaults[$key]:=$stored[$key]
		End if
	End for each
	$result.values:=$defaults
	return $result

// Validates and writes the preferences. Returns {success, error}.
Function save($values : Object) : Object
	var $result : Object
	$result:=New object("success"; False; "error"; "")
	If (Not(This._allowed("appearance"; $values.appearance; "system"; "light"; "dark")))
		$result.error:="Appearance must be System, Light or Dark."
		return $result
	End if
	If (Not(This._allowed("landingPage"; $values.landingPage; "workspace"; "dashboard")))
		$result.error:="The default landing page must be Workspace or Dashboard."
		return $result
	End if
	If (Not(This._allowed("accent"; $values.accent; "blue"; "green"; "amber")))
		$result.error:="The accent colour must be Blue, Green or Amber."
		return $result
	End if
	If (Not(This._allowed("density"; $values.density; "comfortable"; "compact")))
		$result.error:="Density must be Comfortable or Compact."
		return $result
	End if
	Try
		This.folder.create()
		This.file.setText(JSON Stringify($values; *))
		$result.success:=True
	Catch
		$result.error:="The preferences could not be written to "+This.file.path+"."
	End try
	return $result

Function _allowed($key : Text; $value : Text; $a : Text; $b : Text; $c : Text) : Boolean
	return (($value=$a) || ($value=$b) || ($value=$c))
