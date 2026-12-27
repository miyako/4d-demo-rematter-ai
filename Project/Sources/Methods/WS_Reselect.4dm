//%attributes = {"invisible":true}
// Reloads the lot list and selects the given lot again, so the operator keeps the same record in view.
#DECLARE($lotID : Integer)
var $position : Integer
WS_Load(Form.searchText)
Form.currentLot:=ds.Lot.get($lotID)
If (Form.currentLot#Null)
	$position:=Form.currentLot.indexOf(Form.lots)+1
	If ($position>0)
		LISTBOX SELECT ROW(*; "lotList"; $position; lk replace selection)
	End if
End if
WS_Detail
