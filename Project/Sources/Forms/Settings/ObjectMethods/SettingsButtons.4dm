var $data : Object
var $status : Object
If (FORM Event.code=On Clicked)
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
