#DECLARE($taskID : Integer; $status : Text)->$result : Object
var $t : Variant
var $st : Object

$t:=ds.Tasks.get($taskID)
If ($t=Null)
	return ({success: False; message: "タスクが見つかりません"})
End if
If (($status=Null) || ($status=""))
	return ({success: False; message: "ステータスが不正です"})
End if
If ($t.status=$status)
	return ({success: True; id: $taskID})
End if
$t.status:=$status
$t.sortOrder:=Task_NextSortOrder
$st:=$t.save()
If ($st.success)
	return ({success: True; id: $taskID})
Else
	return ({success: False; message: "移動に失敗しました"})
End if
