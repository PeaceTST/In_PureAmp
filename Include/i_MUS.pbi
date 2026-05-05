; *********************************************************************************************
; i_MUS.pbi: for In_PureAmp only by Peace^TST 27.07.2017 / 11:49
; *********************************************************************************************

CompilerIf	Defined(IsXUP, #PB_Constant)	=	0
	#IsXUP	=	1
CompilerEndIf

CompilerIf	#IsXUP
	XIncludeFile	"i_XUP.pbi"	
CompilerEndIf

ProcedureC	MUS_LoadMusic(File$)
	
	; No #PB_Any support!!
	
	CompilerIf	#IsXUP
		
		Protected	XUP.RS_XUP
		
		With	XUP
			\IN_Ptr	=	@File$
			Select	XUP::Unpack(@XUP)
				Case	#XUPERR_OK			:	CatchMusic(#ID_MOD, \OUT_Ptr,\OUT_Len)
				Case	#XUPERR_NOTPACKED	:	CatchMusic(#ID_MOD, \IN_Ptr, \IN_Len)
			EndSelect
			XUP::Free(@XUP)
		EndWith
		
	CompilerElse
		
		LoadMusic(#ID_MOD, File$)
		
	CompilerEndIf
	
	If	IsMusic(#ID_MOD)
		PlayMusic(#ID_MOD)
	EndIf

	ProcedureReturn	IsMusic(#ID_MOD)
	
EndProcedure
; IDE Options = PureBasic 5.44 LTS (Windows - x86)
; Folding = w
; EnableXP