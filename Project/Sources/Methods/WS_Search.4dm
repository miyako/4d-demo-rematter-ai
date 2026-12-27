//%attributes = {"invisible":true}
// Runs the search typed in the Workspace. Clears the selection when the lot is no longer listed.
WS_Load(Form.searchText)
If (Form.currentLot#Null)
	If (Form.currentLot.indexOf(Form.lots)<0)
		Form.currentLot:=Null
	End if
End if
WS_Detail
