#DECLARE()->$color : Object
var $dark : Boolean
$color:=New object
$dark:=((Form#Null) ? False : ((Value type(Form.darkMode)=Is boolean) && Form.darkMode))
$color.fill:=((This#Null) || (This.fillColor#Null)) ? (($dark) ? Board_RGB(38;44;52) : Board_RGB(255;255;255)) : This.fillColor
$color.stroke:=($dark) ? Board_RGB(243;244;246) : Board_RGB(17;24;39)
If (FORM Event.isRowSelected)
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
