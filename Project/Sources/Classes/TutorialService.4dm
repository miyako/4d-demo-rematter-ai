// The guided walkthrough. It explains the workspace through the acceptance scenario and uses the
// real records of the demonstration data. It never writes business data by itself: each step only
// tells the operator what to click. Progress lives in the preferences (tutorialStep,
// tutorialCompleted), so skipping, resuming and replaying never change a lot, reservation or passport.
Class constructor()

// The walkthrough steps, in order. Each step names the form the operator should have open.
Function steps() : Collection
	var $steps : Collection
	var $step : Object
	$steps:=New collection()

	$step:=New object()
	$step.title:="1. Read the workspace"
	$step.form:="Workspace"
	$step.body:="Each row is a recovered lot with its project, material, grade and free tonnage. The free tonnage already subtracts reservations. Select LOT-2026-0113 (2.4 t of reclaimed oak flooring, grade A)."
	$steps.push($step)

	$step:=New object()
	$step.title:="2. Reserve part of a lot"
	$step.form:="Reservation"
	$step.body:="Choose Reserve, pick a buyer and enter 1.0 t. The dialog shows the free tonnage before you confirm. After saving, LOT-2026-0113 shows 1.4 t free and one new reservation appears in the lower list."
	$steps.push($step)

	$step:=New object()
	$step.title:="3. See the limit at work"
	$step.form:="Reservation"
	$step.body:="Reserve again on the same lot and enter 3.0 t. The request is refused and the message gives the free tonnage. Nothing is written: no reservation, no audit row."
	$steps.push($step)

	$step:=New object()
	$step.title:="4. Issue a material passport"
	$step.form:="Workspace"
	$step.body:="Select the dispatched reservation RSV-2026-00002 and choose Issue passport. The passport records the lot, grade, project, buyer and emission-factor version as they were on the day of issue. Issuing again returns the same passport number."
	$steps.push($step)

	$step:=New object()
	$step.title:="5. Read the dashboard"
	$step.form:="Dashboard"
	$step.body:="The dashboard totals come from the records you just changed. Refresh the forecast for a project to call the public Open-Meteo API. If the network is unavailable, the last stored forecast stays and the error is shown."
	$steps.push($step)

	$step:=New object()
	$step.title:="6. Finish"
	$step.form:="Workspace"
	$step.body:="You can replay this walkthrough from the Help menu. The walkthrough itself never changes business records."
	$steps.push($step)
	return $steps

Function count() : Integer
	return This.steps().length

// Returns the step for the stored position, clamped to the valid range.
Function current($values : Object) : Object
	var $steps : Collection
	var $index : Integer
	var $step : Object
	$steps:=This.steps()
	$index:=Num($values.tutorialStep)
	If ($index<1)
		$index:=1
	End if
	If ($index>$steps.length)
		$index:=$steps.length
	End if
	$step:=OB Copy($steps[$index-1])
	$step.index:=$index
	$step.total:=$steps.length
	return $step

// Moves the position forward or back. Returns the updated preference values.
Function move($values : Object; $delta : Integer) : Object
	var $updated : Object
	var $index : Integer
	$updated:=OB Copy($values)
	$index:=Num($updated.tutorialStep)+$delta
	If ($index<1)
		$index:=1
	End if
	If ($index>This.count())
		$index:=This.count()
		$updated.tutorialCompleted:=True
	End if
	$updated.tutorialStep:=$index
	return $updated

Function skip($values : Object) : Object
	var $updated : Object
	$updated:=OB Copy($values)
	$updated.tutorialCompleted:=True
	return $updated

Function restart($values : Object) : Object
	var $updated : Object
	$updated:=OB Copy($values)
	$updated.tutorialStep:=1
	$updated.tutorialCompleted:=False
	return $updated
