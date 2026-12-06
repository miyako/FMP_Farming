#DECLARE($task : Object)->$result : Object
var $item : Object
var $style : Text
var $assignee : Object
var $period : Text
var $dark : Boolean

$item:=New object
$item.id:=$task.ID
$item.sourceKey:=$task.sourceKey
$item.title:=$task.title
$item.status:=$task.status
$item.taskNumber:=$task.taskNumber
$item.sortOrder:=$task.sortOrder
$item.description:=$task.description#Null ? $task.description : ""
$item.startDate:=$task.startDate
$item.endDate:=$task.endDate
$item.alertDays:=$task.alertDays
$item.assignedTo:=$task.assignedTo#Null ? $task.assignedTo : ""

$assignee:=$task.assignee
If ($assignee#Null)
	$item.assigneeID:=$assignee.ID
	$item.assigneeName:=$assignee.fullName
Else
	$item.assigneeID:=$task.assigneeID#Null ? $task.assigneeID : 0
	$item.assigneeName:=$item.assignedTo
End if

$style:=$task.kanbanStyle
If (($style=Null) || ($style=""))
	If (($assignee#Null) && ($assignee.kanbanStyle#Null) && ($assignee.kanbanStyle#""))
		$style:=$assignee.kanbanStyle
	Else
		$style:="Gray"
	End if
End if
$item.kanbanStyle:=$style
$item.styleLabel:=$style
$dark:=((Form#Null) && (Value type(Form.darkMode)=Is boolean) && Form.darkMode)
$item.fillColor:=$style="" ? (($dark) ? Board_RGB(42;42;42) : Board_RGB(221;221;221)) : Board_CardFill($style; $dark)
$item.strokeColor:=$style="" ? (($dark) ? Board_RGB(74;74;74) : Board_RGB(208;208;208)) : Board_CardStroke($style; $dark)
$item.baseFill:=$item.fillColor
$item.baseStroke:=$item.strokeColor
$item.selected:=False

If ($task.startDate#Null)
	If ($task.endDate#Null)
		$period:=String($task.startDate)+" - "+String($task.endDate)
	Else
		$period:=String($task.startDate)
	End if
Else
	If ($task.endDate#Null)
		$period:=String($task.endDate)
	Else
		$period:=""
	End if
End if
$item.period:=$period

If ($task.alertDays#Null)
	If ($task.alertDays>=0)
		$item.alertLabel:="あと"+String($task.alertDays)+"日"
	Else
		$item.alertLabel:="期限注意"
	End if
Else
	$item.alertLabel:=""
End if
return ($item)
