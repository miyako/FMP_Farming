#DECLARE($params : Object)
var $sel : 4D.EntitySelection
var $max : Integer
var $t : Object

$max:=0
$sel:=ds.Tasks.all()
For each ($t; $sel)
	If (($t.sortOrder#Null) && ($t.sortOrder>$max))
		$max:=$t.sortOrder
	End if
End for each
RETURN($max+1)
