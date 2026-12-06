#DECLARE($params : Object)
If (Form=Null)
	return
End if

If ((ds.Tasks.all().length=0) && (ds.SystemSettings.all().length=0))
	ImportSeedData
End if

var $keepAssignee : Text
var $keepIndex : Integer
var $values : Collection
var $ids : Collection
var $i : Integer
var $a : Object
var $sel : 4D.EntitySelection
var $task : Object
var $item : Object
var $lane : Collection
var $lanes : Collection
var $selectedID : Integer
var $total : Integer
var $q : Text
var $aID : Integer
var $laneIdx : Integer
var $match : Boolean
var $fg : Integer
var $bg : Integer

OBJECT GET RGB COLORS(*; "refColorScheme"; $fg; $bg)
Form.darkMode:=($bg<8421504)

$keepAssignee:=""
$keepIndex:=0
If ((Value type(Form.assigneeFilter)=Is object) && (Form.assigneeFilter.index#Null))
	If ((Form.assigneeFilter.index>=0) && (Form.assigneeFilter.index<Form.assigneeFilter.values.length))
		$keepIndex:=Form.assigneeFilter.index
		$keepAssignee:=Form.assigneeFilter.values[$keepIndex]
	End if
End if

$values:=New collection("すべての担当者")
$ids:=New collection(0)
$sel:=ds.Assignees.all().orderBy("fullName asc")
For each ($a; $sel)
	$values.push($a.fullName)
	$ids.push($a.ID)
End for each
If (Value type(Form.assigneeFilter)#Is object)
	Form.assigneeFilter:=New object
End if
Form.assigneeFilter.values:=$values
Form.assigneeFilter.saveAs:=$values
Form.assigneeFilter.index:=$keepIndex
$keepIndex:=0
For ($i; 0; $values.length-1)
	If ($values[$i]=$keepAssignee)
		$keepIndex:=$i
	End if
End for
Form.assigneeFilter.index:=$keepIndex
Form.assigneeFilterIds:=$ids

If (Value type(Form.statusFilter)#Is text)
	Form.statusFilter:="すべて"
Else
	If (Form.statusFilter="")
		Form.statusFilter:="すべて"
	End if
End if
If (Value type(Form.searchText)#Is text)
	Form.searchText:=""
End if
If (Value type(Form.laneStatuses)#Is collection)
	Form.laneStatuses:=New collection("予定"; "進行中"; "終了"; "完了")
End if

$lanes:=New collection(New collection; New collection; New collection; New collection)
$selectedID:=0
If ((Value type(Form.selectedTask)=Is object) && (Form.selectedTask.id#Null))
	$selectedID:=Form.selectedTask.id
End if

$sel:=ds.Tasks.all().orderBy("sortOrder asc")
$total:=$sel.length
For each ($task; $sel)
	If ((Form.statusFilter="すべて") || ($task.status=Form.statusFilter))
		$aID:=$task.assigneeID#Null ? $task.assigneeID : 0
		If (($keepIndex=0) || ($aID=Form.assigneeFilterIds[$keepIndex]))
			$q:=Form.searchText
			$match:=($q="")
			If (Not($match))
				$match:=Position($q; $task.title; 1; * )>0
				If (Not($match)) && ($task.description#Null)
					$match:=Position($q; $task.description; 1; * )>0
				End if
				If (Not($match)) && ($task.assignedTo#Null)
					$match:=Position($q; $task.assignedTo; 1; * )>0
				End if
			End if
			If ($match)
				$item:=Board_BuildItem($task)
				$laneIdx:=-1
				For ($i; 0; 3)
					If ($task.status=Form.laneStatuses[$i])
						$laneIdx:=$i
					End if
				End for
				If ($laneIdx>=0)
					$lanes[$laneIdx].push($item)
				End if
			End if
		End if
	End if
End for each

Form.lane0:=$lanes[0]
Form.lane1:=$lanes[1]
Form.lane2:=$lanes[2]
Form.lane3:=$lanes[3]
Form.laneCount0:=$lanes[0].length
Form.laneCount1:=$lanes[1].length
Form.laneCount2:=$lanes[2].length
Form.laneCount3:=$lanes[3].length

Form.selectedTask:=Null
If ($selectedID>0)
	For each ($lane; $lanes)
		For each ($item; $lane)
			If ($item.id=$selectedID)
				Form.selectedTask:=$item
			End if
		End for each
	End for each
End if
If ((Value type(Form.selectedTask)=Is object) && (Form.selectedTask.title#Null))
	Form.selectedTaskTitle:="選択中: "+Form.selectedTask.title
Else
	Form.selectedTaskTitle:=""
End if
Form.boardMessage:=String($total)+"件のタスク / 表示 "+String($lanes[0].length+$lanes[1].length+$lanes[2].length+$lanes[3].length)+"件"
