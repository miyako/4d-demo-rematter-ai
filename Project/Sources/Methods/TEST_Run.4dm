//%attributes = {"invisible":true}
// Acceptance gate 2. Runs the business acceptance path on the data file given with --data.
//
// Phase "fresh" (default): seed, acceptance scenario, invalid input, idempotence, transactions,
//                          passports, report totals, weather parsing, preferences and tutorial.
// Phase "reopen": run again on the same data file after the process has exited. It checks that
//                 the rows written by the first phase persisted and that seeding is idempotent.
//
// Output: /PACKAGE/output/acceptance-<phase>.json and one [PASS]/[FAIL] line per check. The
// completion marker TEST_ALL_PASSED is printed only when every check passed.
MESSAGES OFF

var $phase : Text
var $param : Text
var $checks : Collection
var $failed : Integer
var $seed : Object
var $lot : 4D.Entity
var $lot2 : 4D.Entity
var $buyer : 4D.Entity
var $reservation : 4D.Entity
var $result : Object
var $result2 : Object
var $result3 : Object
var $summary : Object
var $service : cs.ReservationService
var $expected : Real
var $total : Real
var $co2 : Real
var $i : Integer
var $ok : Boolean
var $detail : Text
var $weatherText : Text
var $parsed : Object
var $prefsFolder : 4D.Folder
var $prefs : cs.PreferencesService
var $loaded : Object
var $values : Object
var $tutorial : cs.TutorialService
var $steps : Collection
var $reportFile : 4D.File
var $out : 4D.Folder

$phase:="fresh"
If (Get database parameter(User param value; $param)=0)
	If ($param="reopen")
		$phase:="reopen"
	End if
End if
$checks:=New collection()
$service:=cs.ReservationService.new()

