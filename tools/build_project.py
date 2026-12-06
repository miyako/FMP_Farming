#!/usr/bin/env python3
import json, os, re
ROOT = os.path.join(os.path.dirname(__file__), "..", "Project", "Sources")

RETURN_TYPES = {
    "Methods/Task_Save.4dm": "Object",
    "Methods/Task_NextSortOrder.4dm": "Integer",
    "Methods/Assignee_Save.4dm": "Object",
    "Methods/Settings_Save.4dm": "Object",
    "Methods/Assignee_Delete.4dm": "Object",
    "Methods/Task_Move.4dm": "Object",
}

def _var_type(rel, name):
    n = name.lower()
    if n in {"$i", "$idx", "$laneidx", "$taskid", "$aid", "$max", "$cleared", "$row", "$pos", "$count"}:
        return "Integer"
    if n in {"$ok", "$match", "$success", "$made", "$exists", "$found"}:
        return "Boolean"
    if n in {"$txt", "$key", "$q", "$title", "$message"}:
        return "Text"
    if n == "$sel" or n.endswith("sel"):
        return "4D.EntitySelection"
    if n in {"$file", "$dbg"}:
        return "4D.File"
    if n in {"$data", "$status", "$item", "$event", "$map", "$seed"}:
        return "Object"
    return "Variant"

def fix_4dm(rel, text):
    is_method = rel.startswith("Methods/")
    lines = text.split("\n")
    decl_idx = next((i for i, l in enumerate(lines) if l.startswith("#DECLARE")), None)
    declared = set()
    if decl_idx is not None:
        head = lines[decl_idx].split("->")[0]
        for m in re.finditer(r"\$[A-Za-z_][A-Za-z0-9_]*", head):
            declared.add(m.group(0).lower())
        for m in re.finditer(r"->\s*\$([A-Za-z_][A-Za-z0-9_]*)", lines[decl_idx]):
            declared.add("$" + m.group(1).lower())
    for m in re.finditer(r"(?m)^\s*var\s+([^\n]+)", text):
        for part in m.group(1).split(";"):
            name = part.split(":")[0].strip()
            if name.startswith("$") or name.startswith("<>"):
                declared.add(name.lower())
    array_vars = set()
    for m in re.finditer(r"ARRAY\s+[A-Z][A-Z ]*?\(\s*\$([A-Za-z_][A-Za-z0-9_]*)", text):
        array_vars.add("$" + m.group(1).lower())
    for m in re.finditer(r"Size of array\(\s*\$([A-Za-z_][A-Za-z0-9_]*)", text):
        array_vars.add("$" + m.group(1).lower())
    for m in re.finditer(r"\$([A-Za-z_][A-Za-z0-9_]*)\s*\{", text):
        array_vars.add("$" + m.group(1).lower())
    used = {m.group(0) for m in re.finditer(r"\$[A-Za-z_][A-Za-z0-9_]*", text)}
    used = {u for u in used if not re.fullmatch(r"\$[0-9]+", u)}
    missing = sorted((u for u in used if u.lower() not in declared and u.lower() not in array_vars), key=str.lower)
    if is_method and re.search(r"\bRETURN\s*\(", text):
        rtype = RETURN_TYPES.get(rel, "Variant")
        if decl_idx is not None and "->" not in lines[decl_idx]:
            lines[decl_idx] = lines[decl_idx].rstrip() + f"->$result : {rtype}"
            declared.add("$result")
        text = "\n".join(lines)
        text = re.sub(r"\bRETURN\s*\(", "return (", text)
    if missing:
        decls = [f"var {u} : {_var_type(rel, u)}" for u in missing]
        lines = text.split("\n")
        decl_positions = [i for i, l in enumerate(lines) if l.startswith("#DECLARE")]
        ins = decl_positions[-1] + 1 if decl_positions else 0
        lines[ins:ins] = decls
        text = "\n".join(lines)
    return text

def w(rel, text):
    if rel.endswith(".4dm"):
        text = fix_4dm(rel, text)
    p = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8") as f:
        f.write(text)

def dump(rel, obj):
    p = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8") as f:
        json.dump(obj, f, ensure_ascii=False, indent="\t")
        f.write("\n")

def O(type_, name, **kw):
    d = {"type": type_, "name": name}
    d.update(kw)
    return d

def base(l, t, w, h, **kw):
    d = {"left": l, "top": t, "width": w, "height": h}
    d.update(kw)
    return d

def text(name, l, t, w, h, txt, cls=None, **kw):
    d = O("text", name, **base(l, t, w, h, text=txt))
    if cls: d["class"] = cls
    d.update(kw)
    return d

def input_(name, l, t, w, h, ds=None, hint=None, cls=None, **kw):
    d = O("input", name, **base(l, t, w, h))
    if ds is not None: d["dataSource"] = ds
    if hint: d["dataSourceTypeHint"] = hint
    if cls: d["class"] = cls
    d.update(kw)
    return d

def button(name, l, t, w, h, txt, method=None, action=None, cls=None, events=None, **kw):
    d = O("button", name, **base(l, t, w, h, text=txt, style="regular"))
    if method: d["method"] = method
    if action: d["action"] = action
    if cls: d["class"] = cls
    if events: d["events"] = events
    d.update(kw)
    return d

def rect(name, l, t, w, h, cls=None, **kw):
    d = O("rectangle", name, **base(l, t, w, h))
    if cls: d["class"] = cls
    d.update(kw)
    return d

def dropdown(name, l, t, w, h, ds, hint="text", choice=None, saveAs=None, cls=None, events=None, method=None, **kw):
    d = O("dropdown", name, **base(l, t, w, h, dataSource=ds, dataSourceTypeHint=hint))
    if choice is not None: d["choiceList"] = choice
    if saveAs: d["saveAs"] = saveAs
    if cls: d["class"] = cls
    if events: d["events"] = events
    if method: d["method"] = method
    d.update(kw)
    return d

