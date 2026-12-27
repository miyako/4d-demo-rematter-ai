//%attributes = {"invisible":true}
// Acceptance gate 3: writes the material passport and the inventory summary as PDF files from the
// persisted records. The printing engine flushes a PDF when the process exits, so the caller checks
// the files after tool4d has returned, not inside this method.
MESSAGES OFF
var $passport : 4D.Entity
var $file : 4D.File
var $result : Object
var $summaryFile : 4D.File
var $summaryResult : Object
cs.SeedService.new().ensure()
$passport:=ds.Passport.query("passportNumber = :1"; "MP-2026-000001").first()
If ($passport=Null)
	LOG EVENT(Into system standard outputs; "PDF_FAILED no seeded passport"+Char(Line feed))
Else
	$file:=Folder(fk database folder).folder("output").file("passport-MP-2026-000001.pdf")
	$result:=cs.DocumentService.new().passportPDF($passport.ID; $file)
	$summaryFile:=Folder(fk database folder).folder("output").file("inventory-summary.pdf")
	$summaryResult:=cs.DocumentService.new().summaryPDF($summaryFile)
	LOG EVENT(Into system standard outputs; "PDF_CALLS passport="+String($result.success)+" summary="+String($summaryResult.success)+" "+$result.error+" "+$summaryResult.error+Char(Line feed))
End if
QUIT 4D
