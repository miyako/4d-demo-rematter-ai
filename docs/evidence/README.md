# Evidence index

Results for the commit that contains this file (the tested source is the commit named in the README's
build log). Files prefixed `final-` are the last successful run for the tested source. Files prefixed
`runtime-` are captures of the running 4D GUI. Earlier, failed runs are described in the attempts table and
in `TRIAL-NOTES.md`; their raw logs were not kept.

## Gates

| Gate | Command (run on a disposable copy) | Result | Files |
|---|---|---|---|
| 1. Compile | tool4d `--startup-method=COMPILE_Check --dataless --skip-onstartup` | `success: true`, 0 errors, 0 warnings | `final-compile.json`, `final-compile.stderr.txt` (empty after filtering the index-build lines) |
| 2. Acceptance on fresh data | tool4d `--startup-method=TEST_Run --data <new>.4DD --create-data --skip-onstartup` | 45 of 45 checks passed; marker `TEST_ALL_PASSED fresh checks=45` | `final-acceptance-fresh.json`, `final-acceptance-fresh.log` |
| 2b. Close and reopen | same data file, second process with `--user-param=reopen` | 5 of 5 checks passed; marker `TEST_ALL_PASSED reopen checks=5` | `final-acceptance-reopen.json`, `final-acceptance-reopen.log` |
| 3. Printed documents | tool4d `--startup-method=TEST_PDF` | Passport and summary written; one A4 page each | `../samples/passport-MP-2026-000001.pdf`, `../samples/inventory-summary.pdf`, `final-pdf.log` |
| 4. Live external request | tool4d `--startup-method=TEST_Weather` | One request to Open-Meteo; 7 days, 3 dry days; snapshot stored with URL and time | `final-weather-live.json`, `final-weather-live.log` |
| 5. First window and states | Real 4D GUI (not headless) from a disposable copy; window captured by process id with `screencapture -l` | Five windows captured with their data | `runtime-workspace.png`, `runtime-dashboard.png`, `runtime-reservation.png`, `runtime-tutorial.png`, `runtime-preferences.png` |

## What the acceptance checks cover

- Seed: first launch, counts, second launch changes nothing.
- Reservation: the acceptance path (2.4 t free, reserve 1.0 t, 1.4 t left, one audit row), idempotent replay,
  over-allocation refused, zero, negative, missing key and unknown buyer refused, quarantined lot refused.
- Status: dispatch once, dispatched is final, cancel releases stock.
- Passport: seeded passport reused, one passport per reservation, idempotent issue, cancelled refused.
- Report: totals, CO2e, reserved, dispatched and available equal the sums computed from the records.
- External data parsing: a stored Open-Meteo response, plus invalid JSON, mismatched series and a missing block.
- Preferences: defaults, round trip in a scratch folder, invalid value refused, damaged file warns.
- Tutorial: six steps, clamped navigation, skip, restart, finish.
- Reopen: the reservation written in the fresh phase is still there with the expected free tonnage.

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