def col(name, ds, width, **kw):
    d = {"name": name, "dataSource": ds, "width": width, "minWidth": max(40, int(width*0.6)), "truncateMode": "none"}
    d.update(kw)
    return d

def lane_listbox(i):
    x = 20 + i*292
    return O("listbox", f"laneList{i}", **base(x+8, 172, 276, 500,
        listboxType="collection", dataSource=f"Form.lane{i}", currentItemSource=f"Form.lane{i}Current",
        rowFillSource="This.fillColor", rowStrokeSource="This.strokeColor", rowHeight="64px",
        resizingMode="legacy", showHeaders=False, scrollbarVertical="automatic", selectionMode="single",
        verticalAlign="middle", dragging="custom", dropping="custom", cls="laneList", hideSystemHighlight=True)) | {"columns": [
        col("colTitle", "This.title", 150, wordwrap="normal", rowHeightAuto=True, enterable=False, verticalAlign="middle", textAlign="left"),
        col("colPeriod", "This.period", 96, enterable=False, verticalAlign="middle", textAlign="left"),
        col("colAssignee", "This.assigneeName", 84, enterable=False, verticalAlign="middle", textAlign="left"),
        col("colStyle", "This.styleLabel", 60, enterable=False, verticalAlign="middle", textAlign="left"),
    ], "method": "ObjectMethods/TaskLists.4dm", "events": ["onSelectionChange", "onDoubleClick", "onBeginDragOver", "onDragOver", "onDrop"]}

def form(name, method, objects, entry, **kw):
    d = {"$4d": {"version": "1.0", "kind": "form"}, "name": name, "method": method,
         "events": ["onLoad", "onUnload"],
         "windowSizingX": kw.pop("windowSizingX", "fixed"), "windowSizingY": kw.pop("windowSizingY", "fixed"),
         "windowMinWidth": kw.pop("windowMinWidth", 400), "windowMinHeight": kw.pop("windowMinHeight", 300),
         "windowMaxWidth": kw.pop("windowMaxWidth", 400), "windowMaxHeight": kw.pop("windowMaxHeight", 300),
         "rightMargin": 0, "bottomMargin": 16,
         "pages": [{"objects": objects, "entryOrder": entry}]}
    d.update(kw)
    return d

# ---------------- styles ----------------
w("styleSheets.css", """.boardBackground { fill: #F3F6FA; }
.headerBand { fill: #FFFFFF; stroke: #D1D5DB; }
.headerTitle { stroke: #111827; fontSize: 18px; fontWeight: bold; }
.headerSubtitle { stroke: #6B7280; fontSize: 12px; }
.filterLabel { stroke: #374151; fontSize: 12px; }
.lanePanel { fill: #FFFFFF; stroke: #D1D5DB; borderRadius: 10; }
.laneTitle { stroke: #111827; fontSize: 15px; fontWeight: bold; }
.laneCount { stroke: #6B7280; fontSize: 12px; }
.laneList { fill: #FFFFFF; alternateFill: automaticAlternate; stroke: #111827; }
listbox.laneList { fill: #FFFFFF; alternateFill: automaticAlternate; stroke: #111827; }
.formControl { stroke: automatic; }
.dialogBackground { fill: #FFFFFF; stroke: #D1D5DB; }
.dialogTitle { stroke: #111827; fontSize: 18px; fontWeight: bold; }
.fieldLabel { stroke: #374151; fontSize: 12px; }
.statusText { stroke: #6B7280; fontSize: 12px; }
.messageText { stroke: #B91C1C; fontSize: 12px; }
.refColorScheme { fill: #F3F6FA; visibility: hidden; }
rectangle.refColorScheme { fill: #F3F6FA; visibility: hidden; }
@media (prefers-color-scheme: dark) {
	.boardBackground { fill: #1E2430; }
	.headerBand { fill: #263142; stroke: #3A4356; }
	.headerTitle { stroke: #F3F4F6; }
	.headerSubtitle { stroke: #9CA3AF; }
	.filterLabel { stroke: #D1D5DB; }
	.lanePanel { fill: #263142; stroke: #3A4356; }
	.laneTitle { stroke: #F3F4F6; }
	.laneCount { stroke: #9CA3AF; }
	.laneList { fill: #263142; stroke: #F3F4F6; }
	listbox.laneList { fill: #263142; stroke: #F3F4F6; }
	.dialogBackground { fill: #263142; stroke: #3A4356; }
	.dialogTitle { stroke: #F3F4F6; }
	.fieldLabel { stroke: #D1D5DB; }
	.statusText { stroke: #9CA3AF; }
	.messageText { stroke: #FCA5A5; }
	.refColorScheme { fill: #1E2430; visibility: hidden; }
	rectangle.refColorScheme { fill: #1E2430; visibility: hidden; }
}
""")

