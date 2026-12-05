If ((Value type(Form.assignee)=Is object) && (Form.assignee.id#Null))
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
