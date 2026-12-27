//%attributes = {"invisible":true}
// Dispatches or cancels the selected reservation. Cancelling asks for confirmation first,
// because the reserved tonnes return to the lot.
#DECLARE($target : Text)
var $res : 4D.Entity
var $result : Object
var $lotID : Integer
var $text : Text
$res:=Form.currentReservation
If ($res=Null)
	Form.statusMessage:="Select a reservation first."
	return
End if
$lotID:=$res.lot.ID
If ($target="Cancelled")
	$text:="Cancel reservation "+$res.reference+" for "+$res.quantityTonnes+" t? The tonnes return to the lot."
	CONFIRM($text; "Cancel reservation"; "Keep reservation")
	If (OK#1)
		return
	End if
	$result:=cs.ReservationService.new().cancel($res.ID)
Else
	$result:=cs.ReservationService.new().dispatch($res.ID)
End if
If ($result.success)
	Form.statusMessage:="Reservation "+$res.reference+" is now "+$target+"."
Else
	Form.statusMessage:=$result.error
End if
WS_Reselect($lotID)
