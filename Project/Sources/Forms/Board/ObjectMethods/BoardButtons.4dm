var $data : Object
var $task : Variant
Case of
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
