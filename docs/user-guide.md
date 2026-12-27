# ReMatter user guide

ReMatter helps a yard coordinator see which recovered materials are free, reserve them for a buyer
without double allocation, record dispatch or cancellation, issue material passports, and report reuse
impact. It is a desktop application for 4D 21.3 LTS.

## Starting the application

1. Open `Project/ReMatter.4DProject` in 4D 21.3 LTS (build 100719) and choose **Run**. Use a copy of the
   repository if you want the demonstration data to stay untouched by experiments.
2. On the first launch ReMatter writes the synthetic demonstration data once and opens the **Workspace**.
   On later launches it leaves your records as they are. You can change the landing window in
   Preferences.

## Workspace

- **Search** filters the lots by lot number, material, project code or name, and buyer name. Clear the
  field and press Search to see every lot again.
- The **lot list** shows each lot with its free tonnage. Free tonnage already subtracts open and dispatched
  reservations. Quarantined lots stay visible but cannot be reserved.
- The **inspector** shows the material, project, grade, stock, open and dispatched tonnage, free tonnage,
  the CO2e avoided if the lot is reused, the storage bay and the status.
- The **reservations** list shows the reservations of the selected lot.
- **Reserve…** opens the reservation dialog. **Mark as dispatched** and **Cancel reservation** act on the
  selected reservation. Cancelling asks for confirmation, because the tonnage returns to the lot.
- **Issue material passport…** creates the passport (once per reservation) and writes its PDF to the
  `output` folder inside the project's database folder. Issuing again reuses the same passport number.

## Reservation dialog

Choose the buyer, enter the quantity in tonnes (up to three decimals), and optionally add a note. The
dialog shows the free tonnage of the lot. Reserve saves in one transaction. If the quantity is larger
than the free tonnage, the dialog keeps open and says how much is free. Pressing Reserve twice does not
create two reservations.

## Dashboard

Totals for the lots, the stock, the open and dispatched reservations, the free tonnage and the CO2e avoided
if the stock is reused. Materials and demolition projects are listed with their figures. Select a project
and choose **Refresh forecast** to call the public Open-Meteo API. The result, or the error, is stored with
its time. **Export summary PDF…** writes the summary to the `output` folder.

## Guided tutorial

Open it from the **Help** menu or the **Tutorial** button. Six steps follow the acceptance scenario:
read the workspace, reserve 1.0 t of LOT-2026-0113, see the limit, issue a passport, read the dashboard and
finish. **Back**, **Next**, **Skip tutorial** and **Restart** move through it. The tutorial never changes
business records.

## Preferences

- **Appearance**: System, Light or Dark. Saved; not yet applied to the windows.
- **Opens at startup**: Workspace or Dashboard. Applied the next time ReMatter starts.
- **Accent colour** and **Density**: saved; not yet applied.

Preferences live in `ReMatter/preferences.json` in the user's preferences folder, outside the database.

## Where things are written

| Item | Location |
|---|---|
| Business records | The data file of the project (`Data/`), not in the repository. |
| Passports and summary PDFs | `output/` in the database folder. |
| Preferences | `ReMatter/preferences.json` in the user preferences folder. |

## Troubleshooting

- "Only x t of lot … are available" means the request exceeds the free tonnage. Enter a smaller quantity.
- "cannot take reservations (status Quarantined)" means the lot is on hold; ask the quality team.
- "is being changed by another user" means another session holds the lock. Try again in a moment.
- A forecast error names the cause (no network, or an HTTP status). The last good forecast stays visible.
