Case of
	: (FORM Event.code=On Clicked)
		Case of
			: (FORM Event.objectName="newButton")
				DIALOG("AssigneeEdit"; New object("isNew"; True))
				AssigneeList_Load
			: (FORM Event.objectName="editButton")
				If ((Value type(Form.selectedAssignee)=Is object) && (Form.selectedAssignee.id#Null))
					DIALOG("AssigneeEdit"; New object("isNew"; False; "assignee"; Form.selectedAssignee))
					AssigneeList_Load
				End if
			: (FORM Event.objectName="deleteButton")
				If ((Value type(Form.selectedAssignee)=Is object) && (Form.selectedAssignee.id#Null))
					If (CONFIRM("この担当者を削除しますか？")=1)
						$status:=Assignee_Delete(Form.selectedAssignee.id)
						If ($status.success)
							AssigneeList_Load
						Else
							Form.message:=$status.message
						End if
					End if
				End if
	End case
	: (FORM Event.code=On Double Click)
		If ((Value type(Form.selectedAssignee)=Is object) && (Form.selectedAssignee.id#Null))
			DIALOG("AssigneeEdit"; New object("isNew"; False; "assignee"; Form.selectedAssignee))
			AssigneeList_Load
		End if
End case
