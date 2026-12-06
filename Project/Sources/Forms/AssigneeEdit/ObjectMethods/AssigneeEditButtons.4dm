var $data : Object
var $status : Object
Case of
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