# ---------------- Board ----------------
objs = {}
objs["bgBoard"] = rect("bgBoard", 0, 0, 1200, 720, "boardBackground", sizingX="grow", sizingY="grow")
objs["headerBand"] = rect("headerBand", 0, 0, 1200, 64, "headerBand", sizingX="grow")
objs["appTitle"] = text("appTitle", 24, 12, 360, 28, "農業タスク管理", "headerTitle")
objs["companyName"] = text("companyName", 24, 40, 360, 18, "株式会社スプラッシュ", "headerSubtitle")
objs["newTaskButton"] = button("newTaskButton", 850, 16, 130, 32, "新規タスク", "ObjectMethods/BoardButtons.4dm", events=["onClick"], cls="primaryButton")
objs["assigneesButton"] = button("assigneesButton", 990, 16, 110, 32, "担当者", "ObjectMethods/BoardButtons.4dm", events=["onClick"])
objs["settingsButton"] = button("settingsButton", 1110, 16, 70, 32, "設定", "ObjectMethods/BoardButtons.4dm", events=["onClick"])
objs["statusFilter"] = dropdown("statusFilter", 24, 78, 150, 28, "Form.statusFilter", choice=["すべて", "予定", "進行中", "終了", "完了"], saveAs="value", method="ObjectMethods/BoardFilters.4dm", events=["onDataChange"], cls="formControl")
objs["assigneeFilter"] = dropdown("assigneeFilter", 184, 78, 190, 28, "Form.assigneeFilter", hint="object", method="ObjectMethods/BoardFilters.4dm", events=["onDataChange"], cls="formControl")
objs["searchInput"] = input_("searchInput", 384, 78, 240, 28, "Form.searchText", "text", cls="formControl", method="ObjectMethods/BoardFilters.4dm", events=["onDataChange"])
objs["refreshButton"] = button("refreshButton", 634, 74, 90, 32, "再読込", "ObjectMethods/BoardButtons.4dm", events=["onClick"])
objs["selectedTaskTitle"] = input_("selectedTaskTitle", 740, 80, 420, 24, "Form.selectedTaskTitle", "text", cls="statusText", enterable=False, borderStyle="none")
objs["boardMessage"] = input_("boardMessage", 24, 110, 500, 18, "Form.boardMessage", "text", cls="statusText", enterable=False, borderStyle="none")
for i, st in enumerate(["予定", "進行中", "終了", "完了"]):
    x = 20 + i*292
    objs[f"lanePanel{i}"] = rect(f"lanePanel{i}", x, 132, 284, 556, "lanePanel")
    objs[f"laneTitle{i}"] = text(f"laneTitle{i}", x+12, 140, 200, 24, st, "laneTitle")
    objs[f"laneCount{i}"] = input_(f"laneCount{i}", x+200, 142, 60, 20, f"Form.laneCount{i}", "integer", cls="laneCount", enterable=False, borderStyle="none", textAlign="right")
    objs[f"laneList{i}"] = lane_listbox(i)
objs["refColorScheme"] = rect("refColorScheme", 0, 0, 1, 1, "refColorScheme", visibility="hidden", stroke="transparent")
dump("Forms/Board/form.4DForm", form("Board", "method.4dm", objs, list(objs.keys()), windowTitle="kanbanBoard", windowMinWidth=1200, windowMinHeight=720, windowMaxWidth=1200, windowMaxHeight=720))
w("Forms/Board/method.4dm", """Case of
	: (FORM Event.code=On Load)
		Board_Refresh
End case
""")
w("Forms/Board/ObjectMethods/BoardButtons.4dm", """Case of
	: (FORM Event.code=On Clicked)
		Case of
			: (FORM Event.objectName="newTaskButton")
				$data:=New object("isNew"; True; "taskID"; 0)
				OpenModal("TaskEdit"; "タスク編集"; $data)
				Board_Refresh
			: (FORM Event.objectName="editTaskButton")
				If ((Value type(Form.selectedTask)=Is object) && (Form.selectedTask.id#Null))
					$data:=New object("isNew"; False; "task"; Form.selectedTask)
					OpenModal("TaskEdit"; "タスク編集"; $data)
					Board_Refresh
				End if
			: (FORM Event.objectName="deleteTaskButton")
				If ((Value type(Form.selectedTask)=Is object) && (Form.selectedTask.id#Null))
					$task:=ds.Tasks.get(Form.selectedTask.id)
					If ($task#Null)
						CONFIRM("このタスクを削除しますか？")
						If (OK=1)
							$task.drop()
							Board_Refresh
						End if
					End if
				End if
			: (FORM Event.objectName="assigneesButton")
				OpenModal("AssigneeList"; "担当者一覧"; New object)
				Board_Refresh
			: (FORM Event.objectName="settingsButton")
				OpenModal("Settings"; "設定"; New object)
			: (FORM Event.objectName="refreshButton")
				Board_Refresh
		End case
End case
""")
w("Forms/Board/ObjectMethods/BoardFilters.4dm", """If (FORM Event.code=On Data Change)
	Board_Refresh
End if
""")
w("Forms/Board/ObjectMethods/TaskLists.4dm", """Case of
	: (FORM Event.code=On Selection Change)
		Case of
			: (FORM Event.objectName="laneList0")
				Form.selectedTask:=Form.lane0Current
			: (FORM Event.objectName="laneList1")
				Form.selectedTask:=Form.lane1Current
			: (FORM Event.objectName="laneList2")
				Form.selectedTask:=Form.lane2Current
			: (FORM Event.objectName="laneList3")
				Form.selectedTask:=Form.lane3Current
		End case
		If ((Value type(Form.selectedTask)=Is object) && (Form.selectedTask.title#Null))
			Form.selectedTaskTitle:="選択中: "+Form.selectedTask.title
		Else
			Form.selectedTaskTitle:=""
		End if
		$selID:=0
		If ((Value type(Form.selectedTask)=Is object) && (Form.selectedTask.id#Null))
			$selID:=Form.selectedTask.id
		End if
		$dark:=Form.darkMode
		$hiFill:=$dark ? Board_RGB(30;58;95) : Board_RGB(219;234;254)
		$hiStroke:=$dark ? Board_RGB(96;165;250) : Board_RGB(37;99;235)
		For each ($it; Form.lane0)
			$hit:=($it.id=$selID)
			$it.fillColor:=$hit ? $hiFill : $it.baseFill
			$it.strokeColor:=$hit ? $hiStroke : $it.baseStroke
			$it.selected:=$hit
		End for each
		For each ($it; Form.lane1)
			$hit:=($it.id=$selID)
			$it.fillColor:=$hit ? $hiFill : $it.baseFill
			$it.strokeColor:=$hit ? $hiStroke : $it.baseStroke
			$it.selected:=$hit
		End for each
		For each ($it; Form.lane2)
			$hit:=($it.id=$selID)
			$it.fillColor:=$hit ? $hiFill : $it.baseFill
			$it.strokeColor:=$hit ? $hiStroke : $it.baseStroke
			$it.selected:=$hit
		End for each
		For each ($it; Form.lane3)
			$hit:=($it.id=$selID)
			$it.fillColor:=$hit ? $hiFill : $it.baseFill
			$it.strokeColor:=$hit ? $hiStroke : $it.baseStroke
			$it.selected:=$hit
		End for each
	: (FORM Event.code=On Double Clicked)
		Case of
			: (FORM Event.objectName="laneList0")
				$item:=Form.lane0Current
			: (FORM Event.objectName="laneList1")
				$item:=Form.lane1Current
			: (FORM Event.objectName="laneList2")
				$item:=Form.lane2Current
			: (FORM Event.objectName="laneList3")
				$item:=Form.lane3Current
		End case
		If ((Value type($item)=Is object) && ($item.id#Null))
			$data:=New object("isNew"; False; "task"; $item)
			OpenModal("TaskEdit"; "タスク編集"; $data)
			Board_Refresh
		End if
	: (FORM Event.code=On Begin Drag Over)
		$event:=FORM Event
		$ok:=False
		Case of
			: ($event.objectName="laneList0")
				If (($event.row>0) && ($event.row<=Form.lane0.length))
					$item:=Form.lane0[$event.row-1]
					If ((Value type($item)=Is object) && ($item.id#Null))
						SET TEXT TO PASTEBOARD(String($item.id))
						$ok:=True
					End if
				End if
			: ($event.objectName="laneList1")
				If (($event.row>0) && ($event.row<=Form.lane1.length))
					$item:=Form.lane1[$event.row-1]
					If ((Value type($item)=Is object) && ($item.id#Null))
						SET TEXT TO PASTEBOARD(String($item.id))
						$ok:=True
					End if
				End if
			: ($event.objectName="laneList2")
				If (($event.row>0) && ($event.row<=Form.lane2.length))
					$item:=Form.lane2[$event.row-1]
					If ((Value type($item)=Is object) && ($item.id#Null))
						SET TEXT TO PASTEBOARD(String($item.id))
						$ok:=True
					End if
				End if
			: ($event.objectName="laneList3")
				If (($event.row>0) && ($event.row<=Form.lane3.length))
					$item:=Form.lane3[$event.row-1]
					If ((Value type($item)=Is object) && ($item.id#Null))
						SET TEXT TO PASTEBOARD(String($item.id))
						$ok:=True
					End if
				End if
		End case
		If ($ok)
			RETURN(0)
		Else
			RETURN(-1)
		End if
	: (FORM Event.code=On Drag Over)
		$txt:=Get text from pasteboard
		If ((Value type($txt)=Is text) && (Num($txt)>0))
			RETURN(0)
		Else
			RETURN(-1)
		End if
	: (FORM Event.code=On Drop)
		$event:=FORM Event
		$laneIdx:=-1
		Case of
			: ($event.objectName="laneList0")
				$laneIdx:=0
			: ($event.objectName="laneList1")
				$laneIdx:=1
			: ($event.objectName="laneList2")
				$laneIdx:=2
			: ($event.objectName="laneList3")
				$laneIdx:=3
		End case
		If (($laneIdx>=0) && (Value type(Form.laneStatuses)=Is collection) && ($laneIdx<Form.laneStatuses.length))
			$taskID:=Num(Get text from pasteboard)
			If ($taskID>0)
				$status:=Task_Move($taskID; Form.laneStatuses[$laneIdx])
				If ($status.success)
					Board_Refresh
				Else
					Form.message:=$status.message
				End if
			End if
		End if
End case
""")

