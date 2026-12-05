Case of
	: (FORM Event.code=On Selection Change)
		Case of
			: (FORM Event.objectName="laneList0") Form.selectedTask:=Form.lane0Current
			: (FORM Event.objectName="laneList1") Form.selectedTask:=Form.lane1Current
			: (FORM Event.objectName="laneList2") Form.selectedTask:=Form.lane2Current
			: (FORM Event.objectName="laneList3") Form.selectedTask:=Form.lane3Current
		End case
		If ((Value type(Form.selectedTask)=Is object) && (Form.selectedTask.title#Null))
			Form.selectedTaskTitle:="選択中: "+Form.selectedTask.title
		Else
			Form.selectedTaskTitle:=""
		End if
	: (FORM Event.code=On Double Click)
		Case of
			: (FORM Event.objectName="laneList0") $item:=Form.lane0Current
			: (FORM Event.objectName="laneList1") $item:=Form.lane1Current
			: (FORM Event.objectName="laneList2") $item:=Form.lane2Current
			: (FORM Event.objectName="laneList3") $item:=Form.lane3Current
		End case
		If ((Value type($item)=Is object) && ($item.id#Null))
			$data:=New object("isNew"; False; "task"; $item)
			DIALOG("TaskEdit"; $data)
			Board_Refresh
		End if
End case
