//%attributes = {"invisible":true}
// Issues the material passport of the selected reservation and writes its PDF to the output folder.
// Issuing again returns the existing passport number; the PDF shows the same snapshot.
var $res : 4D.Entity
var $result : Object
var $file : 4D.File
var $pdf : Object
var $lotID : Integer
$res:=Form.currentReservation
If ($res=Null)
	Form.statusMessage:="Select a reservation first."
	return
End if
$lotID:=$res.lot.ID
$result:=cs.PassportService.new().issue($res.ID)
If ($result.success)
	$file:=Folder(fk database folder).folder("output").file("passport-"+$result.passportNumber+".pdf")
	$pdf:=cs.DocumentService.new().passportPDF($result.passportID; $file)
	If ($pdf.success)
		Form.statusMessage:="Passport "+$result.passportNumber+Choose($result.reused; " was already issued"; " issued")+"; PDF written to "+$file.path
	Else
		Form.statusMessage:="Passport "+$result.passportNumber+" is recorded, but the PDF was not written: "+$pdf.error
	End if
Else
	Form.statusMessage:=$result.error
End if
WS_Reselect($lotID)