# ---------------- TaskEdit ----------------
objs = {}
objs["bgTaskEdit"] = rect("bgTaskEdit", 0, 0, 520, 560, "dialogBackground", sizingX="grow", sizingY="grow")
objs["title"] = text("title", 24, 20, 300, 28, "タスク編集", "dialogTitle")
fields = [
    ("taskNumberLabel", "taskNumber", "タスク番号", "text", False),
    ("titleLabel", "title", "タイトル", "text", True),
    ("statusLabel", "status", "ステータス", "status", False),
    ("assigneeLabel", "assignee", "担当者", "assignee", False),
    ("styleLabel", "style", "カード色", "style", False),
    ("startDateLabel", "startDate", "開始日", "date", False),
    ("endDateLabel", "endDate", "終了日", "date", False),
    ("alertDaysLabel", "alertDays", "アラート日数", "integer", False),
    ("sortOrderLabel", "sortOrder", "並び順", "integer", False),
]
y = 64
for label, prop, cap, kind, req in fields:
    objs[label] = text(label, 24, y, 140, 22, cap, "fieldLabel")
    if kind == "status":
        objs[prop] = dropdown(prop, 170, y-2, 320, 28, "Form."+prop, choice=["予定", "進行中", "終了", "完了"], saveAs="value", cls="formControl")
    elif kind == "assignee":
        objs[prop] = dropdown(prop, 170, y-2, 320, 28, "Form.assigneeFilter", hint="object", cls="formControl")
    elif kind == "style":
        objs[prop] = dropdown(prop, 170, y-2, 320, 28, "Form."+prop, choice=["Gray", "Blue", "Green", "Yellow", "Red", "Purple"], saveAs="value", cls="formControl")
    elif kind == "date":
        objs[prop] = input_(prop, 170, y-2, 160, 28, "Form."+prop, "date", cls="formControl", dateFormat="systemShort")
    else:
        objs[prop] = input_(prop, 170, y-2, 320, 28, "Form."+prop, "integer" if kind=="integer" else "text", cls="formControl")
    y += 40
