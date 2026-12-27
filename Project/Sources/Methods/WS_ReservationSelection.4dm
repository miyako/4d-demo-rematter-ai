//%attributes = {"invisible":true}
// Enables the reservation actions that apply to the selected reservation's status.
var $res : 4D.Entity
var $open : Boolean
var $passport : Boolean
$res:=Form.currentReservation
$open:=($res#Null) && ($res.status="Reserved")
$passport:=($res#Null) && (($res.status="Reserved") || ($res.status="Dispatched"))
OBJECT SET ENABLED(*; "dispatchButton"; $open)
OBJECT SET ENABLED(*; "cancelResButton"; $open)
OBJECT SET ENABLED(*; "passportButton"; $passport)
