; *********************************************************************************************
; i_HTM.pbi: for In_PureAmp only by Peace^TST 27.07.2017 / 11:21
; *********************************************************************************************

ProcedureC	HTM_LoadHtml(File$)
	
	Protected	hGL	=	UseGadgetList(WindowID(#W_Main))
	
	If	ReadFile(#ID_HTM, File$)
		
		iSize	=	Lof(#ID_HTM)
		
		If	iSize
			
			*Ptr	=	MemAlloc(iSize+SizeOf(Long))
			
			If	*Ptr	And	MemSize(*Ptr)
				
				ReadData(#ID_HTM, *Ptr, iSize)
				
				ResizeWindow(#W_Main, #PB_Ignore, #PB_Ignore, #PA_WinMaxW, #PA_WinMaxH)
				WebGadget(#ID_HTM, 0, 0, #PA_WinMaxW, #PA_WinMaxH, #Null$)	;"file:///" + File$)
				SetGadgetItemText(#ID_HTM, #PB_Web_HtmlCode, PeekS(?l_DOCTYPE) + PeekS(*Ptr))
				
				MemFree(*Ptr)
				
				ShowWindow_(WindowID(#W_Main), #SW_SHOWNORMAL)
				UpdateWindow_(WindowID(#W_Main))
				Sleep_(300)
				
			EndIf
			
		EndIf
		
		CloseFile(#ID_HTM)
			
	EndIf
	
	UseGadgetList(hGL)
	
	ProcedureReturn	IsGadget(#ID_HTM)
	
	DataSection
		l_DOCTYPE:	:	Data.s	"<!DOCTYPE html><html><head><meta http-equiv=" + #DQUOTE$ + "x-ua-compatible" + #DQUOTE$ + " content=" + #DQUOTE$ + "ie=edge" + #DQUOTE$ + " />"
	EndDataSection
	
EndProcedure
; IDE Options = PureBasic 5.44 LTS (Windows - x86)
; CursorPosition = 1
; Folding = -
; EnableXP