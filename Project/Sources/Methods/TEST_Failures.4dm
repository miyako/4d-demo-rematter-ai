//%attributes = {"invisible":true}
// Acceptance gate 5: failure paths. Runs on its own empty data file (--data ... --create-data).
//
// - Injects failures through the faultPoint seam of the transactional services. The seam is a test-only
//   property; the application never sets it. Each injected failure is a thrown error, so the Catch branch of
//   the transaction runs, and the check confirms that nothing partial remains and that no transaction stays open.
// - Checks the business refusals for records that do not exist.
// - Checks the Open-Meteo error branches: an HTTP 400 from the real API (the latitude is outside the range the
//   API accepts) and "no network" (a closed local port).
// - Checks that a failed forecast is stored with its error and leaves the last good forecast in place.
//
// Output: /PACKAGE/output/failures.json and one [PASS]/[FAIL] line per check. The completion marker
// TEST_FAILURES_PASSED is printed only when every check passed.
MESSAGES OFF

var $checks : Collection
var $item : Object
var $failed : Integer
var $report : Object
var $seedService : cs.SeedService
var $seed : Object
var $service : cs.ReservationService
var $passportService : cs.PassportService
var $result : Object
var $lot : 4D.Entity
var $buyer : 4D.Entity
var $reservation : 4D.Entity
var $project : 4D.Entity
var $badProject : 4D.Entity
var $snapshot : 4D.Entity
var $badSnapshot : 4D.Entity
var $badMessage : Text
var $latestTime : Text
var $status : Object
var $client : cs.OpenMeteoClient
var $weather : cs.WeatherService
var $latest : 4D.Entity
var $prefs : cs.PreferencesService
var $prefsFolder : 4D.Folder
var $blocker : 4D.File
var $values : Object
var $prefsResult : Object
var $before : Integer
var $auditBefore : Integer
var $passportBefore : Integer
var $availBefore : Real
var $key : Text

$checks:=New collection()

// 1. Seed rollback: a failure after the lots were written leaves an empty database and no marker.
$seedService:=cs.SeedService.new()
$seedService.faultPoint:="seed-after-lots"
$seed:=$seedService.ensure()
TEST_Check($checks; "seed.rollback-reported"; ((Not($seed.success)) && (Position("left unchanged"; $seed.error)>0)); "error="+$seed.error)
TEST_Check($checks; "seed.rollback-no-materials"; (ds.Material.all().length=0); "materials="+String(ds.Material.all().length))
TEST_Check($checks; "seed.rollback-no-lots"; (ds.Lot.all().length=0); "lots="+String(ds.Lot.all().length))
TEST_Check($checks; "seed.rollback-no-marker"; (ds.AppState.all().length=0); "markers="+String(ds.AppState.all().length))
TEST_Check($checks; "seed.rollback-no-open-transaction"; (Not(In transaction)); "")
$seedService:=cs.SeedService.new()
$seed:=$seedService.ensure()
TEST_Check($checks; "seed.retry-after-rollback"; ($seed.success && $seed.seeded && (ds.Lot.all().length=8)); "lots="+String(ds.Lot.all().length))

$lot:=ds.Lot.query("lotNumber = :1"; "LOT-2026-0113").first()
$buyer:=ds.Buyer.query("code = :1"; "BUY-001").first()

