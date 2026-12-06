#DECLARE($style : Text; $dark : Boolean)->$result : Integer
If ($dark)
	Case of
		: ($style="Blue")
			return (Board_RGB(62; 111; 168))
		: ($style="Green")
			return (Board_RGB(62; 122; 82))
		: ($style="Yellow")
			return (Board_RGB(138; 116; 52))
		: ($style="Red")
			return (Board_RGB(138; 58; 58))
		: ($style="Purple")
			return (Board_RGB(106; 74; 138))
		: ($style="Gray")
			return (Board_RGB(90; 90; 90))
		: (True)
			return (Board_RGB(74; 74; 74))
	End case
Else
	Case of
		: ($style="Blue")
			return (Board_RGB(139; 205; 233))
		: ($style="Green")
			return (Board_RGB(130; 188; 84))
		: ($style="Yellow")
			return (Board_RGB(243; 188; 43))
		: ($style="Red")
			return (Board_RGB(248; 193; 197))
		: ($style="Purple")
			return (Board_RGB(177; 93; 204))
		: ($style="Gray")
			return (Board_RGB(170; 170; 170))
		: (True)
			return (Board_RGB(208; 208; 208))
	End case
End if
