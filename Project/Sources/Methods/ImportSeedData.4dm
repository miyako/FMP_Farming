#DECLARE($params : Object)->$result : Object
var $file : 4D.File
var $seed : Object
var $status : Object
var $map : Object
var $sel : 4D.EntitySelection
var $tasks : Collection
var $assignees : 4D.EntitySelection
var $created : 4D.EntitySelection
var $settings : 4D.EntitySelection
var $a : Variant
var $t : Object
var $aID : Integer
var $key : Text

$file:=File("/PACKAGE/Resources/seed/farming_seed.json")
If (Not($file.exists))
	return ({success: False; message: "seed file missing"})
End if
$seed:=JSON Parse($file.getText())

$sel:=ds.Attachments.all()
$sel.drop()
$sel:=ds.Tasks.all()
$sel.drop()
$sel:=ds.Assignees.all()
$sel.drop()
$sel:=ds.SystemSettings.all()
$sel.drop()

$map:=New object()
$assignees:=ds.Assignees.fromCollection($seed.assignees)
$sel:=ds.Assignees.all()
For each ($a; $sel)
	If ($a.sourceKey#Null)
		$key:=$a.sourceKey
		$map[$key]:=$a.ID
	End if
End for each

$tasks:=$seed.tasks
For each ($t; $tasks)
	If ($t.startDate#Null)
		$t.startDate:=Seed_Date($t.startDate)
	End if
	If ($t.endDate#Null)
		$t.endDate:=Seed_Date($t.endDate)
	End if
	If ($t.sourceAssigneeKey#Null)
		$key:=$t.sourceAssigneeKey
		If ($map[$key]#Null)
			$aID:=$map[$key]
			$t.assigneeID:=$aID
		End if
	End if
End for each

$created:=ds.Tasks.fromCollection($tasks)
$settings:=ds.SystemSettings.fromCollection($seed.systemSettings)
$status:={success: True; tasks: $created.length; assignees: $assignees.length; settings: $settings.length}
return ($status)