// 2. Reservation: a failure after the reservation row was saved leaves no row, no audit row and the same free tonnage.
$key:="fail-reserve-1"
$before:=ds.Reservation.all().length
$auditBefore:=ds.AuditEvent.all().length
$availBefore:=Round(ds.Lot.get($lot.ID).availableTonnes; 3)
$service:=cs.ReservationService.new()
$service.faultPoint:="reserve-after-first-save"
$result:=$service.reserve($lot.ID; $buyer.ID; 1.0; $key; "failure test")
TEST_Check($checks; "reserve.after-first-save-reported"; ((Not($result.success)) && (Position("unexpected error"; $result.error)>0)); "error="+$result.error)
TEST_Check($checks; "reserve.after-first-save-no-row"; ((ds.Reservation.all().length=$before) && (ds.Reservation.query("requestKey = :1"; $key).length=0)); "reservations="+String(ds.Reservation.all().length))
TEST_Check($checks; "reserve.after-first-save-no-audit"; (ds.AuditEvent.all().length=$auditBefore); "audit="+String(ds.AuditEvent.all().length))
TEST_Check($checks; "reserve.after-first-save-stock-unchanged"; (Round(ds.Lot.get($lot.ID).availableTonnes; 3)=$availBefore); "free="+String(ds.Lot.get($lot.ID).availableTonnes))
TEST_Check($checks; "reserve.after-first-save-no-open-transaction"; (Not(In transaction)); "")
$service:=cs.ReservationService.new()
$result:=$service.reserve($lot.ID; $buyer.ID; 1.0; $key; "failure test")
TEST_Check($checks; "reserve.retry-creates-one"; ($result.success && (Not($result.replayed)) && (ds.Reservation.query("requestKey = :1"; $key).length=1) && (ds.Reservation.all().length=($before+1))); "reference="+$result.reference)

// 3. Reservation: a failure after the reference was written, before the audit row, leaves no reservation.
$key:="fail-reserve-2"
$before:=ds.Reservation.all().length
$auditBefore:=ds.AuditEvent.all().length
$service:=cs.ReservationService.new()
$service.faultPoint:="reserve-before-audit"
$result:=$service.reserve($lot.ID; $buyer.ID; 0.1; $key; "failure test")
TEST_Check($checks; "reserve.before-audit-reported"; ((Not($result.success)) && (Position("unexpected error"; $result.error)>0)); "error="+$result.error)
TEST_Check($checks; "reserve.before-audit-no-row"; ((ds.Reservation.all().length=$before) && (ds.Reservation.query("requestKey = :1"; $key).length=0)); "reservations="+String(ds.Reservation.all().length))
TEST_Check($checks; "reserve.before-audit-no-audit"; (ds.AuditEvent.all().length=$auditBefore); "audit="+String(ds.AuditEvent.all().length))
TEST_Check($checks; "reserve.before-audit-no-open-transaction"; (Not(In transaction)); "")
$service:=cs.ReservationService.new()
$result:=$service.reserve($lot.ID; $buyer.ID; 0.1; $key; "failure test")
TEST_Check($checks; "reserve.before-audit-retry-creates-one"; ($result.success && (ds.Reservation.query("requestKey = :1"; $key).length=1) && (ds.Reservation.all().length=($before+1))); "reference="+$result.reference)

// 4. Status change: a failure before the audit row leaves the reservation Reserved, then the retry dispatches it.
$reservation:=ds.Reservation.query("requestKey = :1"; "fail-reserve-1").first()
$auditBefore:=ds.AuditEvent.all().length
$service:=cs.ReservationService.new()
$service.faultPoint:="status-before-audit"
$result:=$service.dispatch($reservation.ID)
$reservation.reload()
TEST_Check($checks; "status.before-audit-reported"; ((Not($result.success)) && (Position("unexpected error"; $result.error)>0)); "error="+$result.error)
TEST_Check($checks; "status.before-audit-still-reserved"; ($reservation.status="Reserved"); "status="+$reservation.status)
TEST_Check($checks; "status.before-audit-no-audit"; (ds.AuditEvent.all().length=$auditBefore); "audit="+String(ds.AuditEvent.all().length))
TEST_Check($checks; "status.before-audit-no-open-transaction"; (Not(In transaction)); "")
$service:=cs.ReservationService.new()
$result:=$service.dispatch($reservation.ID)
$reservation.reload()
TEST_Check($checks; "status.retry-dispatches"; ($result.success && ($reservation.status="Dispatched")); "status="+$reservation.status)

