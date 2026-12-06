#DECLARE($data : Object)->$result : Object
var $task : Object
var $a : Object
var $status : Object

If ($data.title=Null) || ($data.title="")
	return ({success: False; message: "タイトルを入力してください"})
End if

If (($data.taskID#Null) && ($data.taskID>0))
	$task:=ds.Tasks.get($data.taskID)
	If ($task=Null)
		return ({success: False; message: "タスクが見つかりません"})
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
	return ({success: True; id: $task.ID})
Else
	return ({success: False; message: "保存に失敗しました ("+String($status.status)+")"})
End if
