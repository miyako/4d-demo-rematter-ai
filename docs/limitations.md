# Limitations and deferred scope

## Not implemented

- Authentication, user roles and audit by user. `roles.json` keeps the database open, as the 4D baseline
  does; the audit actor is always `operator`.
- Applying the Appearance, Accent colour and Density preferences to the windows. They are stored and validated.
- Charts and visual analytics. The dashboard uses KPI tiles and tables.
- Search history, saved searches and faceted filters beyond a single text search.
- Localisation: the interface strings are English literals in the forms and methods. They are not yet in
  XLIFF resources, so the localisation path has not been tested.
- Invoicing, transport documents and certificates beyond the two printed documents.
- Weighbridge or scale integration, barcode or RFID input.
- OpenStreetMap geocoding (see [external-apis.md](external-apis.md)).
- Emission factors from an approved public dataset. The shipped values are placeholders.
- A Hero animation, a Web Area and any other browser-based element. The application is native throughout.

## Verification not performed

- **Buttons, menus and list selections.** No test runs a button, menu item or list-selection handler. The
  services behind them are tested. The glue methods (`WS_*`, `RES_*`, `DASH_*`, `PREF_*`, `TUT_*` and the object
  methods) are not, except On Load, which ran when the windows were opened for the screenshots.
- **The On Startup database method.** Every gate ran with `--skip-onstartup`, so the On Startup method never
  ran. The GUI runs call the start method directly.
- **Startup variants.** The Dashboard as landing page, a seed failure shown in a window, and a damaged-preferences
  warning shown in a window are not tested.
- **Failure paths, partly covered.** `TEST_Failures` tests the rollbacks after partial writes (reservation,
  status change and passport), the Catch branches of those transactions, seed rollback, missing records, an
  unwritable preferences folder, an HTTP 400 from Open-Meteo, and no network. Still untested: lock conflicts
  between users, a failed weather-snapshot save, a failed print job, and the Catch branch inside the forecast
  client.
- **Concurrency.** Not stress-tested. Locks are used, but several users on one data file have not been measured.
- **Other environments.** Only 4D 21.3 LTS build 100719 on macOS was used. Windows and other builds were not
  tested. The 4dlsp validator was not run; the real compile was the syntax check.
- **Printed output.** The PDFs were checked by text extraction and by rendering one page each. They were not
  printed on paper. The PDF gate checks only that the calls succeed.
- **Fresh clone.** The seed is code, so no data file is committed, but a separate clone was not run.

## Known issues and workarounds

- Printer forms: values reach the page through process variables and input objects, not through the form
  method, because tool4d does not deliver the printing event context. In the 4D IDE the same design is expected
  to work; this has not been checked there.
- The Workspace starts on the first lot. Reservation dialogs use a request key; a cancelled dialog creates
  nothing.
- Date and time formatting uses 4D's ISO patterns through `App_Stamp` and `App_Day`, because `ISO date` adds
  a time part in 4D 21 when given a date value.
- `String(Null)` returns the text `"null"` in 4D 21. Code and tests must test for Null directly.

## Data

- All business data is synthetic and English. The seed uses fictitious buyers, lots and reservations; the
  project locations are public city centres.
- The seed passport and the seed reservations use dates relative to the day the database is created.
