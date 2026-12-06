#DECLARE($params : Object)
var $status : Object

$status:=ImportSeedData
If ($status.success)
	Board_Refresh
End if
