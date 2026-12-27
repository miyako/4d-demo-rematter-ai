// Form method of Workspace. A form method receives no parameters: start-up messages arrive as Form properties.
Case of
	: (FORM Event.code=On Load)
		WS_Load("")
		If (Form.lots.length>0)
			// Open on the first lot so the first window shows a complete inspector.
			Form.currentLot:=Form.lots[0]
			LISTBOX SELECT ROW(*; "lotList"; 1; lk replace selection)
		End if
		WS_Detail
		If (Value type(Form.seedError)=Is text)
			If (Form.seedError#"")
				Form.statusMessage:=Form.seedError
			End if
		End if
		If (Value type(Form.startupWarning)=Is text)
			If (Form.startupWarning#"")
				Form.statusMessage:=Form.startupWarning
			End if
		End if
End case