objs["descLabel"] = text("descLabel", 24, y, 140, 22, "説明", "fieldLabel")
objs["description"] = input_("description", 170, y-2, 320, 90, "Form.description", "text", cls="formControl", multiline="yes", wordwrap="normal", enterable=True)
y += 100
objs["message"] = input_("message", 24, y, 466, 22, "Form.message", "text", cls="messageText", enterable=False, borderStyle="none")
y += 32
objs["saveButton"] = button("saveButton", 160, y, 100, 32, "保存", "ObjectMethods/TaskEditButtons.4dm", events=["onClick"], defaultButton=True)
objs["deleteButton"] = button("deleteButton", 270, y, 100, 32, "削除", "ObjectMethods/TaskEditButtons.4dm", events=["onClick"])
objs["cancelButton"] = button("cancelButton", 380, y, 100, 32, "キャンセル", action="cancel")
dump("Forms/TaskEdit/form.4DForm", form("TaskEdit", "method.4dm", objs, list(objs.keys()), windowMinWidth=520, windowMinHeight=620, windowMaxWidth=520, windowMaxHeight=620))
w("Forms/TaskEdit/method.4dm", """Case of
	: (FORM Event.code=On Load)
		TaskEdit_Load
End case
""")
w("Forms/TaskEdit/ObjectMethods/TaskEditButtons.4dm", """Case of
	: (FORM Event.code=On Clicked)
		Case of
			: (FORM Event.objectName="saveButton")
				$data:=New object
				$data.taskID:=Form.taskID
				$data.sourceKey:=Form.sourceKey
				$data.title:=Form.title
				$data.status:=Form.status
				$data.startDate:=Form.startDate
				$data.endDate:=Form.endDate
				$data.description:=Form.description
				$data.sortOrder:=Form.sortOrder
				$data.taskNumber:=Form.taskNumber
				$data.alertDays:=Form.alertDays
				$data.style:=Form.style
				$data.assigneeID:=Form.assigneeID
				$data.assignedTo:=Form.assignedTo
				If ((Value type(Form.assigneeFilter)=Is object) && (Form.assigneeFilter.index#Null))
					$idx:=Form.assigneeFilter.index
					If (($idx>=0) && ($idx<Form.assigneeIds.length))
						$data.assigneeID:=Form.assigneeIds[$idx]
					End if
				End if
				$status:=Task_Save($data)
				If ($status.success)
					ACCEPT
				Else
					Form.message:=$status.message
				End if
			: (FORM Event.objectName="deleteButton")
				If ((Form.taskID#Null) && (Form.taskID>0))
					CONFIRM("このタスクを削除しますか？")
					If (OK=1)
						$task:=ds.Tasks.get(Form.taskID)
						If ($task#Null)
							$task.drop()
							ACCEPT
						End if
					End if
				End if
		End case
End case
""")

# ---------------- AssigneeList ----------------
objs = {}
objs["bgAssigneeList"] = rect("bgAssigneeList", 0, 0, 760, 560, "dialogBackground", sizingX="grow", sizingY="grow")
objs["title"] = text("title", 24, 20, 300, 28, "担当者一覧", "dialogTitle")
objs["newButton"] = button("newButton", 560, 16, 90, 32, "新規", "ObjectMethods/AssigneeListButtons.4dm", events=["onClick"])
objs["editButton"] = button("editButton", 660, 16, 80, 32, "編集", "ObjectMethods/AssigneeListButtons.4dm", events=["onClick"])
objs["deleteButton"] = button("deleteButton", 596, 56, 76, 32, "削除", "ObjectMethods/AssigneeListButtons.4dm", events=["onClick"])
objs["closeButton"] = button("closeButton", 680, 56, 60, 32, "閉じる", action="cancel")
objs["assigneeList"] = O("listbox", "assigneeList", **base(24, 100, 712, 420,
    listboxType="collection", dataSource="Form.assignees", currentItemSource="Form.selectedAssignee",
    rowFillSource="This.fillColor", rowStrokeSource="This.strokeColor", rowHeight="56px",
    resizingMode="legacy", showHeaders=True, scrollbarVertical="automatic", selectionMode="single",
    verticalAlign="middle", cls="laneList", hideSystemHighlight=True, method="ObjectMethods/AssigneeListButtons.4dm", events=["onSelectionChange", "onDoubleClick"]))
objs["assigneeList"]["columns"] = [
    col("colName", "This.fullName", 160, truncateMode="none"),
    col("colDept", "This.department", 140, truncateMode="none"),
    col("colPhone", "This.phone", 130, truncateMode="none"),
    col("colEmail", "This.email", 200, truncateMode="none"),
    col("colStyle", "This.kanbanStyle", 80, truncateMode="none"),
]
for c in objs["assigneeList"]["columns"]:
    c["enterable"] = False
objs["message"] = input_("message", 24, 528, 712, 22, "Form.message", "text", cls="messageText", enterable=False, borderStyle="none")
objs["refColorScheme"] = rect("refColorScheme", 0, 0, 1, 1, "refColorScheme", visibility="hidden", stroke="transparent")
dump("Forms/AssigneeList/form.4DForm", form("AssigneeList", "method.4dm", objs, list(objs.keys()), windowMinWidth=760, windowMinHeight=576, windowMaxWidth=760, windowMaxHeight=576))
w("Forms/AssigneeList/method.4dm", """Case of
	: (FORM Event.code=On Load)
		AssigneeList_Load
End case
""")
w("Forms/AssigneeList/ObjectMethods/AssigneeListButtons.4dm", """Case of
	: (FORM Event.code=On Clicked)
		Case of
			: (FORM Event.objectName="newButton")
				OpenModal("AssigneeEdit"; "担当者編集"; New object("isNew"; True))
				AssigneeList_Load
			: (FORM Event.objectName="editButton")
				If ((Value type(Form.selectedAssignee)=Is object) && (Form.selectedAssignee.id#Null))
					OpenModal("AssigneeEdit"; "担当者編集"; New object("isNew"; False; "assignee"; Form.selectedAssignee))
					AssigneeList_Load
				End if
			: (FORM Event.objectName="deleteButton")
				If ((Value type(Form.selectedAssignee)=Is object) && (Form.selectedAssignee.id#Null))
					CONFIRM("この担当者を削除しますか？")
					If (OK=1)
						$status:=Assignee_Delete(Form.selectedAssignee.id)
						If ($status.success)
							AssigneeList_Load
						Else
							Form.message:=$status.message
						End if
					End if
				End if
	End case
	: (FORM Event.code=On Selection Change)
		$selID:=0
		If ((Value type(Form.selectedAssignee)=Is object) && (Form.selectedAssignee.id#Null))
			$selID:=Form.selectedAssignee.id
		End if
		$dark:=Form.darkMode
		$hiFill:=$dark ? Board_RGB(30;58;95) : Board_RGB(219;234;254)
		$hiStroke:=$dark ? Board_RGB(96;165;250) : Board_RGB(37;99;235)
		For each ($it; Form.assignees)
			$hit:=($it.id=$selID)
			$it.fillColor:=$hit ? $hiFill : $it.baseFill
			$it.strokeColor:=$hit ? $hiStroke : $it.baseStroke
			$it.selected:=$hit
		End for each
	: (FORM Event.code=On Double Clicked)
		If ((Value type(Form.selectedAssignee)=Is object) && (Form.selectedAssignee.id#Null))
			OpenModal("AssigneeEdit"; "担当者編集"; New object("isNew"; False; "assignee"; Form.selectedAssignee))
			AssigneeList_Load
		End if
End case
""")

