#DECLARE($formName : Text; $title : Text; $data : Object)->$result : Boolean
var $window : Integer
var $i : Integer
var $found : Boolean
var $ok : Boolean

$window:=Open form window($formName; Movable form dialog box; Horizontally centered; Vertically centered)
If ($title#"")
	SET WINDOW TITLE($title; $window)
End if
DIALOG($formName; $data)
$ok:=(OK=1)
ARRAY LONGINT($wins; 0)
WINDOW LIST($wins)
$found:=False
For ($i; 1; Size of array($wins))
	If ($wins{$i}=$window)
		$found:=True
	End if
End for
If ($found)
	CLOSE WINDOW($window)
End if
return ($ok)
