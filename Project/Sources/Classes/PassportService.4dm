// Material passports: one passport per reservation, issued once and then reprinted unchanged.
// The passport stores a snapshot of its provenance at the moment it is issued (snapshotJSON).
// A snapshot is justified here because a passport handed to a buyer must still show the lot,
// grade and emission factor that were true at issue, even after the lot changes later.
property faultPoint : Text

Class constructor()
	This.faultPoint:="" // test seam: only TEST_Failures sets it

// Issues the passport for a reservation that is Reserved or Dispatched. If a passport already
// exists for it, that passport is returned and nothing is written (idempotent).
Function issue($reservationID : Integer) : Object
	var $result : Object
	$result:=New object("success"; False; "error"; ""; "passportID"; 0; "passportNumber"; ""; "reused"; False)

	var $ok : Boolean
	var $message : Text
	var $reservation : cs.ReservationEntity
	var $existing : 4D.Entity
	var $passport : 4D.Entity
	var $status : Object
	$ok:=False
	$message:=""

	Try
		START TRANSACTION
		$reservation:=ds.Reservation.get($reservationID)
		If ($reservation=Null)
			$message:="The reservation no longer exists."
		Else
			If (($reservation.status#"Reserved") && ($reservation.status#"Dispatched"))
				$message:="A passport needs a Reserved or Dispatched reservation; "+$reservation.reference+" is "+$reservation.status+"."
			Else
				$existing:=ds.Passport.query("reservationID = :1"; $reservation.ID).first()
				If ($existing#Null)
					$ok:=True
					$result.reused:=True
					$result.passportID:=$existing.ID
					$result.passportNumber:=$existing.passportNumber
				Else
					$passport:=ds.Passport.new()
					$passport.reservation:=$reservation
					$passport.issuedOn:=Current date
					$passport.revision:=1
					$passport.snapshotJSON:=JSON Stringify(This._snapshot($reservation))
					$status:=$passport.save()
					If ($status.success)
						If (This.faultPoint="passport-after-first-save")
							throw(90201; "Injected test failure after the first passport save")
						End if
						$passport.passportNumber:="MP-"+String(Year of(Current date); "0000")+"-"+String($passport.ID; "000000")
						$status:=$passport.save()
					End if
					If ($status.success)
						If (This.faultPoint="passport-before-audit")
							throw(90202; "Injected test failure before the passport audit row")
						End if
						$status:=cs.AuditService.new().record("Passport"; $passport.passportNumber; "Issued"; "Material passport for "+$reservation.reference)
					End if
					If ($status.success)
						$ok:=True
						$result.passportID:=$passport.ID
						$result.passportNumber:=$passport.passportNumber
					Else
						$message:="The passport could not be saved."
					End if
				End if
			End if
		End if

		If ($ok)
			VALIDATE TRANSACTION
			$result.success:=True
		Else
			CANCEL TRANSACTION
			$result.error:=$message
		End if
	Catch
		If (In transaction)
			CANCEL TRANSACTION
		End if
		$result.error:="The passport was not issued because of an unexpected error."
	End try
	return $result

// Builds the provenance facts printed on a passport. Missing relations are reported as empty
// text, never as a fabricated value.
Function _snapshot($reservation : cs.ReservationEntity) : Object
	var $lot : 4D.Entity
	var $snapshot : Object
	$lot:=$reservation.lot
	$snapshot:=New object()
	$snapshot.reservationReference:=$reservation.reference
	$snapshot.reservedTonnes:=$reservation.quantityTonnes
	$snapshot.reservationStatus:=$reservation.status
	$snapshot.buyerCode:=""
	$snapshot.buyerName:=""
	$snapshot.buyerCity:=""
	If ($reservation.buyer#Null)
		$snapshot.buyerCode:=$reservation.buyer.code
		$snapshot.buyerName:=$reservation.buyer.name
		$snapshot.buyerCity:=$reservation.buyer.city
	End if
	$snapshot.lotNumber:=""
	$snapshot.grade:=""
	$snapshot.lotTonnes:=0
	$snapshot.bay:=""
	$snapshot.materialCode:=""
	$snapshot.materialName:=""
	$snapshot.materialCategory:=""
	$snapshot.projectCode:=""
	$snapshot.projectName:=""
	$snapshot.projectCity:=""
	$snapshot.kgCO2ePerTonne:=0
	$snapshot.factorSource:=""
	$snapshot.factorVersion:=""
	If ($lot#Null)
		$snapshot.lotNumber:=$lot.lotNumber
		$snapshot.grade:=$lot.grade
		$snapshot.lotTonnes:=$lot.quantityTonnes
		$snapshot.bay:=$lot.bay
		If ($lot.material#Null)
			$snapshot.materialCode:=$lot.material.code
			$snapshot.materialName:=$lot.material.name
			$snapshot.materialCategory:=$lot.material.category
		End if
		If ($lot.project#Null)
			$snapshot.projectCode:=$lot.project.code
			$snapshot.projectName:=$lot.project.name
			$snapshot.projectCity:=$lot.project.siteCity
		End if
		If ($lot.emissionFactor#Null)
			$snapshot.kgCO2ePerTonne:=$lot.emissionFactor.kgCO2ePerTonne
			$snapshot.factorSource:=$lot.emissionFactor.sourceName
			$snapshot.factorVersion:=$lot.emissionFactor.sourceVersion
		End if
	End if
	return $snapshot
