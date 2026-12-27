//%attributes = {"invisible":true}
// Builds the detail inspector and the reservation list for the selected lot.
// Every figure comes from the records; nothing is typed in by hand.
var $lot : 4D.Entity
var $detail : Object
var $open : Real
var $dispatched : Real
var $held : 4D.EntitySelection
$lot:=Form.currentLot
Form.currentReservation:=Null
$detail:=New object()
If ($lot=Null)
	$detail.title:="No lot selected"
	$detail.material:=""
	$detail.project:=""
	$detail.grade:=""
	$detail.stock:=""
	$detail.reserved:=""
	$detail.dispatched:=""
	$detail.free:=""
	$detail.co2:=""
	$detail.bay:=""
	$detail.status:=""
	Form.reservations:=ds.Reservation.newSelection()
	OBJECT SET ENABLED(*; "reserveButton"; False)
Else
	$held:=$lot.reservations.query("status = :1"; "Reserved")
	$open:=0
	If ($held.length>0)
		$open:=$held.sum("quantityTonnes")
	End if
	$held:=$lot.reservations.query("status = :1"; "Dispatched")
	$dispatched:=0
	If ($held.length>0)
		$dispatched:=$held.sum("quantityTonnes")
	End if
	$detail.title:=$lot.lotNumber
	$detail.material:=$lot.material.name+" ("+$lot.material.code+")"
	$detail.project:=$lot.project.code+" · "+$lot.project.siteCity
	$detail.grade:=$lot.grade
	$detail.stock:=$lot.stockLabel
	$detail.reserved:=String($open; "###,##0.000")+" t"
	$detail.dispatched:=String($dispatched; "###,##0.000")+" t"
	$detail.free:=$lot.freeLabel
	$detail.co2:=String($lot.co2AvoidedKg; "###,##0")+" kg CO2e"
	$detail.bay:=$lot.bay
	$detail.status:=$lot.status
	Form.reservations:=$lot.reservations.orderBy("reference asc")
	OBJECT SET ENABLED(*; "reserveButton"; $lot.canReserve)
End if
Form.detail:=$detail
WS_ReservationSelection
