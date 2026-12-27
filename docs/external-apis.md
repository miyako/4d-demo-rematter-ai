# External APIs

## Open-Meteo forecast (used)

- Purpose: planning weather windows for demolition and transport. The forecast is shown per project on the
  Dashboard and stored with its provenance.
- Endpoint: `https://api.open-meteo.com/v1/forecast`
- Parameters: `latitude`, `longitude` (from the project), `daily=precipitation_sum,temperature_2m_max`,
  `timezone=auto`, `forecast_days=7`. No API key is used.
- Terms: Open-Meteo documents free access for non-commercial use with a fair-use limit and attribution.
  Check the current terms before any commercial deployment. ReMatter makes one request per explicit user
  action and does not poll.
- Fields used: `daily.time`, `daily.precipitation_sum`, `daily.temperature_2m_max`, `timezone`.
- Derived figures: number of days, dry days (precipitation below 1 mm), total precipitation (mm), maximum
  temperature (°C), first and last date.

### Client behaviour

- The built-in 4D HTTP client (`4D.HTTPRequest`) with a 15 second timeout and `dataType` `text`.
- Status 200 is required. Other statuses, or no response, are reported with a message that names the cause.
- The body is parsed with `JSON Parse` inside a `Try` block. Malformed JSON, a missing `daily` block, series of
  different lengths and non-numeric values are each refused with their own message.
- Nothing is invented. A failed call stores a snapshot with status `error` and the message; the project keeps
  its last good `weatherCheckedAt` value.

### Provenance

Every call writes an `ExternalSnapshot` row: provider, subject (`project:<code>`), retrieval time,
source URL, status, summary JSON and error message. The Dashboard shows the most recent successful row.

### Offline behaviour

Business records never depend on the API. Without a network connection the operator still reserves,
dispatches, cancels and issues passports; only the forecast is unavailable.

### Tests

- `TEST_Run` parses a stored response (`Resources/fixtures/open-meteo-forecast-rotterdam.json`, retrieved
  2026-12-27 for Rotterdam) and checks the figures, plus three invalid responses.
- `TEST_Weather` makes one live request from the 4D runtime and stores the snapshot. Its result is in
  `docs/evidence/final-weather-live.json`.
- `TEST_Failures` covers the error branches: an HTTP 400 from the real API (latitude 999, which the API rejects),
  no network (a closed local port, reported as "No response"), and a failed forecast stored with its error while
  the last good forecast stays and the project's check time is unchanged.

## Not used

- OpenStreetMap / Nominatim: geocoding of site addresses was in the brief but is deferred. Project
  coordinates are public city centres stored in the seed data.
- Public environmental conversion datasets: the emission factors in the demonstration are labelled
  placeholders (`sourceName` = "Illustrative placeholder"). Replace them with an approved dataset before any
  reporting use.
