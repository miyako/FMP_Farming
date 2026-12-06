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

## UI / appearance findings (4D 21.2 LTS)

- The stylesheet must be `Project/Sources/styleSheets.css` — files under
  `Sources/Forms/` are **not** auto-loaded. `prefers-color-scheme` is
  resolved at form load, so theme changes need a form close/reopen.
- `rightMargin: 0` on forms whose background rectangle dictates the full
  width (otherwise the banner gets a right-side gap); `bottomMargin: 16`
  keeps controls off the bottom window edge.
- A bare `DIALOG(form)` with no prior `Open form window` renders the form
  inside the application splash window. Dialogs go through
  `Methods/OpenModal.4dm` (`Open form window` + `Movable form dialog box`
  + blocking `DIALOG` + `CLOSE WINDOW`).
- IDE Check Syntax / `Compile project` are stricter than LSP
  `check-syntax`: undeclared locals in form/object methods, `-> $result :
  Type` return declarations, the real constant is `On Double Clicked`
  (not `On Double Click`), and `CONFIRM`/`DIALOG` are procedures — test
  `OK=1` afterwards instead of using them as booleans.
- List-box selection styling: `hideSystemHighlight: true` +
  `metaSource: "ListBox_Meta(This)"`. The row element must be passed as an
  argument — `This` is not bound inside the meta method. Meta `fill`/
  `stroke` are **CSS color strings** (`"#RRGGBB"`); packed 4D color
  integers are silently ignored while string attributes (`fontWeight`)
  still apply. Per-row theme colors are resolved at build time
  (`$item.fillColor`/`$item.fontColor` in `Board_BuildItem` /
  `AssigneeList_Load`) rather than re-deriving `Form.darkMode` per row.
  `metaSource` supersedes `rowFillSource`/`rowStrokeSource` — the IDE
  blanks those properties on save.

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
