Class extends Entity

// Computed attributes of the Lot dataclass, read by the Workspace list box and by ReportService.
// They run once per displayed row, so each one reads only this lot's reservations and stored
// attributes, and every relation is checked for Null before it is used.

// Tonnes held by this lot's reservations: open reservations (Reserved) and reservations that
// already left the yard (Dispatched). Cancelled reservations release their stock.
Function get reservedTonnes() : Real
	var $held : 4D.EntitySelection
	var $tonnes : Real
	$tonnes:=0
	$held:=This.reservations.query("status = :1 or status = :2"; "Reserved"; "Dispatched")
	If ($held.length>0)
		$tonnes:=$held.sum("quantityTonnes")
	End if
	return $tonnes

// Tonnes still free to reserve. Never negative: the reservation service refuses any request
// that would push this value below zero.
Function get availableTonnes() : Real
	var $quantity : Real
	$quantity:=0
	If (This.quantityTonnes#Null)
		$quantity:=This.quantityTonnes
	End if
	var $available : Real
	$available:=Round($quantity-This.reservedTonnes; 3)
	If ($available<0)
		$available:=0
	End if
	return $available

// Embodied emissions avoided by reusing the whole lot, in kg CO2e. The factor comes from the
// EmissionFactor version recorded on the lot when it was received.
Function get co2AvoidedKg() : Real
	var $kg : Real
	$kg:=0
	If ((This.quantityTonnes#Null) && (This.emissionFactor#Null))
		If (This.emissionFactor.kgCO2ePerTonne#Null)
			$kg:=Round(This.quantityTonnes*This.emissionFactor.kgCO2ePerTonne; 1)
		End if
	End if
	return $kg

// True when the lot can take new reservations: it must not be quarantined and must hold stock.
Function get canReserve() : Boolean
	return ((This.status#"Quarantined") && (This.availableTonnes>0))

// Display helpers for list boxes: numbers are formatted once here, so every view shows the same text.
Function get freeLabel() : Text
	return String(This.availableTonnes; "###,##0.000")+" t"

Function get stockLabel() : Text
	var $quantity : Real
	$quantity:=0
	If (This.quantityTonnes#Null)
		$quantity:=This.quantityTonnes
	End if
	return String($quantity; "###,##0.000")+" t"
