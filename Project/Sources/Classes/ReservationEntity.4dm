Class extends Entity

// Lifecycle of a reservation. Only the transitions below are legal:
//   Reserved   -> Dispatched   (the material left the yard)
//   Reserved   -> Cancelled    (the reservation was withdrawn; its stock is released)
// Dispatched and Cancelled are terminal. The reservation service checks this method before
// it changes any status, so the rule lives in one place.
Function canMoveTo($target : Text) : Boolean
	var $allowed : Boolean
	$allowed:=False
	If (This.status="Reserved")
		$allowed:=(($target="Dispatched") || ($target="Cancelled"))
	End if
	return $allowed

// Display helper for list boxes.
Function get tonnesLabel() : Text
	var $quantity : Real
	$quantity:=0
	If (This.quantityTonnes#Null)
		$quantity:=This.quantityTonnes
	End if
	return String($quantity; "###,##0.000")+" t"
