#DECLARE($taskID : Integer; $status : Text)
var $t : Variant
var $st : Object

$t:=ds.Tasks.get($taskID)
If ($t=Null)
	RETURN({success: False; message: "タスクが見つかりません"})
End if
If (($status=Null) || ($status=""))
	RETURN({success: False; message: "ステータスが不正です"})
End if
If ($t.status=$status)
	RETURN({success: True; id: $taskID})
End if
$t.status:=$status
$t.sortOrder:=Task_NextSortOrder
$st:=$t.save()
If ($st.success)
	RETURN({success: True; id: $taskID})
Else
	RETURN({success: False; message: "移動に失敗しました"})
End if
