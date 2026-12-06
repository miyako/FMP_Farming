#DECLARE($style : Text; $dark : Boolean)->$sel : Object
$sel:=New object
If ($dark)
	Case of
		: ($style="Blue")
			$sel.fill:="#3B82F6"
			$sel.stroke:="#F8FAFC"
		: ($style="Green")
			$sel.fill:="#22C55E"
			$sel.stroke:="#052E16"
		: ($style="Yellow")
			$sel.fill:="#EAB308"
			$sel.stroke:="#422006"
		: ($style="Red")
			$sel.fill:="#EF4444"
			$sel.stroke:="#450A0A"
		: ($style="Purple")
			$sel.fill:="#A855F7"
			$sel.stroke:="#2E1065"
		: ($style="Gray")
			$sel.fill:="#9CA3AF"
			$sel.stroke:="#111827"
		: (True)
			$sel.fill:="#9CA3AF"
			$sel.stroke:="#111827"
	End case
Else
	Case of
		: ($style="Blue")
			$sel.fill:="#DBEAFE"
			$sel.stroke:="#1E40AF"
		: ($style="Green")
			$sel.fill:="#DCFCE7"
			$sel.stroke:="#166534"
		: ($style="Yellow")
			$sel.fill:="#FEF9C3"
			$sel.stroke:="#854D0E"
		: ($style="Red")
			$sel.fill:="#FEE2E2"
			$sel.stroke:="#991B1B"
		: ($style="Purple")
			$sel.fill:="#F3E8FF"
			$sel.stroke:="#6B21A8"
		: ($style="Gray")
			$sel.fill:="#E5E7EB"
			$sel.stroke:="#1F2937"
		: (True)
			$sel.fill:="#E5E7EB"
			$sel.stroke:="#1F2937"
	End case
End if
return ($sel)
