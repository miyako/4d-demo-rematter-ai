// Client for the public Open-Meteo forecast API (https://open-meteo.com, no API key).
// The request uses the built-in 4D HTTP client. Every failure is returned to the caller with a
// message; nothing is substituted or invented. Responses are parsed and validated before use.
property baseURL : Text

Class constructor()
	This.baseURL:="https://api.open-meteo.com/v1/forecast"

Function forecastURL($latitude : Real; $longitude : Real) : Text
	var $query : Text
	$query:="latitude="+String($latitude; "#0.0000")+"&longitude="+String($longitude; "#0.0000")
	$query:=$query+"&daily=precipitation_sum,temperature_2m_max&timezone=auto&forecast_days=7"
	return This.baseURL+"?"+$query

// Fetches the next seven days for one location.
// Returns {success, error, summary, sourceURL, httpStatus}.
Function forecast($latitude : Real; $longitude : Real) : Object
	var $url : Text
	var $result : Object
	var $request : 4D.HTTPRequest
	var $status : Integer
	var $body : Text

	$url:=This.forecastURL($latitude; $longitude)
	$result:=New object("success"; False; "error"; ""; "summary"; New object(); "sourceURL"; $url; "httpStatus"; 0)

	Try
		$request:=4D.HTTPRequest.new($url; New object("method"; "GET"; "timeout"; 15; "dataType"; "text"))
		$request.wait()
		$status:=Num($request.response.status)
		$result.httpStatus:=$status
		If ($status=200)
			$body:=String($request.response.body)
			$result:=This.parse($body)
			$result.sourceURL:=$url
			$result.httpStatus:=$status
		Else
			If ($status=0)
				$result.error:="No response from Open-Meteo. Check the network connection and try again."
			Else
				$result.error:="Open-Meteo answered with HTTP "+String($status)+"; no forecast was stored."
			End if
		End if
	Catch
		$result.error:="The Open-Meteo request failed unexpectedly."
	End try
	return $result

// Parses a forecast body and computes the figures the Dashboard shows.
// Pure function: tests call it with a stored response, no network needed.
// Returns {success, error, summary} with summary = {days, dryDays, totalPrecipitationMm,
// maxTemperatureC, firstDate, lastDate, timezone}. "Dry" means less than 1 mm of precipitation.
Function parse($text : Text) : Object
	var $result : Object
	var $body : Object
	var $daily : Object
	var $dates : Collection
	var $precipitation : Collection
	var $temperatures : Collection
	var $i : Integer
	var $dry : Integer
	var $total : Real
	var $maxTemp : Real
	var $summary : Object

	$result:=New object("success"; False; "error"; ""; "summary"; New object())
	// JSON Parse raises an error on malformed text, so it is caught and reported as a result.
	Try
		$body:=JSON Parse($text)
	Catch
		$body:=Null
	End try
	If ($body=Null)
		$result.error:="The Open-Meteo response is not valid JSON."
		return $result
	End if
	$daily:=$body.daily
	If ($daily=Null)
		$result.error:="The Open-Meteo response has no daily block."
		return $result
	End if
	$dates:=$daily.time
	$precipitation:=$daily.precipitation_sum
	$temperatures:=$daily.temperature_2m_max
	If (($dates=Null) || ($precipitation=Null) || ($temperatures=Null))
		$result.error:="The Open-Meteo response is missing a daily series."
		return $result
	End if
	If (($dates.length=0) || ($dates.length#$precipitation.length) || ($dates.length#$temperatures.length))
		$result.error:="The Open-Meteo daily series do not have the same length."
		return $result
	End if

	$dry:=0
	$total:=0
	$maxTemp:=-273
	For ($i; 0; $dates.length-1)
		If (Value type($precipitation[$i])#Is real)
			$result.error:="A precipitation value is not a number."
			return $result
		End if
		If (Value type($temperatures[$i])#Is real)
			$result.error:="A temperature value is not a number."
			return $result
		End if
		$total:=$total+Num($precipitation[$i])
		If (Num($precipitation[$i])<1)
			$dry:=$dry+1
		End if
		If (Num($temperatures[$i])>$maxTemp)
			$maxTemp:=Num($temperatures[$i])
		End if
	End for

	$summary:=New object()
	$summary.days:=$dates.length
	$summary.dryDays:=$dry
	$summary.totalPrecipitationMm:=Round($total; 1)
	$summary.maxTemperatureC:=Round($maxTemp; 1)
	$summary.firstDate:=This._dayText($dates[0])
	$summary.lastDate:=This._dayText($dates[$dates.length-1])
	$summary.timezone:=String($body.timezone)
	$result.summary:=$summary
	$result.success:=True
	return $result

// Dates arrive as ISO text; JSON Parse may already turn them into 4D dates. Both are shown as YYYY-MM-DD.
Function _dayText($value : Variant) : Text
	var $text : Text
	If (Value type($value)=Is date)
		$text:=String($value; ISO date)
	Else
		$text:=String($value)
	End if
	// Keep only the calendar day: JSON Parse may attach a time part to the value.
	If (Position("T"; $text)>0)
		$text:=Substring($text; 1; Position("T"; $text)-1)
	End if
	return $text