// 5. Passport: a failure after the first save leaves no passport; the retry issues exactly one.
$reservation:=ds.Reservation.query("requestKey = :1"; "fail-reserve-2").first()
$passportBefore:=ds.Passport.all().length
$auditBefore:=ds.AuditEvent.all().length
$passportService:=cs.PassportService.new()
$passportService.faultPoint:="passport-after-first-save"
$result:=$passportService.issue($reservation.ID)
TEST_Check($checks; "passport.after-first-save-reported"; ((Not($result.success)) && (Position("unexpected error"; $result.error)>0)); "error="+$result.error)
TEST_Check($checks; "passport.after-first-save-no-row"; ((ds.Passport.all().length=$passportBefore) && (ds.Passport.query("reservationID = :1"; $reservation.ID).length=0)); "passports="+String(ds.Passport.all().length))
TEST_Check($checks; "passport.after-first-save-no-open-transaction"; (Not(In transaction)); "")
$passportService:=cs.PassportService.new()
$result:=$passportService.issue($reservation.ID)
TEST_Check($checks; "passport.retry-issues-one"; ($result.success && (Not($result.reused)) && (ds.Passport.query("reservationID = :1"; $reservation.ID).length=1) && (Position("MP-"; $result.passportNumber)=1)); "number="+$result.passportNumber)

// 6. Passport: a failure before the audit row leaves no passport (the reservation is already dispatched).
$reservation:=ds.Reservation.query("requestKey = :1"; "fail-reserve-1").first()
$passportBefore:=ds.Passport.all().length
$auditBefore:=ds.AuditEvent.all().length
$passportService:=cs.PassportService.new()
$passportService.faultPoint:="passport-before-audit"
$result:=$passportService.issue($reservation.ID)
TEST_Check($checks; "passport.before-audit-reported"; ((Not($result.success)) && (Position("unexpected error"; $result.error)>0)); "error="+$result.error)
TEST_Check($checks; "passport.before-audit-no-row"; ((ds.Passport.all().length=$passportBefore) && (ds.Passport.query("reservationID = :1"; $reservation.ID).length=0)); "passports="+String(ds.Passport.all().length))
TEST_Check($checks; "passport.before-audit-no-audit"; (ds.AuditEvent.all().length=$auditBefore); "audit="+String(ds.AuditEvent.all().length))
TEST_Check($checks; "passport.before-audit-no-open-transaction"; (Not(In transaction)); "")

// 7. Records that do not exist are refused and nothing is created.
$service:=cs.ReservationService.new()
$result:=$service.reserve(9999; $buyer.ID; 0.5; "fail-unknown-lot"; "")
TEST_Check($checks; "reserve.unknown-lot-refused"; ((Not($result.success)) && (Position("no longer exists"; $result.error)>0) && (ds.Reservation.query("requestKey = :1"; "fail-unknown-lot").length=0)); "error="+$result.error)
$result:=$service.dispatch(9999)
TEST_Check($checks; "status.unknown-reservation-refused"; ((Not($result.success)) && (Position("no longer exists"; $result.error)>0)); "error="+$result.error)
$passportService:=cs.PassportService.new()
$result:=$passportService.issue(9999)
TEST_Check($checks; "passport.unknown-reservation-refused"; ((Not($result.success)) && (Position("no longer exists"; $result.error)>0)); "error="+$result.error)

// 8. Preferences: a folder that cannot be created is reported with the file it could not write, not hidden.
$blocker:=Folder(fk database folder).file("prefs-blocker.txt")
$blocker.setText("this file blocks the preferences folder")
$prefsFolder:=Folder(fk database folder).folder("prefs-blocker.txt").folder("ReMatter")
$prefs:=cs.PreferencesService.new($prefsFolder)
$values:=$prefs.defaults()
$prefsResult:=$prefs.save($values)
TEST_Check($checks; "prefs.write-failure-reported"; ((Not($prefsResult.success)) && (Position("could not be written"; $prefsResult.error)>0)); "error="+$prefsResult.error)

// 9. Open-Meteo: an HTTP error from the real API is reported with its status; no forecast is returned.
$client:=cs.OpenMeteoClient.new()
$result:=$client.forecast(999; 4.4777)
TEST_Check($checks; "api.http-400-reported"; (($result.success=False) && ($result.httpStatus=400) && (Position("HTTP 400"; $result.error)>0)); "status="+String($result.httpStatus)+" error="+$result.error)

// 10. Open-Meteo: no network (a closed local port) is reported as no response.
$client:=cs.OpenMeteoClient.new()
$client.baseURL:="http://127.0.0.1:9/v1/forecast"
$result:=$client.forecast(51.9244; 4.4777)
TEST_Check($checks; "api.no-network-reported"; (($result.success=False) && ($result.httpStatus=0) && (Position("No response"; $result.error)>0)); "status="+String($result.httpStatus)+" error="+$result.error)

