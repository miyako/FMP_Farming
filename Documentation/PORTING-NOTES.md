# Porting notes — FileMaker app0100 → 4D

Chokepoints, failures, and findings from porting the Claris FileMaker sample
**農業タスク管理** (`app0100.fmp12`) to this 4D project.

## Source extraction

- `tools/4dfmp12/fmp2json` / `fmp2sqlite` dump only tables/records/foreign
  keys — not layouts or scripts. The FileMaker UI had to be inferred from the
  data model and the `Kanban` table contents.
- The `Kanban` table stores a single huge HTML/JS bundle (React kanban,
  `@geistinteractive/react-trello`). Port decision: native 4D collection
  list boxes instead of a Web Area.
- FileMaker UUID primary keys were mapped to longint autosequence keys plus a
  plain Text `sourceKey` column (4D relations need longint endpoints on
  21.2).

## Data / ORDA

- Seed JSON dates arrive as `Date` or `Null` after `JSON Parse`; `Date()`
  rejects `Null`. `Methods/Seed_Date.4dm` is a Variant-typed helper that
  returns dates as-is, parses 10-char ISO text, and returns `Null` otherwise.
- `ds.*.fromCollection()` imports the seed; `ImportSeedData` drops all four
  tables first, so it is destructive by design (demo reset).
- Relations use `integrity="reject"`. Deleting an assignee that still has
  tasks fails at the datastore level (DBMG 1120/1065). `Assignee_Delete`
  clears `Tasks.assigneeID`/`assignee` first, keeps `assignedTo` as display
  text, then drops the assignee.

## Bugs found and fixed during headless testing

- `Form.statusFilter` (choice-list dropdown) surfaced as a Collection on load
  instead of a scalar; `Board_Refresh` now guards with `Value type` and
  initializes `"すべて"` before comparing.
- TaskEdit assignee dropdown had an off-by-one between `assigneeValues` and
  `assigneeIds` (the id list had a leading `0` but the value list had no
  "none" entry). Fixed by adding `担当者なし` at index 0 and mapping
  `Form.assigneeFilter.index` directly (`index >= 0`).
- Drag-and-drop between lanes is implemented with list-box
  `dragging`/`dropping: "custom"`, `On Begin Drag Over` /
  `On Drag Over` / `On Drop`, a text pasteboard task id, and `Task_Move`.

## tool4d / headless findings (4D 21.2 LTS 100695)

- `--dataless` gives no working ORDA: touching `ds` raises
  `-10716 Object or Collection Expected`. Use `--data <abs .4DD>
  --create-data` for data-touching startup methods.
- `tool4d` errors print to stderr (`tool4d.4DRT [...]`) but exit code stays
  `0`; gate on markers/report files.
- `CONFIRM`/`ALERT` are forbidden under tool4d and take the cancel path.
- `FORM LOAD` + calling the form's load method works headlessly and is a good
  smoke test; `DIALOG`/`CALL FORM` callbacks need a real GUI.
- `/PACKAGE` maps to the repo root under tool4d and is writable; smoke methods
  logged to `/PACKAGE/out/*.txt`.
- `var $x : Object` cannot be assigned `Null` (`[-10718]`); use `Variant` for
  values that may be `Null` (e.g. `ds.Table.get()` misses).
- `check-syntax --diagnostics-scope=workspace` reported 0 diagnostics across
  all `.4dm` files; all five `form.4DForm` files pass
  `schemas/4dform/formsSchema.json`; `catalog.4DCatalog` is xmllint-clean.
