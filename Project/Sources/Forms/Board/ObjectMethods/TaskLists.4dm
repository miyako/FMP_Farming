var $dark : Variant
var $data : Object
var $event : Object
var $hiFill : Variant
var $hiStroke : Variant
var $hit : Variant
var $it : Variant
var $item : Object
var $laneIdx : Integer
var $ok : Boolean
var $selID : Variant
var $status : Object
var $taskID : Integer
var $txt : Text
Case of
	: (FORM Event.code=On Selection Change)
		Case of
			: (FORM Event.objectName="laneList0")
				Form.selectedTask:=Form.lane0Current
			: (FORM Event.objectName="laneList1")
				Form.selectedTask:=Form.lane1Current
			: (FORM Event.objectName="laneList2")
				Form.selectedTask:=Form.lane2Current
			: (FORM Event.objectName="laneList3")
				Form.selectedTask:=Form.lane3Current
		End case
		If ((Value type(Form.selectedTask)=Is object) && (Form.selectedTask.title#Null))
			Form.selectedTaskTitle:="選択中: "+Form.selectedTask.title
		Else
			Form.selectedTaskTitle:=""
		End if
		$selID:=0
		If ((Value type(Form.selectedTask)=Is object) && (Form.selectedTask.id#Null))
			$selID:=Form.selectedTask.id
		End if
		$dark:=Form.darkMode
		$hiFill:=$dark ? Board_RGB(30;58;95) : Board_RGB(219;234;254)
		$hiStroke:=$dark ? Board_RGB(96;165;250) : Board_RGB(37;99;235)
		For each ($it; Form.lane0)
			$hit:=($it.id=$selID)
			$it.fillColor:=$hit ? $hiFill : $it.baseFill
			$it.strokeColor:=$hit ? $hiStroke : $it.baseStroke
			$it.selected:=$hit
		End for each
		For each ($it; Form.lane1)
			$hit:=($it.id=$selID)
			$it.fillColor:=$hit ? $hiFill : $it.baseFill
			$it.strokeColor:=$hit ? $hiStroke : $it.baseStroke
			$it.selected:=$hit
		End for each
		For each ($it; Form.lane2)
			$hit:=($it.id=$selID)
			$it.fillColor:=$hit ? $hiFill : $it.baseFill
			$it.strokeColor:=$hit ? $hiStroke : $it.baseStroke
			$it.selected:=$hit
		End for each
		For each ($it; Form.lane3)
			$hit:=($it.id=$selID)
			$it.fillColor:=$hit ? $hiFill : $it.baseFill
			$it.strokeColor:=$hit ? $hiStroke : $it.baseStroke
			$it.selected:=$hit
		End for each
	: (FORM Event.code=On Double Clicked)
		Case of
			: (FORM Event.objectName="laneList0")
				$item:=Form.lane0Current
			: (FORM Event.objectName="laneList1")
				$item:=Form.lane1Current
			: (FORM Event.objectName="laneList2")
				$item:=Form.lane2Current
			: (FORM Event.objectName="laneList3")
				$item:=Form.lane3Current
		End case
		If ((Value type($item)=Is object) && ($item.id#Null))
			$data:=New object("isNew"; False; "task"; $item)
			OpenModal("TaskEdit"; "タスク編集"; $data)
			Board_Refresh
		End if
	: (FORM Event.code=On Begin Drag Over)
		$event:=FORM Event
		$ok:=False
		Case of
			: ($event.objectName="laneList0")
				If (($event.row>0) && ($event.row<=Form.lane0.length))
					$item:=Form.lane0[$event.row-1]
					If ((Value type($item)=Is object) && ($item.id#Null))
						SET TEXT TO PASTEBOARD(String($item.id))
						$ok:=True
					End if
				End if
			: ($event.objectName="laneList1")
				If (($event.row>0) && ($event.row<=Form.lane1.length))
					$item:=Form.lane1[$event.row-1]
					If ((Value type($item)=Is object) && ($item.id#Null))
						SET TEXT TO PASTEBOARD(String($item.id))
						$ok:=True
					End if
				End if
			: ($event.objectName="laneList2")
				If (($event.row>0) && ($event.row<=Form.lane2.length))
					$item:=Form.lane2[$event.row-1]
					If ((Value type($item)=Is object) && ($item.id#Null))
						SET TEXT TO PASTEBOARD(String($item.id))
						$ok:=True
					End if
				End if
			: ($event.objectName="laneList3")
				If (($event.row>0) && ($event.row<=Form.lane3.length))
					$item:=Form.lane3[$event.row-1]
					If ((Value type($item)=Is object) && ($item.id#Null))
						SET TEXT TO PASTEBOARD(String($item.id))
						$ok:=True
					End if
				End if
		End case
		If ($ok)
			RETURN(0)
		Else
			RETURN(-1)
		End if
	: (FORM Event.code=On Drag Over)
		$txt:=Get text from pasteboard
		If ((Value type($txt)=Is text) && (Num($txt)>0))
			RETURN(0)
		Else
			RETURN(-1)
		End if
	: (FORM Event.code=On Drop)
		$event:=FORM Event
		$laneIdx:=-1
		Case of
			: ($event.objectName="laneList0")
				$laneIdx:=0
			: ($event.objectName="laneList1")
				$laneIdx:=1
			: ($event.objectName="laneList2")
				$laneIdx:=2
			: ($event.objectName="laneList3")
				$laneIdx:=3
		End case
		If (($laneIdx>=0) && (Value type(Form.laneStatuses)=Is collection) && ($laneIdx<Form.laneStatuses.length))
			$taskID:=Num(Get text from pasteboard)
			If ($taskID>0)
				$status:=Task_Move($taskID; Form.laneStatuses[$laneIdx])
				If ($status.success)
					Board_Refresh
				Else
					Form.message:=$status.message
				End if
			End if
		End if
End case
