//%attributes = {"invisible":true}
// Fills the lot list of the Workspace. An empty search shows every lot; otherwise the lot number,
// material, project or buyer must contain the text. Results are ordered by lot number.
#DECLARE($search : Text)
var $lots : 4D.EntitySelection
If ($search="")
	$lots:=ds.Lot.all()
Else
	$lots:=ds.Lot.query("lotNumber = :1 or material.name = :1 or project.code = :1 or project.name = :1 or reservations.buyer.name = :1"; "@"+$search+"@")
End if
Form.lots:=$lots.orderBy("lotNumber asc")
