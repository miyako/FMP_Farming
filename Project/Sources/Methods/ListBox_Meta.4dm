#DECLARE($item : Object)->$color : Object
var $dark : Boolean
$color:=New object
$dark:=((Form#Null) ? False : ((Value type(Form.darkMode)=Is boolean) && Form.darkMode))
$color.fill:=((($item#Null) && (Value type($item.fillColor)=Is text)) ? $item.fillColor : (($dark) ? "#262C34" : "#FFFFFF"))
$color.stroke:=($dark) ? "#F3F4F6" : "#111827"
If (FORM Event.isRowSelected)
	$color.fill:="#2563EB"
	$color.stroke:="#F8FAFC"
	$color.fontWeight:="bold"
End if
return ($color)
