var $data : Object
var $idx : Integer
var $status : Object
var $task : Variant
Case of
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
