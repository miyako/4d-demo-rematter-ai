# ReMatter

ReMatter is a native 4D desktop application for a circular construction-materials exchange. It was built
from the business brief in [BRIEF.md](BRIEF.md), using the challenge rules in [INSTRUCTIONS.md](INSTRUCTIONS.md)
and the `create-new-application-from-brief` skill of [miyako/skills](https://github.com/miyako/skills)
(commit `e0f2ad7`), applied as a self-timed run.

**Status:** the core workflow and the verification gates below are complete and were run. It is a
demonstration, not a production system. See [docs/limitations.md](docs/limitations.md).

## Links

- **Public site (GitHub Pages)**: https://miyako.github.io/4d-demo-rematter-ai/. Built and deployed by `.github/workflows/pages.yml` on each push to `main` that changes `site/`. Source: [site/](site/).
- **Featured site (artifact)**: *ReMatter · featured site (4D 21.3 LTS)*, https://claude.ai/artifact/UMTAiousT1FoXuGpEhsB18.
  It is created and pinned in the owner's sidebar, and it is private to the owner. The live page asks for sign-in.
- **Brochure** (PDF, three A4 pages): [docs/brochure/ReMatter-brochure.pdf](docs/brochure/ReMatter-brochure.pdf). HTML source beside it.
- **Sample documents**: [material passport](docs/samples/passport-MP-2026-000001.pdf) and [inventory and reuse summary](docs/samples/inventory-summary.pdf), one A4 page each.
- **Evidence index**: [docs/evidence/README.md](docs/evidence/README.md), with the gate results, runtime screenshots and the attempts that failed.
- **Documentation**: [architecture](docs/architecture.md) · [user guide](docs/user-guide.md) · [external APIs](docs/external-apis.md) · [limitations](docs/limitations.md) · [assets and provenance](docs/assets.md) · [trial card and notes](TRIAL-NOTES.md).

## Verification (tested source: commit `5207731`)

| Gate | Method | Result |
|---|---|---|
| Compile | tool4d `Compile project`, two targets | success, 0 errors, 0 warnings |
| Acceptance, fresh data | `TEST_Run` (45 checks) | 45 of 45 passed |
| Close and reopen | `TEST_Run` on the same data file, second process | 5 of 5 passed |
| Printed documents | `TEST_PDF` | passport and summary written, one A4 page each |
| Failure paths | `TEST_Failures`: rollbacks after partial writes, transaction Catch branches, seed rollback, HTTP 400 and no network | 45 of 45 passed (run twice) |
| Live external request | `TEST_Weather`: one real Open-Meteo request | 7 days, 2 dry days, stored with URL and time |
| First window and states | real 4D GUI, window captured by process id | five windows captured with their data |

Not tested: no test presses a button, uses a menu item or changes a list selection; the On Startup method never ran (every gate used `--skip-onstartup`); startup variants; concurrency; other 4D builds and Windows; the 4dlsp validator; printing on paper. The failure paths that now have tests are listed in [docs/evidence/README.md](docs/evidence/README.md); the rest are in [docs/limitations.md](docs/limitations.md).

## What it does

- **Workspace**: lots with free tonnage after reservations; search; an inspector; reservations of the selected lot;
  reserve, mark as dispatched, cancel, and issue a material passport.
- **Reservation dialog**: buyer, quantity in tonnes, free tonnage shown, idempotent request key.
- **Dashboard**: totals, materials, projects, stored forecasts, summary PDF export.
- **Preferences** (saved outside the business data) and a six-step **guided tutorial** (skip, restart, replay).
- **Documents**: material passport and inventory summary, printed to PDF from the records.
- **External data**: Open-Meteo seven-day forecast per project, stored with provenance; the core records never depend on it.

## Run it (4D 21.3 LTS, build 100719)

1. Open `Project/ReMatter.4DProject` in 4D 21.3 LTS and choose **Run**.
2. The first launch writes the synthetic demonstration data once, then opens the Workspace. Later launches keep your records.
3. Data files live under the project's `Data/` folder and are ignored by Git. Generated PDFs go to `output/` in the database folder.
4. If you run from a folder that macOS protects (such as `~/Documents`), a privacy prompt can stop the first start. Use a copy in another folder.

To reproduce the gates headlessly, work on a copy, never on the repository:

```bash
TOOL4D="/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d"
RUN=/private/tmp/rematter-check
rm -rf "$RUN" && mkdir -p "$RUN/Data" && cp -R Project Resources "$RUN/"
"$TOOL4D" --project "$RUN/Project/ReMatter.4DProject" --startup-method=COMPILE_Check --dataless --skip-onstartup
cat "$RUN/compile.json"
"$TOOL4D" --project "$RUN/Project/ReMatter.4DProject" --startup-method=TEST_Run --data "$RUN/Data/AcceptanceTest.4DD" --create-data --skip-onstartup
"$TOOL4D" --project "$RUN/Project/ReMatter.4DProject" --startup-method=TEST_Run --data "$RUN/Data/AcceptanceTest.4DD" --create-data --skip-onstartup --user-param=reopen
"$TOOL4D" --project "$RUN/Project/ReMatter.4DProject" --startup-method=TEST_PDF --data "$RUN/Data/PdfTest.4DD" --create-data --skip-onstartup
"$TOOL4D" --project "$RUN/Project/ReMatter.4DProject" --startup-method=TEST_Failures --data "$RUN/Data/FailureTest.4DD" --create-data --skip-onstartup
"$TOOL4D" --project "$RUN/Project/ReMatter.4DProject" --startup-method=TEST_Weather --data "$RUN/Data/WeatherTest.4DD" --create-data --skip-onstartup
ls "$RUN/output"
```

Each run prints `[PASS]` or `[FAIL]` lines and a completion marker (`TEST_ALL_PASSED` or `TEST_FAILED`). The exit
code alone proves nothing, so read the marker and the JSON in `output/`.

To build the site: `cd site && npm install && npm run build`. The static pages are in `site/dist/`.
`node scripts/relativize.mjs dist <out>` rewrites the links for use as a multi-file artifact.

## Build log (work time and tokens)

| Request | Started (JST) | Ended (JST) | Work time | Notes |
|---|---|---|---|---|
| 1. OpenRouter tools check | about 08:28 (session folder time) | before 08:39 | not timed exactly | Tools confirmed (18 `mcp__openrouter__*`), no images generated. |
| 2. Assignment, site and this README | 08:39:12 | 09:31:48 (README commit) | 52 minutes | Skills read, 4D project built, gates run, evidence and site produced. |
| 3. Follow-up: failure-path tests and corrected documents (requested by a peer session) | 10:48:27 | see the documentation commit | about 11 minutes | Test seams and `TEST_Failures` committed as `5207731`; the gates re-run on it; documents and evidence corrected. Pushed to origin/main on 11:01 JST with the user's approval. |

Tokens, as recorded from the session tools:

- Context window in use at 09:31 JST: **743,259 tokens** of 1,000,000 (74%), read from the session usage tool.
  This is the window occupancy, not a billing figure.
- Harness counter ("tokens left"): 15,000,000 at the start of the session and 14,505,119 at about 09:11 JST.
  The counter was not read at every step, so there is no exact total for the whole session.

The challenge budget was 240 minutes, self-timed. No controller ran, so this is not a hard-limited trial.

Image generation: three OpenRouter calls (`recraft/recraft-v4.1`, USD 0.035 each, USD 0.105 in total), see
[docs/assets.md](docs/assets.md).

## Repository layout

| Path | Contents |
|---|---|
| `Project/` | 4D project: `ReMatter.4DProject`, catalog, `Sources/` (classes, methods, forms, database method, menus). |
| `Resources/fixtures/` | Stored Open-Meteo response used by the parsing tests. |
| `docs/` | Architecture, user guide, external APIs, limitations, assets, evidence, samples and brochure. |
| `site/` | Astro source of the featured site (`npm run build`). |
| `BRIEF.md`, `INSTRUCTIONS.md` | The business brief and the challenge instructions. |
| `TRIAL-NOTES.md` | Trial card, results, attempts and skill feedback. |

Commits: `17f6311` project baseline and trial card, `bfc1c1a` tested application, evidence, documentation and site, `a0a866a` GitHub Pages workflow, `bc06166` links and public address, `5207731` failure-path tests (the tested source), and the documentation commit after it. All are on `origin/main` (up to `840f411`).
## Notes

- **Git**: commits up to `840f411` are on `origin/main` (https://github.com/miyako/4d-demo-rematter-ai, public). The failure-path commit `5207731` and the documentation commit `840f411` were pushed with the user's approval at 11:01 JST.
- **Publishing**: the featured site is public on GitHub Pages and also exists as a private artifact (owner only).
- **AI-generated images**: the hero, brochure cover and material tiles come from OpenRouter (`recraft/recraft-v4.1`). They contain no text and no logos.
- **Data**: all business data is synthetic. Emission factors are labelled placeholders. Weather data comes from Open-Meteo.com, whose terms apply.
