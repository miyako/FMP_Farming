#DECLARE($s : Text)
If ($s="" )
	RETURN(Null)
End if
RETURN(Date($s))
