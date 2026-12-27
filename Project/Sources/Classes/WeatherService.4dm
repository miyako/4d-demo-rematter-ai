// Stores each forecast request with its provenance (provider, URL, retrieval time, status), so a
// figure on screen can always be traced back to the call that produced it.
// The external call runs outside any database transaction; only the snapshot write is saved.
property baseURL : Text

Class constructor()
	This.baseURL:=""

Function refresh($projectID : Integer) : Object
	var $result : Object
	var $project : 4D.Entity
	var $response : Object
	var $snapshot : 4D.Entity
	var $now : Text
	var $status : Object
	var $client : cs.OpenMeteoClient

	$result:=New object("success"; False; "error"; ""; "summary"; New object(); "retrievedAt"; "")
	$project:=ds.Project.get($projectID)
	If ($project=Null)
		$result.error:="The project no longer exists."
		return $result
	End if

	$now:=App_Stamp
	$client:=cs.OpenMeteoClient.new()
	If (This.baseURL#"")
		$client.baseURL:=This.baseURL
	End if
	$response:=$client.forecast(Num($project.latitude); Num($project.longitude))

	$snapshot:=ds.ExternalSnapshot.new()
	$snapshot.provider:="Open-Meteo"
	$snapshot.subjectKey:="project:"+$project.code
	$snapshot.retrievedAt:=$now
	$snapshot.sourceURL:=String($response.sourceURL)
	If ($response.success)
		$snapshot.status:="ok"
		$snapshot.summaryJSON:=JSON Stringify($response.summary)
		$snapshot.errorMessage:=""
	Else
		$snapshot.status:="error"
		$snapshot.summaryJSON:=""
		$snapshot.errorMessage:=String($response.error)
	End if
	$status:=$snapshot.save()
	If (Not($status.success))
		$result.error:="The forecast was received but could not be stored."
		return $result
	End if

	If ($response.success)
		$project.weatherCheckedAt:=$now
		$status:=$project.save()
		If (Not($status.success))
			$result.error:="The forecast was stored, but the project could not be updated."
			return $result
		End if
	End if

	$result.success:=$response.success
	$result.error:=String($response.error)
	$result.summary:=$response.summary
	$result.retrievedAt:=$now
	return $result

// The most recent successful forecast snapshot for a project, or Null when none exists.
Function latest($projectID : Integer) : 4D.Entity
	var $project : 4D.Entity
	$project:=ds.Project.get($projectID)
	If ($project=Null)
		return Null
	End if
	return ds.ExternalSnapshot.query("subjectKey = :1 and status = :2"; "project:"+$project.code; "ok").orderBy("retrievedAt desc").first()