# ---------------- AssigneeEdit ----------------
objs = {}
objs["bgAssigneeEdit"] = rect("bgAssigneeEdit", 0, 0, 520, 620, "dialogBackground", sizingX="grow", sizingY="grow")
objs["title"] = text("title", 24, 20, 300, 28, "担当者編集", "dialogTitle")
afields = [
    ("lastName", "姓", "text"), ("firstName", "名", "text"), ("fullName", "表示名", "text"),
    ("department", "部署", "text"), ("phone", "電話", "text"), ("email", "メール", "text"),
]
y = 64
for prop, cap, hint in afields:
    objs[prop+"Label"] = text(prop+"Label", 24, y, 140, 22, cap, "fieldLabel")
    objs[prop] = input_(prop, 170, y-2, 320, 28, "Form."+prop, hint, cls="formControl")
    y += 40
objs["styleLabel"] = text("styleLabel", 24, y, 140, 22, "カード色", "fieldLabel")
objs["kanbanStyle"] = dropdown("kanbanStyle", 170, y-2, 320, 28, "Form.kanbanStyle", choice=["Gray", "Blue", "Green", "Yellow", "Red", "Purple"], saveAs="value", cls="formControl")
y += 44
objs["message"] = input_("message", 24, y, 466, 22, "Form.message", "text", cls="messageText", enterable=False, borderStyle="none")
y += 32
objs["saveButton"] = button("saveButton", 160, y, 100, 32, "保存", "ObjectMethods/AssigneeEditButtons.4dm", events=["onClick"], defaultButton=True)
objs["deleteButton"] = button("deleteButton", 270, y, 100, 32, "削除", "ObjectMethods/AssigneeEditButtons.4dm", events=["onClick"])
objs["cancelButton"] = button("cancelButton", 380, y, 100, 32, "キャンセル", action="cancel")
dump("Forms/AssigneeEdit/form.4DForm", form("AssigneeEdit", "method.4dm", objs, list(objs.keys()), windowMinWidth=520, windowMinHeight=480, windowMaxWidth=520, windowMaxHeight=480))
w("Forms/AssigneeEdit/method.4dm", """Case of
	: (FORM Event.code=On Load)
		AssigneeEdit_Load
End case
""")
w("Forms/AssigneeEdit/ObjectMethods/AssigneeEditButtons.4dm", """Case of
	: (FORM Event.code=On Clicked)
		Case of
			: (FORM Event.objectName="saveButton")
				$data:=New object
				$data.assigneeID:=Form.assigneeID
				$data.sourceKey:=Form.sourceKey
				$data.lastName:=Form.lastName
				$data.firstName:=Form.firstName
				$data.fullName:=Form.fullName
				$data.department:=Form.department
				$data.phone:=Form.phone
				$data.email:=Form.email
				$data.kanbanStyle:=Form.kanbanStyle
				$status:=Assignee_Save($data)
				If ($status.success)
					ACCEPT
				Else
					Form.message:=$status.message
				End if
			: (FORM Event.objectName="deleteButton")
				If ((Form.assigneeID#Null) && (Form.assigneeID>0))
					CONFIRM("この担当者を削除しますか？")
					If (OK=1)
						$status:=Assignee_Delete(Form.assigneeID)
						If ($status.success)
							ACCEPT
						Else
							Form.message:=$status.message
						End if
					End if
				End if
		End case
End case
""")

# ---------------- Settings ----------------
objs = {}
objs["bgSettings"] = rect("bgSettings", 0, 0, 560, 640, "dialogBackground", sizingX="grow", sizingY="grow")
objs["title"] = text("title", 24, 20, 300, 28, "設定", "dialogTitle")
sfields = [
    ("systemTitle", "システム名"), ("companyName", "会社名"), ("companyPostalCode", "郵便番号"),
    ("companyAddress", "住所"), ("companyEmail", "メール"), ("companyPhone", "電話"),
]
y = 64
for prop, cap in sfields:
    objs[prop+"Label"] = text(prop+"Label", 24, y, 140, 22, cap, "fieldLabel")
    objs[prop] = input_(prop, 170, y-2, 370, 28, "Form."+prop, "text", cls="formControl")
    y += 40
