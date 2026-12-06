var $s : Variant
var $sel : 4D.EntitySelection
Form.systemTitle:=""
Form.companyName:=""
Form.companyPostalCode:=""
Form.companyAddress:=""
Form.companyEmail:=""
Form.companyPhone:=""
Form.kanbanConfig:=""
Form.message:=""
$sel:=ds.SystemSettings.all()
If ($sel.length>0)
	$s:=$sel[0]
	Form.systemTitle:=$s.systemTitle
	Form.companyName:=$s.companyName
	Form.companyPostalCode:=$s.companyPostalCode
	Form.companyAddress:=$s.companyAddress
	Form.companyEmail:=$s.companyEmail
	Form.companyPhone:=$s.companyPhone
	Form.kanbanConfig:=$s.kanbanConfig
End if
