var $dark : Variant
var $hiFill : Variant
var $hiStroke : Variant
var $hit : Variant
var $it : Variant
var $selID : Variant
var $status : Object
Case of
	: (FORM Event.code=On Clicked)
		Case of
			: (FORM Event.objectName="newButton")
				OpenModal("AssigneeEdit"; "担当者編集"; New object("isNew"; True))
				AssigneeList_Load
			: (FORM Event.objectName="editButton")
				If ((Value type(Form.selectedAssignee)=Is object) && (Form.selectedAssignee.id#Null))
					OpenModal("AssigneeEdit"; "担当者編集"; New object("isNew"; False; "assignee"; Form.selectedAssignee))
					AssigneeList_Load
				End if
			: (FORM Event.objectName="deleteButton")
				If ((Value type(Form.selectedAssignee)=Is object) && (Form.selectedAssignee.id#Null))
					CONFIRM("この担当者を削除しますか？")
					If (OK=1)
						$status:=Assignee_Delete(Form.selectedAssignee.id)
						If ($status.success)
							AssigneeList_Load
						Else
							Form.message:=$status.message
						End if
					End if
				End if
	End case
	: (FORM Event.code=On Selection Change)
		$selID:=0
		If ((Value type(Form.selectedAssignee)=Is object) && (Form.selectedAssignee.id#Null))
			$selID:=Form.selectedAssignee.id
		End if
		$dark:=Form.darkMode
		$hiFill:=$dark ? Board_RGB(30;58;95) : Board_RGB(219;234;254)
		$hiStroke:=$dark ? Board_RGB(96;165;250) : Board_RGB(37;99;235)
		For each ($it; Form.assignees)
			$hit:=($it.id=$selID)
			$it.fillColor:=$hit ? $hiFill : $it.baseFill
			$it.strokeColor:=$hit ? $hiStroke : $it.baseStroke
			$it.selected:=$hit
		End for each
	: (FORM Event.code=On Double Clicked)
		If ((Value type(Form.selectedAssignee)=Is object) && (Form.selectedAssignee.id#Null))
			OpenModal("AssigneeEdit"; "担当者編集"; New object("isNew"; False; "assignee"; Form.selectedAssignee))
			AssigneeList_Load
		End if
End case
