# FMP_Farming

4D port of the Claris FileMaker sample **農業タスク管理** (`app0100.fmp12`,
<https://content.claris.com/jpapps/0100>) — a kanban-style farming task manager.

## What is included

- Native 4D project (`Project/FMP_Farming.4DProject`) targeting 4D 21.2 LTS.
- Kanban board with four status lanes (予定 / 進行中 / 終了 / 完了), filters
  (status, assignee, free-text search), card colors, drag-and-drop between
  lanes, and double-click to edit.
- Task edit, assignee list/edit, and settings dialogs.
- ORDA data model: `ds.Tasks`, `ds.Assignees`, `ds.Attachments`,
  `ds.SystemSettings` with `assignee` / `task` relations.
- Seed data in `Resources/seed/farming_seed.json` (auto-imported when the
  data file is empty).

## Run

1. Open `Project/FMP_Farming.4DProject` in 4D 21.2 or later.
2. `On Startup` calls `StartBoard`, which opens the Board window. If the data
   file is empty, `Board_Refresh` imports the seed automatically.

## Regenerating sources

`tools/build_project.py` is the source of truth for the generated forms and
most `.4dm` methods/object methods. After editing it, run:

```sh
python3 tools/build_project.py
```

then re-validate (see below).

## Validation

```sh
# 4D method syntax (0 diagnostics expected)
tools/4dlsp/tool4d-lsp-stdio check-syntax \
  --tool="/Applications/4D 21.2 LTS (100695)/tool4d.app/Contents/MacOS/tool4d" \
  --project="$PWD/Project/FMP_Farming.4DProject" --dataless=true \
  --diagnostics-scope=workspace

# Form JSON schema
tools/4dform/boon \
  /Users/miyako/Documents/GitHub/skills/4d-skills/schemas/4dform/formsSchema.json \
  Project/Sources/Forms/Board/form.4DForm

# Catalog XML
tools/4dcatalog/xmllint --noout Project/Sources/catalog.4DCatalog
```

## Headless verification (tool4d)

```sh
"/Applications/4D 21.2 LTS (100695)/tool4d.app/Contents/MacOS/tool4d" \
  --project="$PWD/Project/FMP_Farming.4DProject" \
  --data="$PWD/Project/Data/test.4DD" --create-data \
  --skip-onstartup --startup-method=<method>
```

Notes:

- Errors print to stderr as `tool4d.4DRT [...]` even when the exit code is `0`;
  gate on markers/report files, not `$?`.
- Use `--data <abs .4DD> --create-data` (not `--dataless`) for anything that
  touches `ds`/ORDA.
- `CONFIRM`/`ALERT` take the cancel path under tool4d.

## Known limitations

- The FileMaker original rendered its kanban through a Web Viewer (a React
  bundle stored in the `Kanban` table). This port uses native collection list
  boxes instead; the `kanbanConfig` JSON is stored in settings but not
  interpreted.
- The `Attachments` table exists in the catalog but has no UI yet.
- Delete confirmations use `CONFIRM`, which is fine in the GUI but cancels
  under tool4d.

See `Documentation/PORTING-NOTES.md` for chokepoints and headless findings.
