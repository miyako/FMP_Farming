#DECLARE($params : Object)
var $file : 4D.File
var $dbg : 4D.File
var $seed : Object
var $status : Object
var $map : Object
var $sel : 4D.EntitySelection
var $tasks : Collection
var $aID : Integer
var $key : Text

Folder("/PACKAGE/out").create()
$dbg:=File("/PACKAGE/out/seed_debug.txt")

$file:=File("/PACKAGE/Resources/seed/farming_seed.json")
If (Not($file.exists))
	$dbg.setText("missing seed file")
	RETURN({success: False; message: "seed file missing"})
End if
$dbg.setText("start")

$seed:=JSON Parse($file.getText())
$dbg.setText("json parsed")

$sel:=ds.Attachments.all()
$dbg.setText("attachments sel")
$sel.drop()
$dbg.setText("attachments dropped")

$sel:=ds.Tasks.all()
$dbg.setText("tasks sel")
$sel.drop()
$dbg.setText("tasks dropped")

$sel:=ds.Assignees.all()
$dbg.setText("assignees sel")
$sel.drop()
$dbg.setText("assignees dropped")

$sel:=ds.SystemSettings.all()
$dbg.setText("settings sel")
$sel.drop()
$dbg.setText("settings dropped")

$map:=New object()
$dbg.setText("before fromCollection assignees")
$assignees:=ds.Assignees.fromCollection($seed.assignees)
$dbg.setText("assignees imported")

$sel:=ds.Assignees.all()
For each ($a; $sel)
	If ($a.sourceKey#Null)
		$key:=$a.sourceKey
		$map[$key]:=$a.ID
	End if
End for each
$dbg.setText("map built")

$tasks:=$seed.tasks
$dbg.setText("tasks collection")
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
$dbg.setText("tasks prepared")

$created:=ds.Tasks.fromCollection($tasks)
$dbg.setText("tasks imported")
$settings:=ds.SystemSettings.fromCollection($seed.systemSettings)
$dbg.setText("settings imported")

$status:={success: True; tasks: $created.length; assignees: $assignees.length; settings: $settings.length}
$dbg.setText("done "+JSON Stringify($status))
RETURN($status)
