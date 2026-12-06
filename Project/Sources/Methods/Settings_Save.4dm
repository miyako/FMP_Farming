#DECLARE($data : Object)->$result : Object
var $sel : 4D.EntitySelection
var $s : Object
var $status : Object

$sel:=ds.SystemSettings.all()
If ($sel.length=0)
	$s:=ds.SystemSettings.new()
	$s.sourceKey:=Generate UUID
Else
	$s:=$sel[0]
End if
$s.systemTitle:=$data.systemTitle
$s.companyName:=$data.companyName
$s.companyPostalCode:=$data.companyPostalCode
$s.companyAddress:=$data.companyAddress
$s.companyEmail:=$data.companyEmail
$s.companyPhone:=$data.companyPhone
$s.kanbanConfig:=$data.kanbanConfig
$status:=$s.save()
If ($status.success)
	return ({success: True})
Else
	return ({success: False; message: "保存に失敗しました"})
End if
