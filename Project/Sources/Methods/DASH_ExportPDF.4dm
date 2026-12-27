//%attributes = {"invisible":true}
// Writes the inventory and reuse summary to a PDF in the output folder.
var $file : 4D.File
var $result : Object
$file:=Folder(fk database folder).folder("output").file("inventory-summary-"+App_Day+".pdf")
$result:=cs.DocumentService.new().summaryPDF($file)
If ($result.success)
	Form.statusMessage:="Summary written to "+$file.path
Else
	Form.statusMessage:="The summary PDF was not written: "+$result.error
End if
