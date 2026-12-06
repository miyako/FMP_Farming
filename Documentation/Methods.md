# Methods

Project methods live in `Project/Sources/Methods`. Form object methods live under `Project/Sources/Forms/<Form>/ObjectMethods`.

## Startup / board

| Method | Signature | Purpose |
|---|---|---|
| `StartBoard` | `()` | Opens the Board form window; called by `DatabaseMethods/onStartup.4dm`. |
| `Board_Refresh` | `($params : Object)` | Reloads assignee filter, search/status filters, lane collections, selected task, and dark-mode flag. Auto-imports seed data when empty. |
| `Board_BuildItem` | `($task : Object) -> Object` | Converts a Tasks entity into a lane item object (title, period, assignee, card colors, alert label). |
| `Board_CardFill` | `($style : Text; $dark : Boolean) -> Text` | Kanban card fill CSS color (`#RRGGBB`) by style, theme-aware. |
| `Board_CardStroke` | `($style : Text; $dark : Boolean) -> Text` | Kanban card stroke CSS color (`#RRGGBB`) by style, theme-aware. |
| `Board_CardSelect` | `($style : Text; $dark : Boolean) -> Object` | Selected-row `{fill; stroke}` CSS color pair per style — a lighter shade of the card hue in dark mode, a soft tint in light mode. |
| `Board_RGB` | `($r,$g,$b : Integer) -> Integer` | Packs RGB into a 4D color longint. |
| `ListBox_Meta` | `($item : Object) -> Object` | List-box Meta Info Expression bound as `ListBox_Meta(This)`; evaluated per row, returns `fill` from `$item.fillColor` and `stroke` from `$item.fontColor` (both resolved at build time in `Board_BuildItem`/`AssigneeList_Load`), plus selected-row highlight `fill`/`stroke`/`fontWeight` from `FORM Event.isRowSelected` using `$item.selection` (per-style pair from `Board_CardSelect`). |

## Tasks

| Method | Signature | Purpose |
|---|---|---|
| `Task_Save` | `($data : Object) -> Object` | Creates or updates a Tasks entity; resolves assignee, defaults style/sort order; returns `{success; id?; message?}`. |
| `Task_NextSortOrder` | `($params : Object) -> Integer` | Returns max `sortOrder + 1`. |
| `Task_Move` | `($taskID : Integer; $status : Text) -> Object` | Moves a task to a new status lane; bumps `sortOrder`; returns `{success; ...}`. |
| `TaskEdit_Load` | `()` | Populates TaskEdit form variables and assignee dropdown from `ds.Assignees`. |

## Assignees

| Method | Signature | Purpose |
|---|---|---|
| `AssigneeList_Load` | `()` | Builds `Form.assignees` collection with card colors; detects dark mode via `refColorScheme`. |
| `AssigneeEdit_Load` | `()` | Populates AssigneeEdit form variables for new/existing assignee. |
| `Assignee_Save` | `($data : Object) -> Object` | Creates/updates an Assignees entity; derives `fullName` when blank. |
| `Assignee_Delete` | `($assigneeID : Integer) -> Object` | Clears task FK references then drops the assignee (relations use `integrity="reject"`). |

## Settings / seed

| Method | Signature | Purpose |
|---|---|---|
| `Settings_Load` | `()` | Loads `ds.SystemSettings[0]` into the Settings form. |
| `Settings_Save` | `($data : Object) -> Object` | Creates/updates the singleton SystemSettings row. |
| `ImportSeedData` | `($params : Object) -> Object` | Clears tables and imports `Resources/seed/farming_seed.json` via ORDA `fromCollection`; returns counts. |
| `ResetDemoData` | `($params : Object)` | Calls `ImportSeedData` then `Board_Refresh`. |
| `Seed_Date` | `($v : Variant) -> Variant` | Coerces seed JSON date values (`Date`, ISO text, `Null`) to 4D dates. |

## Conventions

- Value-returning methods declare `-> $result : <type>` and use lowercase `return (...)`.
- Destructive confirms use `CONFIRM(...)` as a statement followed by `If (OK=1)`.
- Object methods receive no parameters; read `FORM Event` and `Form.*`.
