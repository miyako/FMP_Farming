#DECLARE($assigneeID : Integer)
var $a : Variant
var $sel : 4D.EntitySelection
var $t : Object
var $st : Object
var $cleared : Integer

$a:=ds.Assignees.get($assigneeID)
If ($a=Null)
	RETURN({success: False; message: "担当者が見つかりません"})
End if

$cleared:=0
$sel:=ds.Tasks.all()
For each ($t; $sel)
	If ($t.assigneeID=$assigneeID)
		$t.assigneeID:=Null
		$t.assignee:=Null
		$st:=$t.save()
		If (Not($st.success))
			RETURN({success: False; message: "タスクの更新に失敗しました"})
		End if
		$cleared:=$cleared+1
	End if
End for each

$st:=$a.drop()
If ($st.success)
	RETURN({success: True; clearedTasks: $cleared})
Else
	RETURN({success: False; message: "削除に失敗しました"})
End if
