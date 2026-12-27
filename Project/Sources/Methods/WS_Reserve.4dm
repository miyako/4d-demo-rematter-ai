//%attributes = {"invisible":true}
// Opens the reservation dialog for the selected lot and refreshes the Workspace when it is saved.
var $lot : 4D.Entity
var $data : Object
var $lotID : Integer
$lot:=Form.currentLot
If ($lot=Null)
	Form.statusMessage:="Select a lot first."
	return
End if
If (Not($lot.canReserve))
	Form.statusMessage:="Lot "+$lot.lotNumber+" cannot take reservations (status "+$lot.status+", free "+$lot.freeLabel+")."
	return
End if
$data:=New object()
$data.lotID:=$lot.ID
$data.lotLine:=$lot.lotNumber+" · "+$lot.material.name+" · grade "+$lot.grade+" · "+$lot.project.code
$data.freeLine:="Free: "+$lot.freeLabel
$lotID:=$lot.ID
DIALOG("Reservation"; $data)
If (OK=1)
	Form.statusMessage:="Saved reservation "+$data.result.reference+" for "+$lot.lotNumber+"."
	WS_Reselect($lotID)
End if