If ($phase="fresh")
	// 1. Clean first launch seeds the demonstration data.
	$seed:=cs.SeedService.new().ensure()
	TEST_Check($checks; "seed.first-launch"; ($seed.success && $seed.seeded); "success="+String($seed.success)+" seeded="+String($seed.seeded)+" "+$seed.error)
	$ok:=(ds.Lot.all().length=8) && (ds.Material.all().length=5) && (ds.Project.all().length=3) && (ds.Buyer.all().length=5) && (ds.Reservation.all().length=4) && (ds.Passport.all().length=1)
	TEST_Check($checks; "seed.counts"; $ok; "lots="+String(ds.Lot.all().length)+" reservations="+String(ds.Reservation.all().length)+" passports="+String(ds.Passport.all().length))

	// 2. A second launch changes nothing.
	$seed:=cs.SeedService.new().ensure()
	$ok:=($seed.success && (Not($seed.seeded)) && (ds.Lot.all().length=8) && (ds.Reservation.all().length=4))
	TEST_Check($checks; "seed.idempotent"; $ok; "second ensure seeded="+String($seed.seeded)+" lots="+String(ds.Lot.all().length))

	// 3. Acceptance lot: 2.4 t free before any reservation.
	$lot:=ds.Lot.query("lotNumber = :1"; "LOT-2026-0113").first()
	$buyer:=ds.Buyer.query("code = :1"; "BUY-001").first()
	If (($lot=Null) || ($buyer=Null))
		TEST_Check($checks; "acceptance.lookup"; False; "lot or buyer missing")
	Else
		TEST_Check($checks; "acceptance.free-before"; (Round($lot.availableTonnes; 3)=2.4); "free="+String($lot.availableTonnes))

		// 4. The acceptance reservation: 1.0 t of 2.4 t.
		$result:=$service.reserve($lot.ID; $buyer.ID; 1.0; "test-accept-1"; "acceptance test")
		TEST_Check($checks; "acceptance.reserve"; $result.success; "error="+$result.error+" reference="+$result.reference)
		$lot:=ds.Lot.get($lot.ID)
		TEST_Check($checks; "acceptance.free-after"; (Round($lot.availableTonnes; 3)=1.4); "free="+String($lot.availableTonnes))
		TEST_Check($checks; "acceptance.one-new-row"; (ds.Reservation.all().length=5); "reservations="+String(ds.Reservation.all().length))
		TEST_Check($checks; "acceptance.audit-row"; (ds.AuditEvent.query("entityRef = :1"; $result.reference).length=1); "audit rows for "+$result.reference)

		// 5. Repeating the same request (double click) returns the first reservation.
		$result2:=$service.reserve($lot.ID; $buyer.ID; 1.0; "test-accept-1"; "acceptance test")
		TEST_Check($checks; "idempotent.replay"; ($result2.success && $result2.replayed && ($result2.reservationID=$result.reservationID)); "replayed="+String($result2.replayed))
		TEST_Check($checks; "idempotent.no-duplicate"; (ds.Reservation.all().length=5); "reservations="+String(ds.Reservation.all().length))

		// 6. Over-allocation is refused and writes nothing.
		$result3:=$service.reserve($lot.ID; $buyer.ID; 3.0; "test-over-1"; "")
		$ok:=((Not($result3.success)) && (Position("Only 1.400 t"; $result3.error)>0) && (ds.Reservation.all().length=5) && (ds.AuditEvent.query("entityRef = :1"; "test-over-1").length=0))
		TEST_Check($checks; "limit.over-allocation-refused"; $ok; "error="+$result3.error)

		// 7. Invalid input is refused.
		$result3:=$service.reserve($lot.ID; $buyer.ID; 0; "test-zero-1"; "")
		TEST_Check($checks; "input.zero-refused"; ((Not($result3.success)) && (ds.Reservation.all().length=5)); "error="+$result3.error)
		$result3:=$service.reserve($lot.ID; $buyer.ID; -1; "test-negative-1"; "")
		TEST_Check($checks; "input.negative-refused"; ((Not($result3.success)) && (ds.Reservation.all().length=5)); "error="+$result3.error)
		$result3:=$service.reserve($lot.ID; $buyer.ID; 0.5; ""; "")
		TEST_Check($checks; "input.missing-key-refused"; ((Not($result3.success)) && (ds.Reservation.all().length=5)); "error="+$result3.error)
		$result3:=$service.reserve($lot.ID; 99999; 0.5; "test-nobuyer-1"; "")
		TEST_Check($checks; "input.unknown-buyer-refused"; ((Not($result3.success)) && (ds.Reservation.all().length=5)); "error="+$result3.error)

		// 8. A quarantined lot takes no reservations.
		$lot2:=ds.Lot.query("lotNumber = :1"; "LOT-2026-0110").first()
		$result3:=$service.reserve($lot2.ID; $buyer.ID; 0.1; "test-quarantine-1"; "")
		TEST_Check($checks; "status.quarantine-refused"; ((Not($result3.success)) && (Position("cannot take reservations"; $result3.error)>0)); "error="+$result3.error)

		// 9. Dispatch is allowed once; a dispatched reservation cannot change again.
		$reservation:=ds.Reservation.get($result.reservationID)
		$result3:=$service.dispatch($reservation.ID)
		TEST_Check($checks; "status.dispatch"; $result3.success; "error="+$result3.error)
		$result3:=$service.cancel($reservation.ID)
		TEST_Check($checks; "status.dispatched-is-terminal"; (Not($result3.success)); "error="+$result3.error)
		$lot:=ds.Lot.get($lot.ID)
		TEST_Check($checks; "status.dispatch-keeps-stock-out"; (Round($lot.availableTonnes; 3)=1.4); "free="+String($lot.availableTonnes))

		// 10. Cancelling releases the stock again.
		$lot2:=ds.Lot.query("lotNumber = :1"; "LOT-2026-0102").first()
		$result3:=$service.reserve($lot2.ID; $buyer.ID; 0.5; "test-cancel-1"; "to be cancelled")
		TEST_Check($checks; "cancel.reserve-before"; ($result3.success && (Round(ds.Lot.get($lot2.ID).availableTonnes; 3)=1.3)); "free="+String(ds.Lot.get($lot2.ID).availableTonnes))
		$result3:=$service.cancel($result3.reservationID)
		TEST_Check($checks; "cancel.releases-stock"; ($result3.success && (Round(ds.Lot.get($lot2.ID).availableTonnes; 3)=1.8)); "free="+String(ds.Lot.get($lot2.ID).availableTonnes))

		// 11. Passports: one per reservation, issued once, reprinted unchanged.
		var $passportService : cs.PassportService
		$passportService:=cs.PassportService.new()
		var $seedDispatched : 4D.Entity
		$seedDispatched:=ds.Reservation.query("reference = :1"; "RSV-2026-00002").first()
		$result3:=$passportService.issue($seedDispatched.ID)
		TEST_Check($checks; "passport.seed-reused"; ($result3.success && $result3.reused && ($result3.passportNumber="MP-2026-000001")); "number="+$result3.passportNumber)
		$result3:=$passportService.issue($result.reservationID)
		TEST_Check($checks; "passport.issue-reserved"; ($result3.success && (Not($result3.reused)) && (Position("MP-"; $result3.passportNumber)=1)); "number="+$result3.passportNumber)
		$result2:=$passportService.issue($result.reservationID)
		TEST_Check($checks; "passport.idempotent"; ($result2.success && $result2.reused && ($result2.passportNumber=$result3.passportNumber)); "number="+$result2.passportNumber)
		$result2:=$passportService.issue(ds.Reservation.query("reference = :1"; "RSV-2026-00003").first().ID)
		TEST_Check($checks; "passport.cancelled-refused"; (Not($result2.success)); "error="+$result2.error)

		// 12. Report totals equal sums computed directly from the records.
		$summary:=cs.ReportService.new().summary()
		$total:=0
		$co2:=0
		For each ($lot2; ds.Lot.all())
			$total:=$total+$lot2.quantityTonnes
			$expected:=ds.EmissionFactor.query("material.code = :1"; $lot2.material.code).first().kgCO2ePerTonne
			$co2:=$co2+($lot2.quantityTonnes*$expected)
		End for each
		TEST_Check($checks; "report.tonnes-total"; (Round($summary.tonnesTotal; 3)=Round($total; 3)); "report="+String($summary.tonnesTotal)+" direct="+String($total))
		TEST_Check($checks; "report.co2-total"; (Round($summary.co2AvoidedKg; 1)=Round($co2; 1)); "report="+String($summary.co2AvoidedKg)+" direct="+String($co2))
		$expected:=Round(ds.Reservation.query("status = :1"; "Reserved").sum("quantityTonnes"); 3)
		TEST_Check($checks; "report.reserved-total"; (Round($summary.tonnesReserved; 3)=$expected); "report="+String($summary.tonnesReserved)+" direct="+String($expected))
		$expected:=Round(ds.Reservation.query("status = :1"; "Dispatched").sum("quantityTonnes"); 3)
		TEST_Check($checks; "report.dispatched-total"; (Round($summary.tonnesDispatched; 3)=$expected); "report="+String($summary.tonnesDispatched)+" direct="+String($expected))
		TEST_Check($checks; "report.available-equals-stock-minus-held"; (Round($summary.tonnesAvailable; 3)=Round($summary.tonnesTotal-$summary.tonnesReserved-$summary.tonnesDispatched; 3)); "available="+String($summary.tonnesAvailable))

		// 13. Weather parsing: the stored Open-Meteo response from Rotterdam (fixture) gives known figures.
		$reportFile:=File("/RESOURCES/fixtures/open-meteo-forecast-rotterdam.json")
		$weatherText:=$reportFile.getText()
		$parsed:=cs.OpenMeteoClient.new().parse($weatherText)
		$ok:=($parsed.success && ($parsed.summary.days=7) && ($parsed.summary.dryDays=3) && (Round($parsed.summary.totalPrecipitationMm; 1)=38.4) && (Round($parsed.summary.maxTemperatureC; 1)=11.2))
		TEST_Check($checks; "api.parse-fixture"; $ok; "summary="+JSON Stringify($parsed.summary))
		$parsed:=cs.OpenMeteoClient.new().parse("{not json")
		TEST_Check($checks; "api.invalid-json-refused"; (Not($parsed.success)); "error="+$parsed.error)
		$parsed:=cs.OpenMeteoClient.new().parse("{\"daily\":{\"time\":[\"2026-12-27\"],\"precipitation_sum\":[1,2],\"temperature_2m_max\":[3]}}")
		TEST_Check($checks; "api.mismatched-series-refused"; (Not($parsed.success)); "error="+$parsed.error)
		$parsed:=cs.OpenMeteoClient.new().parse("{\"timezone\":\"x\"}")
		TEST_Check($checks; "api.missing-daily-refused"; (Not($parsed.success)); "error="+$parsed.error)

		// 14. Preferences: round trip in a scratch folder, invalid values refused, damaged file reported.
		$out:=Folder(fk database folder).folder("output")
		$prefsFolder:=$out.folder("prefs-test")
		$prefsFolder.delete(fk recursive)
		$prefs:=cs.PreferencesService.new($prefsFolder)
		$loaded:=$prefs.load()
		TEST_Check($checks; "prefs.defaults"; (($loaded.values.appearance="system") && ($loaded.warning="")); "appearance="+$loaded.values.appearance)
		$values:=OB Copy($loaded.values)
		$values.appearance:="dark"
		$values.landingPage:="dashboard"
		$values.accent:="green"
		$result3:=$prefs.save($values)
		$loaded:=$prefs.load()
		TEST_Check($checks; "prefs.round-trip"; ($result3.success && ($loaded.values.appearance="dark") && ($loaded.values.landingPage="dashboard")); "saved="+String($result3.success))
		$values.appearance:="neon"
		$result3:=$prefs.save($values)
		TEST_Check($checks; "prefs.invalid-refused"; (Not($result3.success)); "error="+$result3.error)
		$prefsFolder.file("preferences.json").setText("{damaged")
		$loaded:=$prefs.load()
		TEST_Check($checks; "prefs.damaged-warns"; (Position("could not be read"; $loaded.warning)>0); "warning="+$loaded.warning)

		// 15. Tutorial: six steps, clamped navigation, skip and restart.
		$tutorial:=cs.TutorialService.new()
		$steps:=$tutorial.steps()
		TEST_Check($checks; "tutorial.steps"; ($steps.length=6); "steps="+String($steps.length))
		$values:=$tutorial.restart($loaded.values)
		$values:=$tutorial.move($values; -1)
		TEST_Check($checks; "tutorial.clamps-start"; ($values.tutorialStep=1); "step="+String($values.tutorialStep))
		$values:=$tutorial.move($values; 1)
		TEST_Check($checks; "tutorial.next"; ($values.tutorialStep=2) && (Not($values.tutorialCompleted)); "step="+String($values.tutorialStep))
		$values:=$tutorial.skip($values)
		TEST_Check($checks; "tutorial.skip"; ($values.tutorialCompleted && ($values.tutorialStep=2)); "completed="+String($values.tutorialCompleted))
		$values:=$tutorial.restart($values)
		TEST_Check($checks; "tutorial.replay"; ((Not($values.tutorialCompleted)) && ($values.tutorialStep=1)); "step="+String($values.tutorialStep))
		$values:=$tutorial.move($values; 9)
		TEST_Check($checks; "tutorial.finishes"; ($values.tutorialCompleted && ($values.tutorialStep=6)); "step="+String($values.tutorialStep))

		// 16. Leave one marked reservation behind for the reopen phase.
		$result3:=$service.reserve($lot.ID; $buyer.ID; 0.2; "persist-check-1"; "written by the fresh phase")
		TEST_Check($checks; "persist.written"; $result3.success; "reference="+$result3.reference)
	End if
