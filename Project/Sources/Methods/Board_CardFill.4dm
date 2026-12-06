#DECLARE($style : Text; $dark : Boolean)->$result : Integer
If ($dark)
	Case of
		: ($style="Blue")
			return (Board_RGB(31; 58; 95))
		: ($style="Green")
			return (Board_RGB(31; 77; 46))
		: ($style="Yellow")
			return (Board_RGB(90; 74; 31))
		: ($style="Red")
			return (Board_RGB(92; 32; 32))
		: ($style="Purple")
			return (Board_RGB(58; 35; 80))
		: ($style="Gray")
			return (Board_RGB(58; 58; 58))
		: (True)
			return (Board_RGB(42; 42; 42))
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
			return (Board_RGB(221; 221; 221))
	End case
End if