// 11. Weather: a failed call is stored with its error; the last good forecast and the project's check time stay.
$project:=ds.Project.query("code = :1"; "DEM-2026-014").first()
$snapshot:=ds.ExternalSnapshot.new()
$snapshot.provider:="Open-Meteo"
$snapshot.subjectKey:="project:DEM-2026-014"
$snapshot.retrievedAt:="2026-01-01T00:00:00"
$snapshot.status:="ok"
$snapshot.summaryJSON:="{\"days\":7,\"dryDays\":3}"
$snapshot.sourceURL:="(test fixture: known good forecast)"
$snapshot.errorMessage:=""
$status:=$snapshot.save()
TEST_Check($checks; "weather.known-good-seeded"; $status.success; "")
$weather:=cs.WeatherService.new()
$weather.baseURL:="http://127.0.0.1:9/v1/forecast"
$result:=$weather.refresh($project.ID)
TEST_Check($checks; "weather.no-network-reported"; ((Not($result.success)) && (Position("No response"; $result.error)>0)); "error="+$result.error)
TEST_Check($checks; "weather.no-network-stored-as-error"; (ds.ExternalSnapshot.query("subjectKey = :1 and status = :2"; "project:DEM-2026-014"; "error").length=1); "error rows="+String(ds.ExternalSnapshot.query("subjectKey = :1 and status = :2"; "project:DEM-2026-014"; "error").length))
$latest:=cs.WeatherService.new().latest($project.ID)
$latestTime:=""
If ($latest#Null)
	$latestTime:=$latest.retrievedAt
End if
TEST_Check($checks; "weather.last-good-kept"; (($latest#Null) && ($latestTime="2026-01-01T00:00:00")); "latest="+$latestTime)
$project.reload()
TEST_Check($checks; "weather.checked-at-unchanged"; ((Value type($project.weatherCheckedAt)=Is null) || ($project.weatherCheckedAt="")); "checkedAt is still empty")

// 12. Weather: an HTTP error from the real API is stored with its message (test project with an invalid latitude).
$badProject:=ds.Project.new()
$badProject.code:="TEST-LAT999"
$badProject.name:="Failure test site"
$badProject.siteCity:="Test"
$badProject.latitude:=999
$badProject.longitude:=4.5
$badProject.status:="Planned"
$badProject.startDate:=Current date
$status:=$badProject.save()
TEST_Check($checks; "weather.bad-project-saved"; $status.success; "")
$weather:=cs.WeatherService.new()
$result:=$weather.refresh($badProject.ID)
TEST_Check($checks; "weather.http-400-reported"; ((Not($result.success)) && (Position("HTTP 400"; $result.error)>0)); "error="+$result.error)
$badSnapshot:=ds.ExternalSnapshot.query("subjectKey = :1 and status = :2"; "project:TEST-LAT999"; "error").first()
$badMessage:=""
If ($badSnapshot#Null)
	$badMessage:=$badSnapshot.errorMessage
End if
TEST_Check($checks; "weather.http-400-stored"; ((ds.ExternalSnapshot.query("subjectKey = :1 and status = :2"; "project:TEST-LAT999"; "error").length=1) && (Position("HTTP 400"; $badMessage)>0)); "stored="+$badMessage)

// 13. Nothing above may leave a transaction open.
TEST_Check($checks; "all.no-open-transaction"; (Not(In transaction)); "")

$failed:=0
For each ($item; $checks)
	If (Not($item.passed))
		$failed:=$failed+1
	End if
End for each
$report:=New object("suite"; "failures"; "checks"; $checks.length; "failed"; $failed; "passed"; ($failed=0); "items"; $checks)
Folder(fk database folder).folder("output").create()
File("/PACKAGE/output/failures.json").setText(JSON Stringify($report; *))
If ($failed=0)
	LOG EVENT(Into system standard outputs; "TEST_FAILURES_PASSED checks="+String($checks.length)+Char(Line feed))
Else
	LOG EVENT(Into system standard outputs; "TEST_FAILURES_FAILED failed="+String($failed)+Char(Line feed))
End if
QUIT 4D
