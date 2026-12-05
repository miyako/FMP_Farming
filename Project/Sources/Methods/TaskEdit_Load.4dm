If ((Value type(Form.assigneeFilter)=Is object) && (Form.assigneeFilter.index#Null))
End if
Form.assigneeValues:=New collection()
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
