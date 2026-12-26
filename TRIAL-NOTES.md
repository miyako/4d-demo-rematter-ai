# Trial card: ReMatter 4D back-office MVP

Trial ID: `REMATTER-01` (self-timed; see "Deadline" for what that means)

## Brief and acceptance result

- Brief: [BRIEF.md](BRIEF.md), ReMatter, a circular construction-materials exchange.
  The four-hour challenge prompt in `INSTRUCTIONS.md` is applied to this brief.
- Observable acceptance result (the scenario the tests and the screenshots check):
  1. On a clean first launch the **Workspace** window opens with synthetic lots and their
     available tonnage, without any setup step.
  2. Reserving 1.0 t of lot `LOT-2026-0113` (2.4 t available) for a buyer leaves 1.4 t
     available, creates one reservation, and writes an audit event, all in one transaction.
  3. Requesting more than the available tonnage (for example 3.0 t) is rejected with the
     available quantity in the message. No reservation or audit record is created.
  4. A second launch does not duplicate seeded rows and keeps user-created records.
  5. A reserved lot yields a Material Passport PDF generated from persisted data.
  6. The Dashboard totals equal the sums computed directly from the records.

## Operator and workflow

- Operator: yard and inventory coordinator at a recovery company.
- Daily workflow: see which recovered lots are available, reserve tonnage for a buyer without
  double allocation, dispatch or cancel reservations, issue a material passport, and
  report reuse impact (CO2e avoided) by project and material.
- Actual user: the repository owner (Keisuke Miyako). 4D developer reviewer: none yet (pending).

## Deliberately deferred scope

Authentication and multi-user roles, weighbridge or scale integration, invoicing, a real
emission-factor dataset (the factors shipped are labelled illustrative placeholders),
geocoding through OpenStreetMap, charts, saved searches, Hero animation, Web Area, and
localisation beyond English. See `docs/limitations.md` once written.

## Interaction concept

- Chosen: **Yard workspace** (master-detail). A lot list with search, a detail inspector for
  the selected lot, and its reservations in a second list. Actions sit next to the record they
  change. Why: the acceptance path is one lot, one buyer and one quantity, so the operator
  never leaves the screen where the stock is shown.
- Rejected: **Matching board** (Kanban lanes Graded, Stored, Reserved, Dispatched with drag and
  drop). It shows lifecycle at a glance, but drag-and-drop needs custom pasteboard handling,
  it hides the quantity check that prevents over-allocation, and it needs more forms before
  the acceptance path can be proved.

## Environment and skillset

- Skillset: `miyako/skills` at commit `e0f2ad7` (main, 2026-12-26), read from a scratch clone
  outside this repository. Skill reading order: `create-new-application-from-brief`,
  `4dcli`, `4dproject`, `4dcatalog`, `4dorda`, `4dstartup`, `4dform`, `4dlang` (pitfalls).
- 4D: 4D 21.3 LTS build 100719 (`tool4d` reports `21.3 build 21.100719`).
  `compatibilityVersion` 2103, `tokenizedText` false.
- Workspace: this repository. Runtime and GUI runs use disposable copies under `/private/tmp`,
  outside protected folders, so macOS privacy prompts do not block a headless or GUI start.
- Generation constraints: no coding or design delegated to other agents; no text-generation
  models used; image generation only through the OpenRouter `generate-image` tool, within
  the default cap of three calls and no retries (see `docs/assets.md`).

## Deadline

- No external controller is running, so this is not a controller-enforced, hard-limited
  trial. It is self-timed against the four-hour challenge budget (14,400 s).
- Start: 2026-12-27 08:39:12 JST (request 2). Budget end: 12:39 JST.
- Elapsed time and token use are recorded in `README.md`, section "Build log".

## Evidence location

- `docs/evidence/`, with the prefixes `runtime-`, `preview-`, `final-` and `attempt-`
  (see the create-new-application-from-brief evidence-naming reference).
