//%attributes = {"invisible":true}
// Recomputes every figure on the dashboard from the records and the latest stored forecasts.
var $summary : Object
var $kpi : Object
var $list : Collection
var $row : Object
var $project : 4D.Entity
var $forecast : 4D.Entity
var $figures : Object
var $m : Object
$summary:=cs.ReportService.new().summary()
$kpi:=New object()
$kpi.lots:=String($summary.lotCount)
$kpi.stock:=String($summary.tonnesTotal; "###,##0.0")+" t"
$kpi.reserved:=String($summary.tonnesReserved; "###,##0.0")+" t"
$kpi.dispatched:=String($summary.tonnesDispatched; "###,##0.0")+" t"
$kpi.free:=String($summary.tonnesAvailable; "###,##0.0")+" t"
$kpi.co2:=String($summary.co2AvoidedKg/1000; "###,##0.0")+" t CO2e"
Form.kpi:=$kpi

$list:=New collection()
For each ($m; $summary.materials)
	$m.tonnesLabel:=String($m.tonnes; "###,##0.000")+" t"
	$m.freeLabel:=String($m.available; "###,##0.000")+" t"
	$m.co2Label:=String($m.co2AvoidedKg; "###,##0")+" kg CO2e"
	$list.push($m)
End for each
Form.materials:=$list

$list:=New collection()
For each ($project; ds.Project.all().orderBy("code asc"))
	$row:=New object("id"; $project.ID; "code"; $project.code; "name"; $project.name; "city"; $project.siteCity; "status"; $project.status; "lots"; $project.lots.length)
	$forecast:=cs.WeatherService.new().latest($project.ID)
	If ($forecast=Null)
		$row.forecast:="No forecast stored yet"
	Else
		$figures:=JSON Parse($forecast.summaryJSON)
		$row.forecast:=$forecast.retrievedAt+": "+String($figures.dryDays)+" dry of "+String($figures.days)+" days, "+String($figures.totalPrecipitationMm)+" mm, max "+String($figures.maxTemperatureC)+" °C"
	End if
	$list.push($row)
End for each
Form.projects:=$list

// Keep the selection on the same project after the list is rebuilt.
var $selectedID : Integer
var $found : Object
If (Form.currentProject#Null)
	$selectedID:=Form.currentProject.id
	For each ($found; Form.projects)
		If ($found.id=$selectedID)
			Form.currentProject:=$found
		End if
	End for each
End if
If (Form.currentProject=Null)
	Form.forecastLine:="Select a project to see or refresh its forecast. Forecasts are fetched from the public Open-Meteo API."
Else
	Form.forecastLine:=Form.currentProject.code+" · "+Form.currentProject.forecast
End if