objs["kanbanConfigLabel"] = text("kanbanConfigLabel", 24, y, 140, 22, "カンバン設定(JSON)", "fieldLabel")
objs["kanbanConfig"] = input_("kanbanConfig", 170, y-2, 370, 90, "Form.kanbanConfig", "text", cls="formControl", multiline="yes", wordwrap="normal", enterable=True)
y += 100
objs["message"] = input_("message", 24, y, 516, 22, "Form.message", "text", cls="messageText", enterable=False, borderStyle="none")
y += 32
objs["saveButton"] = button("saveButton", 170, y, 120, 32, "保存", "ObjectMethods/SettingsButtons.4dm", events=["onClick"], defaultButton=True)
objs["cancelButton"] = button("cancelButton", 300, y, 120, 32, "キャンセル", action="cancel")
dump("Forms/Settings/form.4DForm", form("Settings", "method.4dm", objs, list(objs.keys()), windowMinWidth=560, windowMinHeight=520, windowMaxWidth=560, windowMaxHeight=520))
w("Forms/Settings/method.4dm", """Case of
	: (FORM Event.code=On Load)
		Settings_Load
End case
""")
w("Forms/Settings/ObjectMethods/SettingsButtons.4dm", """If (FORM Event.code=On Clicked)
	If (FORM Event.objectName="saveButton")
		$data:=New object
		$data.systemTitle:=Form.systemTitle
		$data.companyName:=Form.companyName
		$data.companyPostalCode:=Form.companyPostalCode
		$data.companyAddress:=Form.companyAddress
		$data.companyEmail:=Form.companyEmail
		$data.companyPhone:=Form.companyPhone
		$data.kanbanConfig:=Form.kanbanConfig
		$status:=Settings_Save($data)
		If ($status.success)
			ACCEPT
		Else
			Form.message:=$status.message
		End if
	End if
End if
""")

# ---------------- project helper/form methods ----------------
w("Methods/Task_Save.4dm", """#DECLARE($data : Object)
var $task : Object
var $a : Object
var $status : Object

If ($data.title=Null) || ($data.title="")
	RETURN({success: False; message: "タイトルを入力してください"})
End if

If (($data.taskID#Null) && ($data.taskID>0))
	$task:=ds.Tasks.get($data.taskID)
	If ($task=Null)
		RETURN({success: False; message: "タスクが見つかりません"})
	End if
Else
	$task:=ds.Tasks.new()
	$task.sourceKey:=Generate UUID
	$task.taskNumber:=""
	$task.sortOrder:=Task_NextSortOrder
End if

$task.title:=$data.title
$task.status:=$data.status
$task.startDate:=$data.startDate
$task.endDate:=$data.endDate
$task.description:=$data.description
If (($data.taskID=Null) || ($data.taskID=0))
	$task.sortOrder:=Task_NextSortOrder
Else
	$task.sortOrder:=$data.sortOrder
End if
$task.taskNumber:=$data.taskNumber
$task.alertDays:=$data.alertDays
$task.kanbanStyle:=$data.style
$task.sourceAssigneeKey:=""
$task.assignee:=Null
If (($data.assigneeID#Null) && ($data.assigneeID>0))
	$a:=ds.Assignees.get($data.assigneeID)
	If ($a#Null)
		$task.assignee:=$a
		$task.assigneeID:=$a.ID
		$task.assignedTo:=$a.fullName
		If (($task.kanbanStyle=Null) || ($task.kanbanStyle=""))
			$task.kanbanStyle:=$a.kanbanStyle
		End if
	Else
		$task.assigneeID:=Null
		$task.assignedTo:=$data.assignedTo
	End if
Else
	$task.assigneeID:=Null
	$task.assignedTo:=$data.assignedTo
End if

$status:=$task.save()
If ($status.success)
	RETURN({success: True; id: $task.ID})
Else
	RETURN({success: False; message: "保存に失敗しました ("+String($status.status)+")"})
End if
""")
w("Methods/Task_NextSortOrder.4dm", """#DECLARE($params : Object)
var $sel : 4D.EntitySelection
var $max : Integer
var $t : Object

$max:=0
$sel:=ds.Tasks.all()
For each ($t; $sel)
	If (($t.sortOrder#Null) && ($t.sortOrder>$max))
		$max:=$t.sortOrder
	End if
End for each
RETURN($max+1)
""")
w("Methods/TaskEdit_Load.4dm", """Form.assigneeValues:=New collection("担当者なし")
Form.assigneeIds:=New collection(0)
$sel:=ds.Assignees.all().orderBy("fullName asc")
For each ($a; $sel)
	Form.assigneeValues.push($a.fullName)
	Form.assigneeIds.push($a.ID)
End for each
If (Value type(Form.assigneeFilter)#Is object)
	Form.assigneeFilter:=New object
End if
Form.assigneeFilter.values:=Form.assigneeValues
Form.assigneeFilter.saveAs:=Form.assigneeValues
Form.assigneeFilter.index:=0

If ((Value type(Form.task)=Is object) && (Form.task.id#Null))
	Form.taskID:=Form.task.id
	Form.sourceKey:=Form.task.sourceKey
	Form.title:=Form.task.title
	Form.status:=Form.task.status
	Form.startDate:=Form.task.startDate
	Form.endDate:=Form.task.endDate
	Form.description:=Form.task.description
	Form.sortOrder:=Form.task.sortOrder
	Form.taskNumber:=Form.task.taskNumber
	Form.alertDays:=Form.task.alertDays
	Form.style:=Form.task.kanbanStyle
	Form.assigneeID:=Form.task.assigneeID
	Form.assignedTo:=Form.task.assignedTo
	For ($i; 0; Form.assigneeIds.length-1)
		If (Form.assigneeIds[$i]=Form.assigneeID)
			Form.assigneeFilter.index:=$i
		End if
	End for
Else
	Form.taskID:=0
	Form.sourceKey:=""
	Form.title:=""
	Form.status:="予定"
	Form.startDate:=Null
	Form.endDate:=Null
	Form.description:=""
	Form.sortOrder:=0
	Form.taskNumber:=""
	Form.alertDays:=0
	Form.style:="Gray"
	Form.assigneeID:=0
	Form.assignedTo:=""
	Form.assigneeFilter.index:=0
End if
Form.message:=""
""")
w("Methods/AssigneeList_Load.4dm", """var $fg : Integer
var $bg : Integer
var $dark : Boolean
OBJECT GET RGB COLORS(*; "refColorScheme"; $fg; $bg)
$dark:=($bg<8421504)
Form.darkMode:=$dark
Form.assignees:=New collection()
$sel:=ds.Assignees.all().orderBy("fullName asc")
For each ($a; $sel)
	$item:=New object
	$item.id:=$a.ID
	$item.sourceKey:=$a.sourceKey
	$item.lastName:=$a.lastName
	$item.firstName:=$a.firstName
	$item.fullName:=$a.fullName
	$item.department:=$a.department
	$item.phone:=$a.phone
	$item.email:=$a.email
	$item.kanbanStyle:=$a.kanbanStyle
	$item.fillColor:=Board_CardFill($a.kanbanStyle; $dark)
	$item.strokeColor:=Board_CardStroke($a.kanbanStyle; $dark)
	$item.baseFill:=$item.fillColor
	$item.baseStroke:=$item.strokeColor
	$item.selected:=False
	Form.assignees.push($item)
End for each
Form.selectedAssignee:=Null
Form.message:=""
""")
w("Methods/AssigneeEdit_Load.4dm", """If ((Value type(Form.assignee)=Is object) && (Form.assignee.id#Null))
	Form.assigneeID:=Form.assignee.id
	Form.sourceKey:=Form.assignee.sourceKey
	Form.lastName:=Form.assignee.lastName
	Form.firstName:=Form.assignee.firstName
	Form.fullName:=Form.assignee.fullName
	Form.department:=Form.assignee.department
	Form.phone:=Form.assignee.phone
	Form.email:=Form.assignee.email
	Form.kanbanStyle:=Form.assignee.kanbanStyle
Else
	Form.assigneeID:=0
	Form.sourceKey:=""
	Form.lastName:=""
	Form.firstName:=""
	Form.fullName:=""
	Form.department:=""
	Form.phone:=""
	Form.email:=""
	Form.kanbanStyle:="Gray"
End if
Form.message:=""
""")
w("Methods/Assignee_Save.4dm", """#DECLARE($data : Object)
var $a : Object
var $status : Object

If ($data.fullName=Null) || ($data.fullName="")
	$data.fullName:=($data.lastName#Null ? $data.lastName : "")+" "+($data.firstName#Null ? $data.firstName : "")
	If ($data.fullName=" ")
		$data.fullName:=""
	End if
End if
If ($data.fullName="")
	RETURN({success: False; message: "名前を入力してください"})
End if

If (($data.assigneeID#Null) && ($data.assigneeID>0))
	$a:=ds.Assignees.get($data.assigneeID)
	If ($a=Null)
		RETURN({success: False; message: "担当者が見つかりません"})
	End if
Else
	$a:=ds.Assignees.new()
	$a.sourceKey:=Generate UUID
End if
$a.lastName:=$data.lastName
$a.firstName:=$data.firstName
$a.fullName:=$data.fullName
$a.department:=$data.department
$a.phone:=$data.phone
$a.email:=$data.email
$a.kanbanStyle:=$data.kanbanStyle
$status:=$a.save()
If ($status.success)
	RETURN({success: True; id: $a.ID})
Else
	RETURN({success: False; message: "保存に失敗しました"})
End if
""")
w("Methods/Settings_Load.4dm", """Form.systemTitle:=""
Form.companyName:=""
Form.companyPostalCode:=""
Form.companyAddress:=""
Form.companyEmail:=""
Form.companyPhone:=""
Form.kanbanConfig:=""
Form.message:=""
$sel:=ds.SystemSettings.all()
If ($sel.length>0)
	$s:=$sel[0]
	Form.systemTitle:=$s.systemTitle
	Form.companyName:=$s.companyName
	Form.companyPostalCode:=$s.companyPostalCode
	Form.companyAddress:=$s.companyAddress
	Form.companyEmail:=$s.companyEmail
	Form.companyPhone:=$s.companyPhone
	Form.kanbanConfig:=$s.kanbanConfig
End if
""")
w("Methods/Settings_Save.4dm", """#DECLARE($data : Object)
var $sel : 4D.EntitySelection
var $s : Object
var $status : Object

$sel:=ds.SystemSettings.all()
If ($sel.length=0)
	$s:=ds.SystemSettings.new()
	$s.sourceKey:=Generate UUID
Else
	$s:=$sel[0]
End if
$s.systemTitle:=$data.systemTitle
$s.companyName:=$data.companyName
$s.companyPostalCode:=$data.companyPostalCode
$s.companyAddress:=$data.companyAddress
$s.companyEmail:=$data.companyEmail
$s.companyPhone:=$data.companyPhone
$s.kanbanConfig:=$data.kanbanConfig
$status:=$s.save()
If ($status.success)
	RETURN({success: True})
Else
	RETURN({success: False; message: "保存に失敗しました"})
End if
""")

