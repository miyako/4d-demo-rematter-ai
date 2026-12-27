// PDF documents of ReMatter, written with the classic printing engine from printer forms.
// Each document is filled from persisted records: the passport from its issue snapshot, the summary
// from ReportService. The printer forms receive their values as formData and place them on
// On Printing Detail. The PDF is complete only once its printing job is closed, so callers check the
// returned file after this function returns.
Class constructor()

// Writes the material passport of one passport record. Returns {success, error, path}.
Function passportPDF($passportID : Integer; $file : 4D.File) : Object
	var $result : Object
	var $passport : 4D.Entity
	var $snapshot : Object
	var $data : Object
	var $values : Collection
	$result:=New object("success"; False; "error"; ""; "path"; "")
	$passport:=ds.Passport.get($passportID)
	If ($passport=Null)
		$result.error:="The passport no longer exists."
		return $result
	End if
	Try
		$snapshot:=JSON Parse($passport.snapshotJSON)
	Catch
		$snapshot:=Null
	End try
	If ($snapshot=Null)
		$result.error:="The passport snapshot cannot be read."
		return $result
	End if

	$values:=New collection()
	$values.push(String($snapshot.reservationReference))
	$values.push(This._day($passport.issuedOn))
	$values.push(String($snapshot.lotNumber))
	$values.push(String($snapshot.materialName))
	$values.push(String($snapshot.materialCode)+" · "+String($snapshot.materialCategory))
	$values.push(String($snapshot.grade))
	$values.push(String(Num($snapshot.lotTonnes); "###,##0.000")+" t")
	$values.push(String(Num($snapshot.reservedTonnes); "###,##0.000")+" t")
	$values.push(String($snapshot.bay))
	$values.push(String($snapshot.projectCode)+" · "+String($snapshot.projectName))
	$values.push(String($snapshot.buyerCode)+" · "+String($snapshot.buyerName)+" · "+String($snapshot.buyerCity))
	$values.push(String(Num($snapshot.kgCO2ePerTonne); "###,##0")+" kg CO2e per tonne")
	$values.push(String($snapshot.factorSource)+" ("+String($snapshot.factorVersion)+")")

	$data:=New object()
	$data.passportNumber:=$passport.passportNumber
	$data.values:=$values
	$data.notice1:="Emission factors in this demonstration are placeholders, not a published dataset."
	$data.notice2:="Do not use this passport for regulatory reporting."
	return This._print("PassportPrint"; $data; $file)

// Writes the inventory and reuse summary. Returns {success, error, path}.
Function summaryPDF($file : 4D.File) : Object
	var $summary : Object
	var $data : Object
	var $kpi : Collection
	var $materials : Collection
	var $projects : Collection
	var $item : Object
	$summary:=cs.ReportService.new().summary()

	$kpi:=New collection()
	$kpi.push("Recovered lots: "+String($summary.lotCount))
	$kpi.push("In stock: "+String($summary.tonnesTotal; "###,##0.000")+" t")
	$kpi.push("Reserved (open): "+String($summary.tonnesReserved; "###,##0.000")+" t")
	$kpi.push("Dispatched: "+String($summary.tonnesDispatched; "###,##0.000")+" t")
	$kpi.push("Free to reserve: "+String($summary.tonnesAvailable; "###,##0.000")+" t")
	$kpi.push("CO2e avoided if the stock is reused: "+String($summary.co2AvoidedKg/1000; "###,##0.0")+" t")

	$materials:=New collection()
	For each ($item; $summary.materials)
		$materials.push(String($item.name)+" · "+String($item.lots)+Choose($item.lots=1; " lot"; " lots")+" · "+String($item.tonnes; "###,##0.0")+" t stock · "+String($item.available; "###,##0.0")+" t free · "+String($item.co2AvoidedKg; "###,##0")+" kg CO2e")
	End for each

	$projects:=New collection()
	For each ($item; $summary.projects)
		$projects.push(String($item.code)+" "+String($item.name)+" · "+String($item.lots)+Choose($item.lots=1; " lot"; " lots")+" · "+String($item.tonnes; "###,##0.0")+" t · "+String($item.co2AvoidedKg; "###,##0")+" kg CO2e")
	End for each

	$data:=New object()
	$data.generatedLine:="Generated "+App_Stamp+" from the ReMatter records."
	$data.kpi:=$kpi
	$data.materials:=$materials
	$data.projects:=$projects
	$data.notice1:="Emission factors are illustrative placeholders, not a published dataset."
	$data.notice2:="The figures demonstrate the calculation; they are not a certified environmental statement."
	return This._print("SummaryPrint"; $data; $file)

// Prints one printer form to a PDF file inside its own printing job. The caller verifies the file.
Function _print($formName : Text; $data : Object; $file : 4D.File) : Object
	var $result : Object
	var $height : Integer
	var $made : Boolean
	$result:=New object("success"; False; "error"; ""; "path"; $file.path)
	Try
		$made:=$file.parent.create()
		This._bind($formName; $data)
		SET PRINT OPTION(Destination option; 3; $file.platformPath)
		OPEN PRINTING JOB
		FORM LOAD($formName)
		$height:=Print form($formName; $data; 0; 740)
		FORM UNLOAD
		CLOSE PRINTING JOB
		$result.success:=True
	Catch
		$result.error:="The printing engine could not write "+$formName+"."
	End try
	return $result

// Sets the process variables that the printer form reads at print time.
Function _bind($formName : Text; $data : Object)
	var $values : Collection
	If ($formName="PassportPrint")
		$values:=$data.values
		pdfPassportNumber:=String($data.passportNumber)
		pdfText1:=This._at($values; 0)
		pdfText2:=This._at($values; 1)
		pdfText3:=This._at($values; 2)
		pdfText4:=This._at($values; 3)
		pdfText5:=This._at($values; 4)
		pdfText6:=This._at($values; 5)
		pdfText7:=This._at($values; 6)
		pdfText8:=This._at($values; 7)
		pdfText9:=This._at($values; 8)
		pdfText10:=This._at($values; 9)
		pdfText11:=This._at($values; 10)
		pdfText12:=This._at($values; 11)
		pdfText13:=This._at($values; 12)
	Else
		$values:=$data.kpi
		pdfGenerated:=String($data.generatedLine)
		pdfKpi1:=This._at($values; 0)
		pdfKpi2:=This._at($values; 1)
		pdfKpi3:=This._at($values; 2)
		pdfKpi4:=This._at($values; 3)
		pdfKpi5:=This._at($values; 4)
		pdfKpi6:=This._at($values; 5)
		$values:=$data.materials
		pdfMat1:=This._at($values; 0)
		pdfMat2:=This._at($values; 1)
		pdfMat3:=This._at($values; 2)
		pdfMat4:=This._at($values; 3)
		pdfMat5:=This._at($values; 4)
		$values:=$data.projects
		pdfProj1:=This._at($values; 0)
		pdfProj2:=This._at($values; 1)
		pdfProj3:=This._at($values; 2)
	End if
	pdfNote1:=String($data.notice1)
	pdfNote2:=String($data.notice2)

// Returns the item at an index, or empty text when the collection is shorter.
Function _at($items : Collection; $index : Integer) : Text
	If ($index<$items.length)
		return String($items[$index])
	End if
	return ""

// Formats a date as YYYY-MM-DD without relying on a format name.
Function _day($date : Date) : Text
	If ($date=!00-00-00!)
		return ""
	End if
	return String(Year of($date); "0000")+"-"+String(Month of($date); "00")+"-"+String(Day of($date); "00")
