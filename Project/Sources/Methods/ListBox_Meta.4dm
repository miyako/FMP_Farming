#DECLARE()->$color : Object
var $dark : Boolean
$color:=New object
If (FORM Event.isRowSelected)
	$dark:=((Form#Null) ? False : ((Value type(Form.darkMode)=Is boolean) && Form.darkMode))
	If ($dark)
		$color.fill:=Board_RGB(30;58;95)
		$color.stroke:=Board_RGB(96;165;250)
	Else
		$color.fill:=Board_RGB(219;234;254)
		$color.stroke:=Board_RGB(37;99;235)
	End if
	$color.fontWeight:="bold"
End if
return ($color)
