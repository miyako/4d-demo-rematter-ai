//%attributes = {"invisible":true}
// Prepares the reservation dialog: buyer choices, default quantity and a request key that is
// created once per dialog, so a double click cannot reserve twice. Form method On Load of Reservation.
var $values : Collection
var $ids : Collection
var $buyer : 4D.Entity
$values:=New collection()
$ids:=New collection()
For each ($buyer; ds.Buyer.all().orderBy("code asc"))
	$values.push($buyer.code+"  "+$buyer.name+" · "+$buyer.city)
	$ids.push($buyer.ID)
End for each
Form.buyerIDs:=$ids
Form.buyers:=New object("values"; $values; "index"; 0)
Form.quantityText:="1.0"
Form.notes:=""
Form.errorText:=""
Form.requestKey:=Generate UUID
