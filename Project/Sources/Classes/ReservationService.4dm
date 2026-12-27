// Business operations on reservations. Every operation that changes more than one record runs
// in one transaction: the lot is locked, its free tonnage is re-read inside the transaction,
// and either all rows are saved or none is. Results are returned as objects so that the UI
// and the tests read the same outcome.
property faultPoint : Text

Class constructor()
	This.faultPoint:="" // test seam: only TEST_Failures sets it

// Reserves tonnes of one lot for one buyer.
//   $requestKey makes the call idempotent: a repeated request with the same key returns the
//   reservation created by the first call and writes nothing new (double-click protection).
Function reserve($lotID : Integer; $buyerID : Integer; $tonnes : Real; $requestKey : Text; $notes : Text) : Object
	var $result : Object
	$result:=New object("success"; False; "error"; ""; "reservationID"; 0; "reference"; ""; "replayed"; False)
	If ($tonnes<=0)
		$result.error:="Enter a quantity greater than zero."
		return $result
	End if
	If ($requestKey="")
		$result.error:="The reservation has no request key."
		return $result
	End if

	var $ok : Boolean
	var $message : Text
	var $lot : cs.LotEntity
	var $buyer : 4D.Entity
	var $reservation : cs.ReservationEntity
	var $existing : cs.ReservationEntity
	var $status : Object
	var $lockStatus : Object
	$ok:=False
	$message:=""

	Try
		START TRANSACTION

		$existing:=ds.Reservation.query("requestKey = :1"; $requestKey).first()
		If ($existing#Null)
			// Idempotent replay: the first call already committed this reservation.
			$ok:=True
			$result.replayed:=True
			$result.reservationID:=$existing.ID
			$result.reference:=$existing.reference
		Else
			$lot:=ds.Lot.get($lotID)
			$buyer:=ds.Buyer.get($buyerID)
			If ($lot=Null)
				$message:="The lot no longer exists."
			Else
				If ($buyer=Null)
					$message:="The buyer no longer exists."
				Else
					$lockStatus:=$lot.lock()
					If (Not($lockStatus.success))
						$message:="Lot "+$lot.lotNumber+" is being changed by another user. Try again."
					Else
						If (Not($lot.canReserve))
							$message:="Lot "+$lot.lotNumber+" cannot take reservations (status "+$lot.status+")."
						Else
							If ($tonnes>$lot.availableTonnes)
								$message:="Only "+String($lot.availableTonnes; "###,##0.000")+" t of lot "+$lot.lotNumber+" are available; "+String($tonnes; "###,##0.000")+" t were requested."
							Else
								$reservation:=ds.Reservation.new()
								$reservation.lot:=$lot
								$reservation.buyer:=$buyer
								$reservation.quantityTonnes:=$tonnes
								$reservation.status:="Reserved"
								$reservation.createdOn:=Current date
								$reservation.notes:=$notes
								$reservation.requestKey:=$requestKey
								$status:=$reservation.save()
								If ($status.success)
									If (This.faultPoint="reserve-after-first-save")
										throw(90101; "Injected test failure after the first save")
									End if
									// The reference is derived from the primary key, so it is saved in a second step.
									$reservation.reference:="RSV-"+String(Year of(Current date); "0000")+"-"+String($reservation.ID; "00000")
									$status:=$reservation.save()
								End if
								If ($status.success)
									If (This.faultPoint="reserve-before-audit")
										throw(90102; "Injected test failure before the audit row")
									End if
									$status:=cs.AuditService.new().record("Reservation"; $reservation.reference; "Reserved"; String($tonnes; "###,##0.000")+" t of "+$lot.lotNumber+" for "+$buyer.name)
								End if
								If ($status.success)
									$ok:=True
									$result.reservationID:=$reservation.ID
									$result.reference:=$reservation.reference
								Else
									$message:="The reservation could not be saved."
								End if
							End if
						End if
						$lot.unlock()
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
		$result.error:="The reservation was not saved because of an unexpected error."
	End try
	return $result

// Moves a Reserved reservation to Dispatched. The stock stays out of the available tonnage.
Function dispatch($reservationID : Integer) : Object
	return This._changeStatus($reservationID; "Dispatched")

// Moves a Reserved reservation to Cancelled, which releases its tonnage to the lot.
Function cancel($reservationID : Integer) : Object
	return This._changeStatus($reservationID; "Cancelled")

Function _changeStatus($reservationID : Integer; $target : Text) : Object
	var $result : Object
	$result:=New object("success"; False; "error"; "")
	var $reservation : cs.ReservationEntity
	var $status : Object
	var $ok : Boolean
	var $message : Text
	$ok:=False
	$message:=""

	Try
		START TRANSACTION
		$reservation:=ds.Reservation.get($reservationID)
		If ($reservation=Null)
			$message:="The reservation no longer exists."
		Else
			$status:=$reservation.lock()
			If (Not($status.success))
				$message:="Reservation "+$reservation.reference+" is being changed by another user. Try again."
			Else
				If (Not($reservation.canMoveTo($target)))
					$message:="Reservation "+$reservation.reference+" is "+$reservation.status+"; it cannot be changed to "+$target+"."
				Else
					$reservation.status:=$target
					If ($target="Dispatched")
						$reservation.dispatchedOn:=Current date
					End if
					$status:=$reservation.save()
					If ($status.success)
						If (This.faultPoint="status-before-audit")
							throw(90103; "Injected test failure before the status audit row")
						End if
						$status:=cs.AuditService.new().record("Reservation"; $reservation.reference; $target; "Status changed from Reserved to "+$target)
					End if
					If ($status.success)
						$ok:=True
					Else
						$message:="The status could not be saved."
					End if
				End if
				$reservation.unlock()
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
		$result.error:="The status was not changed because of an unexpected error."
	End try
	return $result
