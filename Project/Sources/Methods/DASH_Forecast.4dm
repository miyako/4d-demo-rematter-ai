//%attributes = {"invisible":true}
// Fetches the forecast for the selected project through the public Open-Meteo API and stores the result
// with its provenance. A failed call is stored and reported; the last good forecast stays visible.
var $result : Object
If (Form.currentProject=Null)
	Form.statusMessage:="Select a project first."
	return
End if
$result:=cs.WeatherService.new().refresh(Form.currentProject.id)
If ($result.success)
	Form.statusMessage:="Forecast stored for "+Form.currentProject.code+" (retrieved "+$result.retrievedAt+")."
Else
	Form.statusMessage:="Forecast not updated for "+Form.currentProject.code+": "+$result.error
End if
DASH_Refresh
