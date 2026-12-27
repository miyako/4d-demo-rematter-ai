//%attributes = {"invisible":true}
// Validates the quantity and asks the reservation service to save. Called by the Reserve button.
// The dialog closes with OK = 1 only when the reservation was saved.
var $text : Text
var $tonnes : Real
var $result : Object
var $index : Integer
Form.errorText:=""
$text:=Replace string(Form.quantityText; ","; ".")
$text:=Replace string($text; " "; "")
If (Not(Match regex("^[0-9]+([.][0-9]{1,3})?$"; $text)))
	Form.errorText:="Enter the quantity in tonnes, for example 1.0 (up to three decimals)."
	return
End if
$tonnes:=Num($text)
If ($tonnes<=0)
	Form.errorText:="Enter a quantity greater than zero."
	return
End if
$index:=Form.buyers.index
$result:=cs.ReservationService.new().reserve(Form.lotID; Form.buyerIDs[$index]; $tonnes; Form.requestKey; Form.notes)
If ($result.success)
	Form.result:=$result
	ACCEPT
Else
	Form.errorText:=$result.error
End if
