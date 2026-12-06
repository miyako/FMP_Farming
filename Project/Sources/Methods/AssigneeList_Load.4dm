var $a : Variant
var $item : Object
var $sel : 4D.EntitySelection
var $fg : Integer
var $bg : Integer
var $dark : Boolean
OBJECT GET RGB COLORS(*; "refColorScheme"; $fg; $bg)
$dark:=($bg<8421504)
Form.darkMode:=$dark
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
	$item.fillColor:=Board_CardFill($a.kanbanStyle; $dark)
	$item.strokeColor:=Board_CardStroke($a.kanbanStyle; $dark)
	$item.fontColor:=$dark ? "#F3F4F6" : "#111827"
	$item.selection:=Board_CardSelect($a.kanbanStyle; $dark)
	Form.assignees.push($item)
End for each
Form.selectedAssignee:=Null
Form.message:=""
