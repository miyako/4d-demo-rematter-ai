//%attributes = {"invisible":true}
// Acceptance gate 4: one real request to the public Open-Meteo API for a seeded project. The forecast is stored
// with its provenance (URL, retrieval time, status). The result is written to /PACKAGE/output/weather-live.json.
// Network failure is reported as a failed gate, not as a pass.
MESSAGES OFF
var $project : 4D.Entity
var $result : Object
var $latest : 4D.Entity
var $report : Object
cs.SeedService.new().ensure()
$project:=ds.Project.query("code = :1"; "DEM-2026-014").first()
LOG EVENT(Into system standard outputs; "WEATHER_URL "+cs.OpenMeteoClient.new().forecastURL($project.latitude; $project.longitude)+Char(Line feed))
$result:=cs.WeatherService.new().refresh($project.ID)
$latest:=cs.WeatherService.new().latest($project.ID)
$report:=New object("success"; $result.success; "error"; $result.error; "retrievedAt"; $result.retrievedAt; "summary"; $result.summary; "storedStatus"; ($latest#Null) ? "" : "none")
If ($latest#Null)
	$report.storedStatus:=$latest.status
	$report.storedSource:=$latest.sourceURL
	$report.storedRetrievedAt:=$latest.retrievedAt
End if
Folder(fk database folder).folder("output").create()
File("/PACKAGE/output/weather-live.json").setText(JSON Stringify($report; *))
If ($result.success && ($latest#Null))
	LOG EVENT(Into system standard outputs; "WEATHER_OK retrieved="+$result.retrievedAt+" days="+String($result.summary.days)+" dry="+String($result.summary.dryDays)+Char(Line feed))
Else
	LOG EVENT(Into system standard outputs; "WEATHER_FAILED "+$result.error+Char(Line feed))
End if
QUIT 4D
