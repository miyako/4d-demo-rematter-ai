// Synthetic, deterministic demonstration data for the ReMatter workspace.
//
// Startup calls ensure(). It seeds only when no seed marker exists, and the whole seed is one
// transaction, so a failed seed leaves the database as it was. A second launch sees the marker
// and returns without writing, which keeps user edits and avoids duplicate rows.
//
// All values are invented for this demonstration. Emission factors are labelled as placeholders:
// they are not taken from a published dataset and must not be used for reporting.
property faultPoint : Text

Class constructor()
	This.faultPoint:="" // test seam: only TEST_Failures sets it

// Marker stored in AppState. Change the value only together with a migration plan.
Function seedKey() : Text
	return "seedVersion"

Function seedValue() : Text
	return "2026.1"

// Seeds the database when the marker is missing. Returns {success, seeded, error}.
Function ensure() : Object
	var $result : Object
	$result:=New object("success"; False; "seeded"; False; "error"; "")
	var $marker : 4D.Entity
	$marker:=ds.AppState.query("settingKey = :1"; This.seedKey()).first()
	If ($marker#Null)
		If ($marker.settingValue=This.seedValue())
			$result.success:=True
			return $result
		End if
	End if
	var $seeded : Object
	$seeded:=This._seedAll()
	$result.success:=$seeded.success
	$result.seeded:=$seeded.success
	$result.error:=$seeded.error
	return $result

// Writes every seed row in one transaction. Any failed save rolls the whole seed back.
Function _seedAll() : Object
	var $result : Object
	$result:=New object("success"; False; "error"; "")
	var $ok : Boolean
	var $message : Text
	var $status : Object
	var $rows : Collection
	var $row : Object
	var $entity : 4D.Entity
	var $materials : Object
	var $factors : Object
	var $projects : Object
	var $buyers : Object
	var $lots : Object
	$ok:=True
	$message:=""

	Try
		START TRANSACTION
		$materials:=New object()
		$factors:=New object()
		$projects:=New object()
		$buyers:=New object()
		$lots:=New object()

		// Materials
		$rows:=New collection()
		$rows.push(New object("code"; "MAT-TIM-01"; "name"; "Reclaimed oak flooring"; "category"; "Timber"))
		$rows.push(New object("code"; "MAT-TIM-02"; "name"; "Reclaimed softwood timber, 2x4"; "category"; "Timber"))
		$rows.push(New object("code"; "MAT-MAS-01"; "name"; "Salvaged clay brick"; "category"; "Masonry"))
		$rows.push(New object("code"; "MAT-MET-01"; "name"; "Structural steel section, salvaged"; "category"; "Metal"))
		$rows.push(New object("code"; "MAT-CER-01"; "name"; "Clay roof tile"; "category"; "Ceramics"))
		For each ($row; $rows)
			$entity:=ds.Material.new()
			$entity.code:=$row.code
			$entity.name:=$row.name
			$entity.category:=$row.category
			$status:=$entity.save()
			If (Not($status.success))
				$ok:=False
				$message:="Material "+$row.code+" could not be saved."
			End if
			$materials[$row.code]:=$entity
		End for each

		// Emission factors: placeholders, one per material, dated before the lots were recovered.
		$rows:=New collection()
		$rows.push(New object("code"; "MAT-TIM-01"; "kg"; 900))
		$rows.push(New object("code"; "MAT-TIM-02"; "kg"; 900))
		$rows.push(New object("code"; "MAT-MAS-01"; "kg"; 350))
		$rows.push(New object("code"; "MAT-MET-01"; "kg"; 1500))
		$rows.push(New object("code"; "MAT-CER-01"; "kg"; 400))
		For each ($row; $rows)
			$entity:=ds.EmissionFactor.new()
			$entity.material:=$materials[$row.code]
			$entity.kgCO2ePerTonne:=Num($row.kg)
			$entity.sourceName:="Illustrative placeholder"
			$entity.sourceVersion:="placeholder-2026"
			$entity.validFrom:=Add to date(Current date; -400; 0; 0)
			$entity.note:="Replace with an approved public conversion dataset before any reporting use."
			$status:=$entity.save()
			If (Not($status.success))
				$ok:=False
				$message:="Emission factor for "+$row.code+" could not be saved."
			End if
			$factors[$row.code]:=$entity
		End for each

		// Demolition projects. Coordinates are public city centres, used only for weather lookups.
		$rows:=New collection()
		$rows.push(New object("code"; "DEM-2026-014"; "name"; "Harbour warehouse demolition"; "city"; "Rotterdam"; "lat"; 51.9244; "lon"; 4.4777; "status"; "Active"; "start"; -95))
		$rows.push(New object("code"; "DEM-2026-019"; "name"; "School annex strip-out"; "city"; "Lyon"; "lat"; 45.7640; "lon"; 4.8357; "status"; "Active"; "start"; -40))
		$rows.push(New object("code"; "DEM-2026-022"; "name"; "Mill office dismantling"; "city"; "Hamburg"; "lat"; 53.5511; "lon"; 9.9937; "status"; "Planned"; "start"; 14))
		For each ($row; $rows)
			$entity:=ds.Project.new()
			$entity.code:=$row.code
			$entity.name:=$row.name
			$entity.siteCity:=$row.city
			$entity.latitude:=Num($row.lat)
			$entity.longitude:=Num($row.lon)
			$entity.status:=$row.status
			$entity.startDate:=Add to date(Current date; 0; 0; Num($row.start))
			$status:=$entity.save()
			If (Not($status.success))
				$ok:=False
				$message:="Project "+$row.code+" could not be saved."
			End if
			$projects[$row.code]:=$entity
		End for each

		// Buyers
		$rows:=New collection()
		$rows.push(New object("code"; "BUY-001"; "name"; "Northfield Joinery"; "city"; "Utrecht"; "kind"; "Joinery"))
		$rows.push(New object("code"; "BUY-002"; "name"; "Canal Street Builders"; "city"; "Amsterdam"; "kind"; "Contractor"))
		$rows.push(New object("code"; "BUY-003"; "name"; "Riverside Community Workshop"; "city"; "Rotterdam"; "kind"; "Community project"))
		$rows.push(New object("code"; "BUY-004"; "name"; "Atelier Verde Furniture"; "city"; "Lyon"; "kind"; "Furniture maker"))
		$rows.push(New object("code"; "BUY-005"; "name"; "Harbor Reuse Trading"; "city"; "Hamburg"; "kind"; "Reseller"))
		For each ($row; $rows)
			$entity:=ds.Buyer.new()
			$entity.code:=$row.code
			$entity.name:=$row.name
			$entity.city:=$row.city
			$entity.kind:=$row.kind
			$status:=$entity.save()
			If (Not($status.success))
				$ok:=False
				$message:="Buyer "+$row.code+" could not be saved."
			End if
			$buyers[$row.code]:=$entity
		End for each

		// Recovered lots: lot number, project, material, tonnes, grade, status, bay, days since recovery.
		// LOT-2026-0113 is the acceptance lot: 2.4 t free, no reservations at seed time.
		$rows:=New collection()
		$rows.push(New object("lot"; "LOT-2026-0101"; "proj"; "DEM-2026-014"; "mat"; "MAT-TIM-01"; "t"; 3.2; "grade"; "A"; "status"; "Stored"; "bay"; "A-01"; "days"; 60))
		$rows.push(New object("lot"; "LOT-2026-0102"; "proj"; "DEM-2026-014"; "mat"; "MAT-TIM-02"; "t"; 1.8; "grade"; "B"; "status"; "Graded"; "bay"; "A-02"; "days"; 58))
		$rows.push(New object("lot"; "LOT-2026-0104"; "proj"; "DEM-2026-014"; "mat"; "MAT-MAS-01"; "t"; 6.0; "grade"; "A"; "status"; "Stored"; "bay"; "B-04"; "days"; 52))
		$rows.push(New object("lot"; "LOT-2026-0107"; "proj"; "DEM-2026-014"; "mat"; "MAT-MET-01"; "t"; 2.5; "grade"; "A"; "status"; "Stored"; "bay"; "C-01"; "days"; 47))
		$rows.push(New object("lot"; "LOT-2026-0108"; "proj"; "DEM-2026-019"; "mat"; "MAT-CER-01"; "t"; 1.1; "grade"; "B"; "status"; "Stored"; "bay"; "B-02"; "days"; 30))
		$rows.push(New object("lot"; "LOT-2026-0110"; "proj"; "DEM-2026-019"; "mat"; "MAT-TIM-01"; "t"; 0.5; "grade"; "C"; "status"; "Quarantined"; "bay"; "Q-01"; "days"; 21))
		$rows.push(New object("lot"; "LOT-2026-0113"; "proj"; "DEM-2026-019"; "mat"; "MAT-TIM-01"; "t"; 2.4; "grade"; "A"; "status"; "Stored"; "bay"; "A-03"; "days"; 9))
		$rows.push(New object("lot"; "LOT-2026-0115"; "proj"; "DEM-2026-022"; "mat"; "MAT-MET-01"; "t"; 4.0; "grade"; "B"; "status"; "Graded"; "bay"; "C-02"; "days"; 4))
		For each ($row; $rows)
			$entity:=ds.Lot.new()
			$entity.lotNumber:=$row.lot
			$entity.project:=$projects[$row.proj]
			$entity.material:=$materials[$row.mat]
			$entity.emissionFactor:=$factors[$row.mat]
			$entity.quantityTonnes:=Num($row.t)
			$entity.grade:=$row.grade
			$entity.status:=$row.status
			$entity.bay:=$row.bay
			$entity.recoveredOn:=Add to date(Current date; 0; 0; 0-Num($row.days))
			$entity.notes:=""
			$status:=$entity.save()
			If (Not($status.success))
				$ok:=False
				$message:="Lot "+$row.lot+" could not be saved."
			End if
			$lots[$row.lot]:=$entity
		End for each

		If (This.faultPoint="seed-after-lots")
			throw(90301; "Injected test failure after the lots were written")
		End if
		// Reservations: one open, one dispatched, one cancelled, one more open on another project.
		var $reservation : 4D.Entity
		$reservation:=ds.Reservation.new()
		$reservation.lot:=$lots["LOT-2026-0101"]
		$reservation.buyer:=$buyers["BUY-004"]
		$reservation.quantityTonnes:=1.5
		$reservation.status:="Reserved"
		$reservation.createdOn:=Add to date(Current date; 0; 0; -6)
		$reservation.requestKey:="seed-RSV-A"
		$reservation.notes:="Seed: oak planks for a furniture commission."
		$status:=$reservation.save()
		If ($status.success)
			$reservation.reference:="RSV-2026-00001"
			$status:=$reservation.save()
		End if
		If (Not($status.success))
			$ok:=False
			$message:="The first seed reservation could not be saved."
		End if

		var $dispatched : cs.ReservationEntity
		$dispatched:=ds.Reservation.new()
		$dispatched.lot:=$lots["LOT-2026-0104"]
		$dispatched.buyer:=$buyers["BUY-002"]
		$dispatched.quantityTonnes:=4.0
		$dispatched.status:="Dispatched"
		$dispatched.createdOn:=Add to date(Current date; 0; 0; -20)
		$dispatched.dispatchedOn:=Add to date(Current date; 0; 0; -12)
		$dispatched.requestKey:="seed-RSV-B"
		$dispatched.notes:="Seed: masonry for a garden wall."
		$status:=$dispatched.save()
		If ($status.success)
			$dispatched.reference:="RSV-2026-00002"
			$status:=$dispatched.save()
		End if
		If (Not($status.success))
			$ok:=False
			$message:="The dispatched seed reservation could not be saved."
		End if

		var $cancelled : 4D.Entity
		$cancelled:=ds.Reservation.new()
		$cancelled.lot:=$lots["LOT-2026-0107"]
		$cancelled.buyer:=$buyers["BUY-005"]
		$cancelled.quantityTonnes:=2.0
		$cancelled.status:="Cancelled"
		$cancelled.createdOn:=Add to date(Current date; 0; 0; -15)
		$cancelled.requestKey:="seed-RSV-C"
		$cancelled.notes:="Seed: withdrawn by the buyer; stock released."
		$status:=$cancelled.save()
		If ($status.success)
			$cancelled.reference:="RSV-2026-00003"
			$status:=$cancelled.save()
		End if
		If (Not($status.success))
			$ok:=False
			$message:="The cancelled seed reservation could not be saved."
		End if

		var $open2 : 4D.Entity
		$open2:=ds.Reservation.new()
		$open2.lot:=$lots["LOT-2026-0108"]
		$open2.buyer:=$buyers["BUY-003"]
		$open2.quantityTonnes:=0.8
		$open2.status:="Reserved"
		$open2.createdOn:=Add to date(Current date; 0; 0; -3)
		$open2.requestKey:="seed-RSV-D"
		$open2.notes:="Seed: roof tiles for a community workshop bench."
		$status:=$open2.save()
		If ($status.success)
			$open2.reference:="RSV-2026-00004"
			$status:=$open2.save()
		End if
		If (Not($status.success))
			$ok:=False
			$message:="The second open seed reservation could not be saved."
		End if

		// One passport issued with the dispatch, so the passport path has an example to show.
		var $passport : 4D.Entity
		$passport:=ds.Passport.new()
		$passport.reservation:=$dispatched
		$passport.issuedOn:=Add to date(Current date; 0; 0; -12)
		$passport.revision:=1
		$passport.snapshotJSON:=JSON Stringify(cs.PassportService.new()._snapshot($dispatched))
		$status:=$passport.save()
		If ($status.success)
			$passport.passportNumber:="MP-2026-000001"
			$status:=$passport.save()
		End if
		If (Not($status.success))
			$ok:=False
			$message:="The seed passport could not be saved."
		End if

		// Seed marker and audit event
		var $marker : 4D.Entity
		$marker:=ds.AppState.new()
		$marker.settingKey:=This.seedKey()
		$marker.settingValue:=This.seedValue()
		$status:=$marker.save()
		If (Not($status.success))
			$ok:=False
			$message:="The seed marker could not be saved."
		End if
		If ($ok)
			$status:=cs.AuditService.new().record("Seed"; This.seedValue(); "Seeded"; "Synthetic demonstration data loaded")
			If (Not($status.success))
				$ok:=False
				$message:="The seed audit event could not be saved."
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
		$result.error:="The demonstration data could not be loaded; the database was left unchanged."
	End try
	return $result
