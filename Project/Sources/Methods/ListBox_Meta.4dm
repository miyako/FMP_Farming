#DECLARE($item : Object)->$color : Object
var $dark : Boolean
$color:=New object
$dark:=((Form#Null) ? False : ((Value type(Form.darkMode)=Is boolean) && Form.darkMode))
$color.fill:=((($item#Null) && (Value type($item.fillColor)=Is text)) ? $item.fillColor : (($dark) ? "#262C34" : "#FFFFFF"))
$color.stroke:=((($item#Null) && (Value type($item.fontColor)=Is text)) ? $item.fontColor : (($dark) ? "#F3F4F6" : "#111827"))
If (FORM Event.isRowSelected)
	If (($item#Null) && (Value type($item.selection)=Is object))
		$color.fill:=$item.selection.fill
		$color.stroke:=$item.selection.stroke
	Else
		$color.fill:=($dark) ? "#475569" : "#E5E7EB"
		$color.stroke:=($dark) ? "#F1F5F9" : "#1F2937"
	End if
	$color.fontWeight:="bold"
End if
return ($color)
