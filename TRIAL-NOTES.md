# Trial card and notes: ReMatter 4D back-office MVP

Trial ID: `REMATTER-01`. Self-timed: no external controller ran, so this is not a controller-enforced,
hard-limited trial. The 240-minute budget was tracked against the wall clock.

## Result

- Status: **complete for the core workflow and the gates listed in README.md**. Not production-ready.
- Tested source: commit `5207731` (the `Project/` folder). The commits after it add documentation, evidence and
  the site only; they do not change `Project/`.
- Gates on `5207731`: compile 0 errors and 0 warnings; fresh acceptance 45 of 45; close and reopen 5 of 5;
  failure paths 45 of 45 (run twice); printed documents (one A4 page each); one live Open-Meteo request; five GUI
  windows captured at their opening state.
- Not done: no test presses a button, uses a menu item or changes a list selection. The On Startup database
  method never ran (every gate used `--skip-onstartup`). Startup variants, concurrency, data volume beyond the
  demo seed, Windows and other 4D builds, the 4dlsp validator, printing on paper, and the user and 4D developer
  review (none has taken place) are also untested.

## Brief and acceptance result (as written before the build, with corrections)

- Brief: [BRIEF.md](BRIEF.md), ReMatter, a circular construction-materials exchange.
- Observable acceptance result, tested by `TEST_Run`:
  1. On a clean first launch the Workspace opens with synthetic lots and their free tonnage.
     **Correction:** no gate runs the On Startup method, because every gate uses `--skip-onstartup`. The first
     launch was seen only in GUI runs that call the start method directly.
  2. Reserving 1.0 t of LOT-2026-0113 (2.4 t free) leaves 1.4 t free, creates one reservation and one audit row.
  3. Requesting 3.0 t is refused with the free quantity in the message; nothing is written.
  4. A second launch does not duplicate seeded rows; reopened data is correct.
  5. A reserved lot yields a material passport PDF from persisted data.
  6. Dashboard totals equal the sums computed from the records.
- Failure paths, tested by `TEST_Failures`: a failure after partial writes rolls back completely; the transaction
  Catch branches run; seed rollback leaves an empty database; a missing record is refused; an HTTP 400 and no
  network are reported; a failed forecast is stored with its error.

## Operator, workflow and deferred scope

- Operator: a yard and inventory coordinator. Daily work: see free lots, reserve for buyers, dispatch or cancel,
  issue passports, report reuse impact.
- Actual user: the repository owner. 4D developer reviewer: none yet.
- Deferred: authentication and roles, scale or weighbridge integration, invoicing, an approved emission-factor
  dataset, OpenStreetMap geocoding, charts, saved searches, applying appearance preferences, XLIFF localisation,
  Hero animation, Web Area. See `docs/limitations.md`.

## Interaction concept

- Chosen: **Yard workspace** (master-detail). Rejected: **Matching board** (Kanban lanes with drag and drop).
  The reasons are in `docs/architecture.md`, section 6.

## Environment and skillset

- Skillset: `miyako/skills` at commit `e0f2ad7` (main, 2026-12-26), read from a scratch clone outside this
  repository.
- 4D 21.3 LTS build 100719 (`tool4d` reports `21.3 build 21.100719`), `compatibilityVersion` 2103,
  `tokenizedText` false.
- Images: OpenRouter `generate-image`, model `recraft/recraft-v4.1`, three calls at USD 0.035 each. The spend cap
  of three calls with no retries was the default in the challenge rules. A peer session's request to finish the
  tests and documents did not change that cap.
- Runtime and GUI runs used disposable copies under `/private/tmp`, outside protected folders.
- No coding or design was delegated to other agents. No text-generation model was used for the work.

## Attempts and what they taught

Full table: `docs/evidence/README.md`. The main lessons, recorded for skill feedback (proposals only, see below):

1. Under tool4d the printer form method runs, but `FORM Event.code` is empty and `Form` does not carry the print
   data. Printing values through the form method failed, so the working design binds input objects to process
   variables set just before `Print form`.
2. Text objects with a `dataSource` print their static text; input objects bound to a variable print the value.
3. `Storage` only accepts shared objects; `OBJECT SET TITLE` on a printer form did not reach the page.
4. Object-based drop-down indexes are 0-based.
5. `String(date; ISO date)` adds a time part in 4D 21, so helpers were written for timestamps and dates.
6. The number picture `0.0000` is too narrow for two-digit coordinates; use `#0.0000`.
7. Project names beginning with `_` are reserved by the artifact server (Astro's default `_astro` folder had to be
   renamed).
8. `String(Null)` returns `"null"` in 4D 21. A failure-path check that compared it with empty text failed on the
   first run; the product code was right, and the check now tests for Null.

## Skill feedback (proposals only; nothing was changed in `miyako/skills`)

- For `4dform`/`4dlang`: document that printer form methods may run without the `On Printing Detail` event context
  under tool4d, and show the process-variable pattern for printed values.
- For `4dform`: note that text objects with `dataSource` print their static text.
- For `4dlang`: note that `ISO date` on a date value includes a time part in 4D 21, and that `String(Null)`
  returns `"null"`.
- For the challenge skill: state how a self-timed run without a controller should be labelled and tracked; say
  which startup mode the acceptance gates use, since `--skip-onstartup` hides the On Startup method; and say
  what to do when no spend limit is supplied for image calls.

These are evidence-linked proposals. They were not applied, as the skill rules require an authorized checkout of
`miyako/skills`.

## Timing and tokens

- Request 2 started at 08:39:12 JST; the tested source was committed at 09:27 JST; the artifact was created at about
  09:30 JST; the site was pushed to GitHub Pages at about 09:38 JST.
- Follow-up (failure-path tests, corrected documents, requested by a peer session): started 10:48:27 JST; the
  tested source `5207731` was committed at 10:52 JST; the documentation commit `840f411` followed. Both were pushed to origin/main at 11:01 JST with the user's approval.
- Context window in use at 09:31 JST: 743,259 of 1,000,000 tokens (74%), from the session usage tool.
- Harness counter: 15,000,000 at session start, 14,505,119 at about 09:11 JST.

## Evidence location

- `docs/evidence/` (index and results), `docs/samples/` (PDFs), `docs/brochure/` (brochure), `docs/assets/` (images).
