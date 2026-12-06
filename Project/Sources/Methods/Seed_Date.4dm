#DECLARE($v : Variant)->$result : Variant
var $t : Integer
If ($v=Null)
	return (Null)
End if
$t:=Value type($v)
If ($t=Is date)
	return ($v)
End if
If ($t=Is text)
	If ($v="")
		return (Null)
	End if
	return (Date($v))
End if
return (Null)
