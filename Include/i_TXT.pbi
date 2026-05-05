; *********************************************************************************************
; i_TXT.pbi: for In_PureAmp only by Peace^TST 27.07.2017 / 11:20
; *********************************************************************************************

CompilerIf	Defined(IsXUP, #PB_Constant)	=	0
	#IsXUP	=	1
CompilerEndIf

CompilerIf	#IsXUP
	XIncludeFile	"i_XUP.pbi"	
CompilerEndIf

ProcedureC	TXT_LoadText(File$)
	
	Protected	hGL	=	UseGadgetList(WindowID(#W_Main))

	ResizeWindow(#W_Main, #PB_Ignore, #PB_Ignore, #PA_WinMaxW*0.64, #PA_WinMaxH)
	EditorGadget(#ID_TXT, 0, 0, #PA_WinMaxW*0.64, #PA_WinMaxH, #PB_Editor_WordWrap)
	SetGadgetFont(#ID_TXT, LoadFont(#ID_TXT, "Courier", 10))
	
	CompilerIf	#IsXUP
		
		Protected	XUP.RS_XUP, iSize
		
		With	XUP
			\IN_Ptr	=	@File$
			Select	XUP::Unpack(@XUP)
				Case	#XUPERR_OK			:	iSize	=	SendMessage_(GadgetID(#ID_TXT), #WM_SETTEXT, 0, \OUT_Ptr)
				Case	#XUPERR_NOTPACKED	:	iSize	=	SendMessage_(GadgetID(#ID_TXT), #WM_SETTEXT, 0, \IN_Ptr)
			EndSelect
			XUP::Free(@XUP)
		EndWith
		
	CompilerElse
		
		Protected	iSize, *Ptr
		
		If	ReadFile(#ID_TXT, File$)
			
			iSize	=	Lof(#ID_TXT)
			*Ptr	=	MemAlloc(iSize+SizeOf(Long))
			
			If	*Ptr	And	MemSize(*Ptr)	>	0
				ReadData(#ID_TXT, *Ptr, iSize)
				iSize	=	SendMessage_(GadgetID(#ID_TXT), #WM_SETTEXT, 0, *Ptr)
				MemFree(*Ptr)
			EndIf
			
			CloseFile(#ID_TXT)
			
		EndIf
		
	CompilerEndIf
	
	FreeFont(#ID_TXT)
	
	; *** Text correct initialized?
	If	iSize
		ShowWindow_(WindowID(#W_Main), #SW_SHOWNORMAL)
		UpdateWindow_(WindowID(#W_Main))
		Sleep_(300)
	EndIf
	
	UseGadgetList(hGL)
	
	ProcedureReturn	iSize
	
EndProcedure
; IDE Options = PureBasic 5.44 LTS (Windows - x86)
; CursorPosition = 2
; Folding = w
; EnableXP