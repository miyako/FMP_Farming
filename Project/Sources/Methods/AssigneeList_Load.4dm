Form.assignees:=New collection()
$sel:=ds.Assignees.all().orderBy("fullName asc")
For each ($a; $sel)
	$item:=New object
	$item.id:=$a.ID
	$item.sourceKey:=$a.sourceKey
	$item.lastName:=$a.lastName
	$item.firstName:=$a.firstName
	$item.fullName:=$a.fullName
	$item.department:=$a.department
	$item.phone:=$a.phone
	$item.email:=$a.email
	$item.kanbanStyle:=$a.kanbanStyle
	$item.fillColor:=Board_CardFill($a.kanbanStyle)
	$item.strokeColor:=Board_CardStroke($a.kanbanStyle)
	Form.assignees.push($item)
End for each
Form.selectedAssignee:=Null
Form.message:=""