w("Methods/Assignee_Delete.4dm", """#DECLARE($assigneeID : Integer)
var $a : Variant
var $sel : 4D.EntitySelection
var $t : Object
var $st : Object
var $cleared : Integer

$a:=ds.Assignees.get($assigneeID)
If ($a=Null)
	RETURN({success: False; message: "担当者が見つかりません"})
End if

$cleared:=0
$sel:=ds.Tasks.all()
For each ($t; $sel)
	If ($t.assigneeID=$assigneeID)
		$t.assigneeID:=Null
		$t.assignee:=Null
		$st:=$t.save()
		If (Not($st.success))
			RETURN({success: False; message: "タスクの更新に失敗しました"})
		End if
		$cleared:=$cleared+1
	End if
End for each

$st:=$a.drop()
If ($st.success)
	RETURN({success: True; clearedTasks: $cleared})
Else
	RETURN({success: False; message: "削除に失敗しました"})
End if
""")

w("Methods/Task_Move.4dm", """#DECLARE($taskID : Integer; $status : Text)
var $t : Variant
var $st : Object

$t:=ds.Tasks.get($taskID)
If ($t=Null)
	RETURN({success: False; message: "タスクが見つかりません"})
End if
If (($status=Null) || ($status=""))
	RETURN({success: False; message: "ステータスが不正です"})
End if
If ($t.status=$status)
	RETURN({success: True; id: $taskID})
End if
$t.status:=$status
$t.sortOrder:=Task_NextSortOrder
$st:=$t.save()
If ($st.success)
	RETURN({success: True; id: $taskID})
Else
	RETURN({success: False; message: "移動に失敗しました"})
End if
""")

print("generated")
