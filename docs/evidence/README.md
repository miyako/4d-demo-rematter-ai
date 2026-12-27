# Evidence index

Tested source: commit `5207731` (the `Project/` folder). Later commits add documentation, evidence and the
site only; they do not change `Project/`. Files prefixed `final-` are the last run for the tested source.
Files prefixed `runtime-` are captures of the running 4D GUI from the same source. Earlier failed runs are
described in the attempts table below; their raw logs were not kept.

Every headless gate ran with `--skip-onstartup`, so the On Startup database method never ran.

## Gates

| Gate | Command (run on a disposable copy, never on the repository) | Result | Files |
|---|---|---|---|
| 1. Compile | tool4d `--startup-method=COMPILE_Check --dataless --skip-onstartup` | `success: true`, 0 errors, 0 warnings | `final-compile.json`, `final-compile.stderr.txt` |
| 2. Acceptance on fresh data | tool4d `--startup-method=TEST_Run --data <new>.4DD --create-data --skip-onstartup` | 45 of 45 checks passed | `final-acceptance-fresh.json`, `final-acceptance-fresh.log` |
| 3. Close and reopen | same data file, second process with `--user-param=reopen` | 5 of 5 checks passed | `final-acceptance-reopen.json`, `final-acceptance-reopen.log` |
| 4. Failure paths | tool4d `--startup-method=TEST_Failures --data <new>.4DD --create-data --skip-onstartup` | 45 of 45 checks passed (run twice) | `final-failures.json`, `final-failures.log` |
| 5. Printed documents | tool4d `--startup-method=TEST_PDF` | both documents written; one A4 page each (checked by text extraction and rendering) | `../samples/passport-MP-2026-000001.pdf`, `../samples/inventory-summary.pdf`, `final-pdf.log` |
| 6. Live external request | tool4d `--startup-method=TEST_Weather` | one request to Open-Meteo; 7 days, 2 dry days; stored with URL and time | `final-weather-live.json`, `final-weather-live.log` |
| 7. First window and states | real 4D GUI, window captured by process id with `screencapture -l` | five windows captured with their data | `runtime-workspace.png`, `runtime-dashboard.png`, `runtime-reservation.png`, `runtime-tutorial.png`, `runtime-preferences.png` |

## What the acceptance checks cover (gate 2)

- Seed: first launch, counts, and a second launch that changes nothing.
- Reservation: the acceptance path (2.4 t free, reserve 1.0 t, 1.4 t left, one audit row), idempotent replay,
  over-allocation refused, zero, negative, missing key and unknown buyer refused, quarantined lot refused.
- Status: dispatch once, dispatched is final, cancel releases stock.
- Passport: seeded passport reused, one passport per reservation, idempotent issue, cancelled refused.
- Report: totals, CO2e, reserved, dispatched and available equal the sums computed from the records.
- External data parsing: a stored Open-Meteo response, plus invalid JSON, mismatched series and a missing block.
- Preferences: defaults, round trip in a scratch folder, invalid value refused, damaged file warns.
- Tutorial: six steps, clamped navigation, skip, restart, finish.
- Reopen (gate 3): the reservation written in the fresh phase is still there with the expected free tonnage.

## What the failure-path checks cover (gate 4)

Failures are injected through the `faultPoint` seam of the transactional services, which only the test sets.
Each injected failure is a thrown error, so the Catch branch of the transaction runs. Every case then checks
that nothing partial remains, that no transaction stays open, and that a retry succeeds exactly once.

- Rollback after partial writes: reservation after its first save; reservation after its reference was
  written, before the audit row; status change before the audit row; passport after its first save; passport
  before the audit row. The Catch message ("unexpected error") proves the branch ran.
- Seed rollback: a failure after the lots leaves an empty database with no seed marker; the retry seeds it in full.
- Records that do not exist: a missing lot or reservation is refused and nothing is created. A missing buyer is
  refused in gate 2.
- Preferences: a folder that cannot be created is reported with the file it could not write.
- Open-Meteo: an HTTP 400 from the real API (latitude 999, which the API rejects) is reported with its status; no
  network (a closed local port, status 0) is reported as no response.
- Weather: a failed call is stored with its error; the last good forecast and the project's check time are kept;
  an HTTP error is stored with its message.

## Not covered by any gate

- No button, menu item or list selection is executed. The GUI captures show the opening state of five windows.
- The On Startup database method (every gate uses `--skip-onstartup`).
- Startup variants: Dashboard as landing page; seed-failure and damaged-preferences messages shown in a window.
- Lock conflicts between users, concurrency, data volume beyond the demo seed.
- The failed weather-snapshot save, a failed print job, and the Catch branch inside the forecast client.
- Windows, other 4D builds, the 4dlsp validator, printing on paper, a fresh git clone.

## Attempts that failed before the final run

| Attempt | What failed | Fix |
|---|---|---|
| Compile 1 | `ReservationService` called its own helper without `This.` (syntax error) | `This._changeStatus(...)` |
| Acceptance 1 | `JSON Parse` raised an error on malformed text and ended the run with exit code 0 and no marker | `Try`/`Catch` around the parse; the completion marker is required |
| Acceptance 2 | Date text included a time part (`2026-12-27T00:00:00`) | Explicit day helper |
| Printing 1 | Printer form showed labels only: `Form` data did not reach the form under tool4d | Bind the form to process variables set before printing |
| Printing 2 | Two documents in one process wrote into the same file | One printing job per document |
| Printing 3 | `Storage` values rejected (not shared objects); printing inside a job cannot use `Use (Storage)` | Shared copy only, set before the job; then replaced by process variables |
| Printing 4 | Text objects bound to values still printed their static text | Input objects bound to process variables print correctly |
| Weather 1 | Request returned HTTP 400: `String(lat; "0.0000")` printed `<<<<<<` for two integer digits | Picture `#0.0000` |
| Timestamps | `String(Current date; ISO date)` added a time part, so the value read `…T00:00:00T09:10:12` | `App_Stamp` and `App_Day` helpers |
| Preferences | Object drop-downs are 0-based; defaults showed one item to the right | Index base corrected in `PREF_*` and `RES_*` |
| Reservation dialog | Default buyer showed the second item for the same reason | Same fix |
| Failure suite 1 | 41 of 42 passed: the check compared `String(Null)` with empty text, but 4D returns `"null"` | The check tests for Null; the product code was right (the check time was correctly left unset) |
