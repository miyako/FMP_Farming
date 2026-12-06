#DECLARE($v : Variant)
var $t : Integer
If ($v=Null)
	RETURN(Null)
End if
$t:=Value type($v)
If ($t=Is date)
	RETURN($v)
End if
If ($t=Is text)
	If ($v="")
		RETURN(Null)
	End if
	RETURN(Date($v))
End if
RETURN(Null)
