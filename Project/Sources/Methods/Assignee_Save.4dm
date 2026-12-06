#DECLARE($data : Object)->$result : Object
var $a : Object
var $status : Object

If ($data.fullName=Null) || ($data.fullName="")
	$data.fullName:=($data.lastName#Null ? $data.lastName : "")+" "+($data.firstName#Null ? $data.firstName : "")
	If ($data.fullName=" ")
		$data.fullName:=""
	End if
End if
If ($data.fullName="")
	return ({success: False; message: "名前を入力してください"})
End if

If (($data.assigneeID#Null) && ($data.assigneeID>0))
	$a:=ds.Assignees.get($data.assigneeID)
	If ($a=Null)
		return ({success: False; message: "担当者が見つかりません"})
	End if
Else
	$a:=ds.Assignees.new()
	$a.sourceKey:=Generate UUID
End if
$a.lastName:=$data.lastName
$a.firstName:=$data.firstName
$a.fullName:=$data.fullName
$a.department:=$data.department
$a.phone:=$data.phone
$a.email:=$data.email
$a.kanbanStyle:=$data.kanbanStyle
$status:=$a.save()
If ($status.success)
	return ({success: True; id: $a.ID})
Else
	return ({success: False; message: "保存に失敗しました"})
End if
