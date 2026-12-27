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

- No synthetic clicks or GUI click-through. The windows were captured in their opened states, and the
  actions are verified through the services and the acceptance tests, not by pressing buttons.
- Compiled-mode checks were done for the whole project (`Compile project`, both targets). Other 4D builds and
  Windows were not tested.
- Concurrency was not stress-tested. Locks are used, but the behaviour with several users on one data file
  has not been measured.
- The printed PDFs were checked by text extraction and by rendering one page each. They were not printed on
  paper.
- The fresh-clone reproduction (clone, open, run with no existing data file) was prepared by design
  (the seed is code, not a committed data file) but was not executed as a separate clone.

## Known issues and workarounds

- Printer forms: values reach the page through process variables and input objects, not through the form
  method, because tool4d does not deliver the printing event context. In the 4D IDE the same design is expected
  to work; this has not been checked there.
- The Workspace starts on the first lot. Reservation dialogs use a request key; a cancelled dialog creates
  nothing.
- Date and time formatting uses 4D's ISO patterns through `App_Stamp` and `App_Day`, because `ISO date` adds
  a time part in 4D 21 when given a date value.

## Data

- All business data is synthetic and English. The seed uses fictitious buyers, lots and reservations; the
  project locations are public city centres.
- The seed passport and the seed reservations use dates relative to the day the database is created.
