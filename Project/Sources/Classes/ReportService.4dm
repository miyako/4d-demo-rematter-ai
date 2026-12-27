// Operational totals computed from the persisted lots and reservations.
// The Dashboard and the summary PDF both call summary(), so the figures on screen and on paper
// are the same. Nothing here is stored: every value is derived when it is requested.
Class constructor()

Function summary() : Object
	var $lot : 4D.Entity
	var $reservation : 4D.Entity
	var $materials : Object
	var $projects : Object
	var $result : Object
	var $tonnesTotal : Real
	var $tonnesAvailable : Real
	var $co2 : Real
	var $code : Text
	var $entry : Object
	var $statusCounts : Object

	$tonnesTotal:=0
	$tonnesAvailable:=0
	$co2:=0
	$materials:=New object()
	$projects:=New object()
	$statusCounts:=New object()

	For each ($lot; ds.Lot.all())
		$tonnesTotal:=$tonnesTotal+Num($lot.quantityTonnes)
		$tonnesAvailable:=$tonnesAvailable+$lot.availableTonnes
		$co2:=$co2+$lot.co2AvoidedKg

		$code:=$lot.material.code
		If ($materials[$code]=Null)
			$materials[$code]:=New object("name"; $lot.material.name; "lots"; 0; "tonnes"; 0; "available"; 0; "co2AvoidedKg"; 0)
		End if
		$entry:=$materials[$code]
		$entry.lots:=$entry.lots+1
		$entry.tonnes:=$entry.tonnes+Num($lot.quantityTonnes)
		$entry.available:=$entry.available+$lot.availableTonnes
		$entry.co2AvoidedKg:=$entry.co2AvoidedKg+$lot.co2AvoidedKg

		$code:=$lot.project.code
		If ($projects[$code]=Null)
			$projects[$code]:=New object("name"; $lot.project.name; "city"; $lot.project.siteCity; "lots"; 0; "tonnes"; 0; "co2AvoidedKg"; 0)
		End if
		$entry:=$projects[$code]
		$entry.lots:=$entry.lots+1
		$entry.tonnes:=$entry.tonnes+Num($lot.quantityTonnes)
		$entry.co2AvoidedKg:=$entry.co2AvoidedKg+$lot.co2AvoidedKg

		$code:=$lot.status
		If ($statusCounts[$code]=Null)
			$statusCounts[$code]:=0
		End if
		$statusCounts[$code]:=$statusCounts[$code]+1
	End for each

	var $tonnesReserved : Real
	var $tonnesDispatched : Real
	$tonnesReserved:=0
	$tonnesDispatched:=0
	For each ($reservation; ds.Reservation.query("status = :1"; "Reserved"))
		$tonnesReserved:=$tonnesReserved+Num($reservation.quantityTonnes)
	End for each
	For each ($reservation; ds.Reservation.query("status = :1"; "Dispatched"))
		$tonnesDispatched:=$tonnesDispatched+Num($reservation.quantityTonnes)
	End for each

	$result:=New object()
	$result.lotCount:=ds.Lot.all().length
	$result.reservationCount:=ds.Reservation.all().length
	$result.tonnesTotal:=Round($tonnesTotal; 3)
	$result.tonnesReserved:=Round($tonnesReserved; 3)
	$result.tonnesDispatched:=Round($tonnesDispatched; 3)
	$result.tonnesAvailable:=Round($tonnesAvailable; 3)
	$result.co2AvoidedKg:=Round($co2; 1)
	$result.statusCounts:=$statusCounts
	$result.materials:=This._rows($materials)
	$result.projects:=This._rows($projects)
	return $result

// Turns a keyed object of totals into a collection sorted by key, for list boxes and reports.
Function _rows($keyed : Object) : Collection
	var $rows : Collection
	var $key : Text
	$rows:=New collection()
	For each ($key; $keyed)
		$keyed[$key].code:=$key
		$rows.push($keyed[$key])
	End for each
	return $rows.orderBy("code asc")