Else
	// Reopen phase: the rows of the fresh phase must still be there, and seeding must not repeat.
	$seed:=cs.SeedService.new().ensure()
	TEST_Check($checks; "reopen.seed-idempotent"; ($seed.success && (Not($seed.seeded)) && (ds.Lot.all().length=8)); "lots="+String(ds.Lot.all().length))
	$reservation:=ds.Reservation.query("requestKey = :1"; "persist-check-1").first()
	TEST_Check($checks; "reopen.persisted-reservation"; ($reservation#Null); "found="+String($reservation#Null))
	If ($reservation#Null)
		TEST_Check($checks; "reopen.persisted-status"; ($reservation.status="Reserved"); "status="+$reservation.status)
		$lot:=ds.Lot.get($reservation.lot.ID)
		TEST_Check($checks; "reopen.free-tonnage-after-restart"; (Round($lot.availableTonnes; 3)=1.2); "free="+String($lot.availableTonnes))
	End if
	$summary:=cs.ReportService.new().summary()
	TEST_Check($checks; "reopen.report-readable"; ($summary.lotCount=8); "lots="+String($summary.lotCount))
End if

// Count failures and write the report
$failed:=0
For each ($values; $checks)
	If (Not($values.passed))
		$failed:=$failed+1
	End if
End for each
var $report : Object
$report:=New object("phase"; $phase; "checks"; $checks.length; "failed"; $failed; "passed"; ($failed=0); "items"; $checks)
Folder(fk database folder).folder("output").create()
File("/PACKAGE/output/acceptance-"+$phase+".json").setText(JSON Stringify($report; *))
If ($failed=0)
	LOG EVENT(Into system standard outputs; "TEST_ALL_PASSED "+$phase+" checks="+String($checks.length)+Char(Line feed))
Else
	LOG EVENT(Into system standard outputs; "TEST_FAILED "+$phase+" failed="+String($failed)+Char(Line feed))
End if
QUIT 4D
