#DECLARE($item : Object)->$color : Object
var $dark : Boolean
$color:=New object
$dark:=((Form#Null) ? False : ((Value type(Form.darkMode)=Is boolean) && Form.darkMode))
$color.fill:=((($item#Null) && (Value type($item.fillColor)=Is text)) ? $item.fillColor : (($dark) ? "#262C34" : "#FFFFFF"))
$color.stroke:=((($item#Null) && (Value type($item.fontColor)=Is text)) ? $item.fontColor : (($dark) ? "#F3F4F6" : "#111827"))
If (FORM Event.isRowSelected)
	If ($dark)
		$color.fill:="#334155"
		$color.stroke:="#F1F5F9"
	Else
		$color.fill:="#DBEAFE"
		$color.stroke:="#1E3A8A"
	End if
	$color.fontWeight:="bold"
End if
return ($color)
