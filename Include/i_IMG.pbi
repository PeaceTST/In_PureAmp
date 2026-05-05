; ********************************************************************************************
; i_IMG.pbi: 09.12.2013 / 15:49 - PB5.44 / for In_PureAmp only by Peace^TST 29.07.2017 / 22:59
; --------------------------------------------------------------------------------------------
; http://www.martinreddy.net/gfx/2d/IFF.txt
; http://wiki.amigaos.net/wiki/ILBM_IFF_Interleaved_Bitmap
; http://www.etwright.org/lwsdk/docs/filefmts/ilbm.html
; http://amigadev.elowar.com/
; http://www.purebasic.fr/english/viewtopic.php?f=12&t=63222
; ********************************************************************************************

CompilerIf	Defined(IMG_WINAPI,	#PB_Constant)	=	0
	#IMG_WINAPI	=	1	; Windows API ->	0 = off / 1 = on
CompilerEndIf

Enumeration	1
	#IMAGE_ENCODE_DDS
	#IMAGE_ENCODE_DEF
	#IMAGE_ENCODE_GDI
	#IMAGE_ENCODE_GDP	; GDIP
	#IMAGE_ENCODE_GIF
	#IMAGE_ENCODE_IDX
	#IMAGE_ENCODE_IFF
	#IMAGE_ENCODE_PBI	; PB Encoded
EndEnumeration
#IMAGE_ENCODE_ERR	= -1

Global	IMAGE_ENCODE

CompilerIf	Defined(IsIFF, #PB_Constant)	=	0
	#IsIFF	=	1
CompilerEndIf
CompilerIf	Defined(IsDDS, #PB_Constant)	=	0
	#IsDDS	=	1
CompilerEndIf
CompilerIf	Defined(IsIDX, #PB_Constant)	=	0
	#IsIDX	=	1
CompilerEndIf
CompilerIf	Defined(IsGDI, #PB_Constant)	=	0
	#IsGDI	=	1
CompilerEndIf
CompilerIf	Defined(IsXUP, #PB_Constant)	=	0
	#IsXUP	=	1
CompilerEndIf

Macro	LibOpen	(DLL, NAME)			:	DLL	=	LoadLibrary_(NAME)			:	EndMacro
Macro	LibPtr	(DLL, PTR, NAME)	:	PTR	=	GetProcAddress_(DLL, NAME)	:	EndMacro
Macro	LibClose	(DLL)					:	FreeLibrary_(DLL)							:	EndMacro

CompilerIf	#IMG_WINAPI
	
	Macro	MemAlloc(SIZE)				:	GlobalAlloc_(#GMEM_ZEROINIT, SIZE)	:	EndMacro
	Macro	MemFree(PTR)				:	GlobalFree_(PTR)							:	EndMacro
	Macro	MemSize(PTR)				:	GlobalSize_(PTR)							:	EndMacro
	Macro	MemMove(SRC, DST, SIZE)	:	MoveMemory_(DST, SRC, SIZE)			:	EndMacro
	Macro	MemCopy(SRC, DST, SIZE)	:	CopyMemory_(DST, SRC, SIZE)			:	EndMacro
	Macro	MemFill(PTR, SIZE, VAL)	:	FillMemory_(PTR, SIZE, VAL)			:	EndMacro
	
CompilerElse
	
; 	Macro	LibOpen	(DLL, NAME)			:	DLL	=	OpenLibrary(#PB_Any, NAME)	:	EndMacro
; 	Macro	LibPtr	(DLL, PTR, NAME)	:	PTR	=	GetFunction(DLL, NAME)		:	EndMacro
; 	Macro	LibClose	(DLL)					:	CloseLibrary(DLL)							:	EndMacro
	
	Macro	MemAlloc(SIZE)	:	AllocateMemory(SIZE)						:	EndMacro
	Macro	MemFree(PTR)	:	FreeMemory(PTR)							:	EndMacro
	Macro	MemSize(PTR)	:	MemorySize(PTR)							:	EndMacro
	Macro	MemMove(SRC, DST, SIZE)	:	MoveMemory(SRC, DST, SIZE)	:	EndMacro
	Macro	MemCopy(SRC, DST, SIZE)	:	CopyMemory(SRC, DST, SIZE)	:	EndMacro
	Macro	MemFill(PTR, SIZE, VAL)	:	FillMemory(PTR, SIZE, VAL)	:	EndMacro
	
CompilerEndIf

; *** Amiga IFF ***
CompilerIf	#IsIFF
	XIncludeFile	"i_IFF.pbi"
	
	Macro	IFF_CHUNK(a,b,c,d)
		(a)|(b<<8)|(c<<16)|(d<<24)
	EndMacro
	
	#ID_AMSC	=	IFF_CHUNK('A','M','S','C')	; AMOSCopy ripped
	#ID_ANIM	=	IFF_CHUNK('A','N','I','M')	; AMOSCopy ripped
	#ID_ANNO	=	IFF_CHUNK('A','N','N','O')	; Brilliance
	#ID_AUTH	=	IFF_CHUNK('A','U','T','H')	; Autor -> Bitmap Brothers
	#ID_BMHD	=	IFF_CHUNK('B','M','H','D')
	#ID_BODY	=	IFF_CHUNK('B','O','D','Y')
	#ID_CAMG	=	IFF_CHUNK('C','A','M','G')
	#ID_CMAP	=	IFF_CHUNK('C','M','A','P')
	#ID_CNRG	=	IFF_CHUNK('C','N','R','G')
	#ID_COPY	=	IFF_CHUNK('(','C',')',' ')	; Copyright
	#ID_FORM	=	IFF_CHUNK('F','O','R','M')
	#ID_ILBM	=	IFF_CHUNK('I','L','B','M')
	#ID_LIST	=	IFF_CHUNK('L','I','S','T')
	#ID_PROP	=	IFF_CHUNK('P','R','O','P')
	#ID_PBM	=	IFF_CHUNK('P','B','M',' ')
CompilerEndIf

; *** GDI+ ***
CompilerIf	#IsGDI
	#PixelFormatIndexed        = $00010000 ; Indexes into a palette
	#PixelFormatGDI            = $00020000	; Is a GDI-supported format
	#PixelFormatAlpha          = $00040000	; Has an alpha component
	#PixelFormatPAlpha         = $00080000	; Pre-multiplied alpha
	#PixelFormatExtended       = $00100000	; Extended color 16 bits/channel
	#PixelFormatCanonical      = $00200000
	#PixelFormatUndefined      = 0
	#PixelFormatDontCare       = 0
	#PixelFormat1bppIndexed    = (1	| ( 1 << 8)	|	#PixelFormatIndexed	|	#PixelFormatGDI)
	#PixelFormat4bppIndexed    = (2	| ( 4 << 8)	|	#PixelFormatIndexed	|	#PixelFormatGDI)
	#PixelFormat8bppIndexed    = (3	| ( 8 << 8)	|	#PixelFormatIndexed	|	#PixelFormatGDI)
	#PixelFormat16bppGrayScale = (4	| (16 << 8)	|	#PixelFormatExtended) ; $100
	#PixelFormat16bppRGB555    = (5	| (16 << 8)	|	#PixelFormatGDI)
	#PixelFormat16bppRGB565    = (6	| (16 << 8)	|	#PixelFormatGDI)
	#PixelFormat16bppARGB1555  = (7	| (16 << 8)	|	#PixelFormatAlpha		|	#PixelFormatGDI)
	#PixelFormat24bppRGB       = (8	| (24 << 8)	|	#PixelFormatGDI)
	#PixelFormat32bppRGB       = (9	| (32 << 8)	|	#PixelFormatGDI)
	#PixelFormat32bppARGB      = (10 | (32 << 8)	|	#PixelFormatAlpha		|	#PixelFormatGDI		|	#PixelFormatCanonical)
	#PixelFormat32bppPARGB     = (11 | (32 << 8)	|	#PixelFormatAlpha		|	#PixelFormatPAlpha	|	#PixelFormatGDI)
	#PixelFormat48bppRGB       = (12 | (48 << 8)	|	#PixelFormatExtended)
	#PixelFormat64bppARGB      = (13 | (64 << 8)	|	#PixelFormatAlpha		|	#PixelFormatCanonical|	#PixelFormatExtended)
	#PixelFormat64bppPARGB     = (14 | (64 << 8)	|	#PixelFormatAlpha		|	#PixelFormatPAlpha	|	#PixelFormatExtended)
	#PixelFormatMax            =  15
	
	CompilerIf Defined(GdiplusStartupInput, #PB_Structure) = 0
		Structure GdiplusStartupInput
			GdiPlusVersion.l
			*DebugEventCallback.Debug_Event
			SuppressBackgroundThread.i
			SuppressExternalCodecs.i
		EndStructure
	CompilerEndIf 
	CompilerIf Defined(StreamObject, #PB_Structure) = 0
		Structure	StreamObject
			block.i
			*bits
			stream.ISTREAM
		EndStructure
	CompilerEndIf
	
	Prototype.i	GdiplusStartup(*token, *input, Mode)
	Prototype.i	GdipCreateBitmapFromStream(stream , *img)
	Prototype.i	GdipGetImageWidth(*img, *Width)
	Prototype.i	GdipGetImageHeight(*img, *Height)
	Prototype.i	GdipGetImagePixelFormat(*img, *Format)
	Prototype.i	GdipCreateFromHDC(*hdc, *gfx)
	Prototype.i	GdipDrawImageRectI(*gfx, *img, x, y, Width, Height)
	Prototype.i	GdipDeleteGraphics(*gfx) 
	Prototype.i	GdipDisposeImage(*img)
	Prototype.i	GdiplusShutdown(*token)
	Prototype.i	GdipDrawImage(*gfx, *img, x, y)
	Prototype.i	GdipCreateBitmapFromFile(*p, *image)
	Prototype.i	GdipCreateHBITMAPFromBitmap(*image, *ID, Mode)
	
	Global	DLL_GDI
	
	ProcedureC	GDIP_Init()
		If	DLL_GDI	=	#Null
			LibOpen(DLL_GDI,	"gdiplus.dll")
			If	DLL_GDI
				LibPtr(DLL_GDI,	Global	GdiplusStartup.GdiplusStartup,									"GdiplusStartup")
				LibPtr(DLL_GDI,	Global	GdipCreateBitmapFromStream.GdipCreateBitmapFromStream,	"GdipCreateBitmapFromStream")
				LibPtr(DLL_GDI,	Global	GdipGetImageWidth.GdipGetImageWidth,							"GdipGetImageWidth")
				LibPtr(DLL_GDI,	Global	GdipGetImageHeight.GdipGetImageHeight,							"GdipGetImageHeight")
				LibPtr(DLL_GDI,	Global	GdipGetImagePixelFormat.GdipGetImagePixelFormat,			"GdipGetImagePixelFormat")
				LibPtr(DLL_GDI,	Global	GdipCreateFromHDC.GdipCreateFromHDC,							"GdipCreateFromHDC")
				LibPtr(DLL_GDI,	Global	GdipDrawImageRectI.GdipDrawImageRectI,							"GdipDrawImageRectI")
				LibPtr(DLL_GDI,	Global	GdipDeleteGraphics.GdipDeleteGraphics,							"GdipDeleteGraphics")
				LibPtr(DLL_GDI,	Global	GdipDisposeImage.GdipDisposeImage,								"GdipDisposeImage")
				LibPtr(DLL_GDI,	Global	GdiplusShutdown.GdiplusShutdown,									"GdiplusShutdown")
				LibPtr(DLL_GDI,	Global	GdipDrawImage.GdipDrawImage,										"GdipDrawImage")
				LibPtr(DLL_GDI,	Global	GdipCreateBitmapFromFile.GdipCreateBitmapFromFile,			"GdipCreateBitmapFromFile")
				LibPtr(DLL_GDI,	Global	GdipCreateHBITMAPFromBitmap.GdipCreateHBITMAPFromBitmap,	"GdipCreateHBITMAPFromBitmap")
			EndIf
		EndIf
		ProcedureReturn	DLL_GDI
	EndProcedure
	ProcedureC	GDIP_Free()
		If	DLL_GDI	;And	IsLibrary(DLL_GDI)
			LibClose(DLL_GDI)
		EndIf
		DLL_GDI	=	#Null
	EndProcedure
	ProcedureC	GDIP_LoadImage(Image, File$)
		
		; https://msdn.microsoft.com/en-us/library/bb882579(v=vs.110).aspx
		; GDI+Format: BMP|JPG|ICO|PNG|TIF|WMF|EMF|GIF
		
		Protected	t$
		
		;If	LoadImage(Image, File$)	=	0
		
		If	GDIP_Init()
			
			t$	=	Space(Len(File$) * SizeOf(Unicode) + SizeOf(Unicode))
			PokeS(@t$, File$, -1, #PB_Unicode)
			*p	=	SysAllocString_(@t$)
			
			input.GdiplusStartupInput
			input\GdiPlusVersion	=	1
			
			GdiplusStartup(@*token, @input, #Null)
			GdipCreateBitmapFromFile(*p, @*image)
			GdipGetImageWidth(*image, @Width)
			GdipGetImageHeight(*image, @Height)
			
			If	Width	>	0	And	Height	>	0
				GdipCreateHBITMAPFromBitmap(*image, @ID, -1)
				CreateImage(Image, Width, Height, 32, #PB_Image_Transparent)
				StartDrawing(ImageOutput(Image))
				;DrawingMode(#PB_2DDrawing_AllChannels)
				DrawAlphaImage(ID, 0, 0)
				StopDrawing()
			EndIf
			
			GdipDisposeImage(*image)
			GdiplusShutdown(*token)
			
			SysFreeString_(*p)
			
			GDIP_Free()
			
		EndIf
		
		;EndIf
		
		If	IsImage(Image)
			IMAGE_ENCODE	=	#IMAGE_ENCODE_GDP
		EndIf

		ProcedureReturn	IsImage(Image)
		
	EndProcedure
CompilerEndIf

; *** DDS ***
CompilerIf	#IsDDS
	XIncludeFile	"i_DDS.pbi"
CompilerEndIf

; *** IDX ***
CompilerIf	#IsIDX
	#DXLOCKF_READ				=	0
	#CLSCTX_INPROC_SERVER	=	1

	CompilerIf	Defined(nIDXSurfaceFactory, #PB_Interface)	=	#False
		Interface	nIDXSurfaceFactory
			QueryInterface(a.l, b.l)
			AddRef()
			Release()
			CreateSurface(a.l, b.l, c.l, d.l, e.l, f.l, g.l, h.l)
			CreateFromDDSurface(a.l, b.l, c.l, d.l, e.l, f.l)
			LoadImage(a.p-bstr, b.l, c.l, d.l, e.l, f.l)
			LoadImageFromStream(a.l, b.l, c.l, d.l, e.l, f.l)
			CopySurfaceToNewFormat(a.l, b.l, c.l, d.l, e.l)
			CreateD3DRMTexture(a.l, b.l, c.l, d.l, e.l)
			BitBlt(a.l, b.l, c.l, d.l, e.l)
		EndInterface
	CompilerEndIf

	DataSection
		CLSID_DXTransformFactory:
		Data.l	$D1FE6762
		Data.w	$FC48,$11D0
		Data.b	$88,$3A,$3C,$8B,$00,$C1,$00,$00

		IID_IDXTransformFactory:
		Data.l	$6A950B2B
		Data.w	$A971,$11D1
		Data.b	$81,$C8,$00,$00,$F8,$75,$57,$DB

		IID_IDXSurfaceFactory:
		Data.l	$144946F5
		Data.w	$C4D4,$11D1
		Data.b	$81,$D1,$00,$00,$F8,$75,$57,$DB

		IID_IDXSurface:
		Data.l	$B39FD73F
		Data.w	$E139,$11D1
		Data.b	$90,$65,$00,$C0,$4F,$D9,$18,$9D
	EndDataSection

	Procedure	_CreateStreamFromMem(*Memory, Size)

		Static	*mem	=	#NUL

		Protected	*ptr
		Protected	Stream.IStream
		
		If	*mem
			If	GlobalSize_(*mem)
				GlobalFree_(*mem)
			EndIf
			*mem	=	#NUL
			ProcedureReturn
		EndIf

		If	Size	<=	#NUL	:	ProcedureReturn	:	EndIf
		
		*mem	=	GlobalAlloc_(#GMEM_MOVEABLE, Size)

		If	*mem
			*ptr	=	GlobalLock_(*mem)
			If	*ptr
				MemCopy(*Memory, *ptr, Size)
				CreateStreamOnHGlobal_(*mem, #True, @Stream)
				GlobalUnlock_(*mem)
			EndIf
			If Stream	=	#NUL	: GlobalFree_(*mem)	:	*mem	=	#NUL	:	EndIf
		EndIf
		
		ProcedureReturn	Stream

	EndProcedure

CompilerEndIf

; *** XUP ***
CompilerIf	#IsXUP
	XIncludeFile	"i_XUP.pbi"
CompilerEndIf

ProcedureC	IMG_CountColors(Image)
	
	; only 24/32 bit
	
	If	IsImage(Image)
		
		Protected.i c, n, s
		
		Protected	*m	=	MemAlloc($00FFFFFF/7)
		Protected	*p.ASCII, *b.LONG
		
		If	StartDrawing(ImageOutput(Image))
			
			*b	=	DrawingBuffer()
			*f	=	*b	+	DrawingBufferPitch()	*	OutputHeight()
			
			If	DrawingBufferPixelFormat()&(#PB_PixelFormat_32Bits_RGB|#PB_PixelFormat_32Bits_BGR)
				s	=	SizeOf(RGBQUAD)
			Else	; default 24bit = 3 bytes per pixel
				s	=	SizeOf(RGBTRIPLE)
			EndIf
			
			While	*b	<	*f
				
				c	=	*b\l	&	$00FFFFFF
				
				*p	=	*m	+	c	>>	3
				
				If	*p\a	 & 1 << (c & 7) = 0
					
					*p\a	 | 1 << (c & 7)
					
					n	+	1
					
				EndIf
				
				*b	+	s
				
			Wend
			
			StopDrawing()
			
		EndIf
		
		MemFree(*m)
		
		ProcedureReturn n
		
	EndIf

EndProcedure
ProcedureC	IMG_CatchImage(Image, *Memory, iSize=#Null)
	
	; *******************************************************************************
	; Format: ANIM / APNG / BMP / DDS / ICO / IFF / GIF / PNG / EMF / WMF / JPG / TIF
	; *******************************************************************************
	
	; BMP / ICO Default Encoder
	RetVal	=	CatchImage(Image, *Memory)
	If	RetVal
		If	Image	<>	#PB_Any	:	RetVal	=	Image	:	EndIf
		IMAGE_ENCODE	=	#IMAGE_ENCODE_DEF	:	ProcedureReturn	RetVal
	EndIf
	
	Protected	*hDC
	
	If	iSize	>	*Memory	; Bytesize
		iSize	-	*Memory
	ElseIf	iSize	<=	#Null
		iSize	=	MemSize(*Memory)
	EndIf
	
	; *** IFF ILBM Amiga ***
	CompilerIf	#IsIFF
		If	PeekL(*Memory)=#ID_FORM	And	(PeekL(*Memory+8)=#ID_ILBM	Or	PeekL(*Memory+8)=#ID_PBM Or PeekL(*Memory+8)=#ID_ANIM)
			
			;*Ptr	=	AllocateMemory(iSize)
			;MemCopy(*Memory, *Ptr, iSize)	; Wichtig! TinyIFF ändert Daten in Bildspeicher
			
			If	PeekL(*Memory+8)	=	#ID_ANIM
				n	=	12	; Offset auf 1. Frame
			Else
				n	=	0	; kein IFF-Anim
			EndIf
			
			;RetVal	=	TinyIFF::Catch(Image, *Ptr+n, iSize-n)
			RetVal	=	TinyIFF::Catch(Image, *Memory+n, iSize-n)
			
			;MemFree(*Ptr)
			
			If	RetVal
				If	Image	<>	#PB_Any	:	RetVal	=	Image	:	EndIf
				IMAGE_ENCODE	=	#IMAGE_ENCODE_IFF	:	ProcedureReturn RetVal
			Else
				ProcedureReturn	#IMAGE_ENCODE_ERR
			EndIf
			
		EndIf
	CompilerEndIf
	
	; DDS Encoder
	CompilerIf	#IsDDS
		If	PeekL(*Memory)	=	#MIP_ImageFlags_DDS	And	MIP_CheckImageFormat(*Memory, @ImageFlags.__MIP_ImageInfo)
			RetVal	=	MIP_CatchDDSImage(Image, *Memory, @ImageFlags)
			If	Image	<>	#PB_Any	:	RetVal	=	Image	:	EndIf
			IMAGE_ENCODE	=	#IMAGE_ENCODE_DDS	:	ProcedureReturn	RetVal
		EndIf
	CompilerEndIf
	
	; IDX = BMP / GIF / PNG / JPG / ICO Encoder
	CompilerIf	#IsIDX
		;http://forums.purebasic.com/german/viewtopic.php?f=6&t=28276&sid=90992cfeb78c622da42ee4a461f92154
		
		RetVal	=	CoInitialize_(0)
		
		If RetVal = #S_FALSE	Or	RetVal = #S_OK

			Protected	dxtf.IDXTransformFactory
			Protected	dxsf.nIDXSurfaceFactory
			Protected	iStream.IStream
			Protected	surf.IDXSurface
			Protected	lock.IDXDCLock
			Protected	DestDC.i, Success.i
			Protected	re.RECT
			
			CoCreateInstance_(?CLSID_DXTransformFactory, 0, #CLSCTX_INPROC_SERVER, ?IID_IDXTransformFactory, @dxtf)
			If dxtf
				dxtf\QueryService(?IID_IDXSurfaceFactory, ?IID_IDXSurfaceFactory, @dxsf)
				If dxsf
					iStream	=	_CreateStreamFromMem(*Memory, iSize)
					If iStream
						dxsf\LoadImageFromStream(iStream, 0, 0, 0, ?IID_IDXSurface, @surf)
						If surf
							surf\LockSurfaceDC(0, #INFINITE,#DXLOCKF_READ, @lock)
							If lock
								*hDC = lock\GetDC()
								If *hDC
									GetClipBox_(*hDC, re)
									RetVal = CreateImage(Image, re\right, re\bottom, 32)
									If Image = #PB_Any	:	Image = RetVal	:	EndIf
									If	IsImage(Image)
										DestDC = StartDrawing(ImageOutput(Image))
										BitBlt_(DestDC, 0, 0, re\right, re\bottom, *hDC, 0, 0, #SRCCOPY)
										StopDrawing()
										Success = #True
									EndIf
								EndIf
								Lock\Release()
							EndIf
							surf\Release()
						EndIf
						dxsf\Release()
						_CreateStreamFromMem(#NUL, #NUL)
					EndIf
					iStream\Release()
				EndIf
				dxtf\Release()
			EndIf
		EndIf
		
		CoUninitialize_()
		
		If Success : IMAGE_ENCODE	=	#IMAGE_ENCODE_IDX	:	ProcedureReturn Image : EndIf
		
	CompilerEndIf
	
	; GDI+ = BMP / GIF / PNG / EMF / WMF / JPG / TIF / ICO Encoder
	CompilerIf	#IsGDI
		
		If	GDIP_Init()
			
			Protected	*token, *img, *gfx
			Protected	input.GdiplusStartupInput, Stream.streamobject
			
			input.GdiplusStartupInput
			input\GdiPlusVersion	=	1
			
			GdiplusStartup(@*token, @input, #Null)
			
			If *token
				
				Stream\block	=	GlobalAlloc_(#GHND, iSize)
				Stream\bits		=	GlobalLock_(Stream\block)
				
				MemCopy(*Memory, Stream\bits, iSize)
				
				If CreateStreamOnHGlobal_(Stream\bits, 0, @Stream\stream)	=	#S_OK
					
					GdipCreateBitmapFromStream(Stream\stream , @*img)
					Stream\stream\Release()
					GlobalUnlock_(Stream\bits)
					GlobalFree_(Stream\block)
					
					If *img
						
						GdipGetImageWidth(*img, @Width)
						GdipGetImageHeight(*img, @Height)
						
						RetVal	=	CreateImage(Image, Width, Height, 32, #PB_Image_Transparent)
						If	RetVal
							If	Image	<>	#PB_Any	:	RetVal	=	Image	:	EndIf
							*hDC = StartDrawing(ImageOutput(RetVal))
							GdipCreateFromHDC(*hDC, @*gfx)
							GdipDrawImageRectI(*gfx, *img, 0, 0, OutputWidth(), OutputHeight())
							;GdipDrawImage(*gfx, *img, 0, 0)
							StopDrawing()
						EndIf
						
						GdipDeleteGraphics(*gfx)
						GdipDisposeImage(*img)
						
					EndIf
					
				EndIf
				
				GdiplusShutdown(*token)
				
				GDIP_Free()
				
				IMAGE_ENCODE	=	#IMAGE_ENCODE_GDI	:	ProcedureReturn	RetVal
				
			Else
				
				GDIP_Free()
				
			EndIf
			
		EndIf
		
	CompilerEndIf
	
	IMAGE_ENCODE	=	#IMAGE_ENCODE_ERR
	ProcedureReturn	#IMAGE_ENCODE_ERR

EndProcedure
ProcedureC	IMG_LoadImage(File$)
	
	; No #PB_Any support!!

	Protected	iSize, *Ptr, i, x, y
	
	If	LoadImage(#ID_PIC, File$)	=	0
		
		CompilerIf	#IsGDI
			GDIP_LoadImage(#ID_PIC, File$)
		CompilerEndIf
		
		If	IsImage(#ID_PIC)	=	0
			
			CompilerIf	#IsXUP
				
				Protected	XUP.RS_XUP
				
				With	XUP
					\IN_Ptr	=	@File$
					Select	XUP::Unpack(@XUP)
						Case	#XUPERR_OK			:	IMG_CatchImage(#ID_PIC, \OUT_Ptr,\OUT_Len)
						Case	#XUPERR_NOTPACKED	:	IMG_CatchImage(#ID_PIC, \IN_Ptr,	\IN_Len)
					EndSelect
					XUP::Free(@XUP)
				EndWith
				
			CompilerElse
				
				If	ReadFile(#ID_PIC, File$)
					
					iSize	=	Lof(#ID_PIC)
					*Ptr	=	MemAlloc(iSize)
					
					If	*Ptr	And	MemSize(*Ptr)	>	0
						ReadData(#ID_PIC, *Ptr, iSize)
						IMG_CatchImage(#ID_PIC, *Ptr, iSize)
						MemFree(*Ptr)
					EndIf
					
					CloseFile(#ID_PIC)
					
				EndIf
				
			CompilerEndIf
			
		EndIf
		
	Else
		
		IMAGE_ENCODE	=	#IMAGE_ENCODE_PBI
		
	EndIf
	
	; *** Image correct initialized?
	If	IsImage(#ID_PIC)
		
		Protected	hGL	=	UseGadgetList(WindowID(#W_Main))
		
		x	=	ImageWidth(#ID_PIC)
		y	=	ImageHeight(#ID_PIC)
		
		If	x	>=	GetSystemMetrics_(#SM_CXSCREEN)-32	Or	y	>=	GetSystemMetrics_(#SM_CYSCREEN)-32
			If	x	>	#PA_WinMaxW	:	x	=	#PA_WinMaxW	:	EndIf
			If	y	>	#PA_WinMaxH	:	y	=	#PA_WinMaxH	:	EndIf
			ScrollAreaGadget(#G_Area, 0, 0, x, y, ImageWidth(#ID_PIC), ImageHeight(#ID_PIC))
		EndIf
		
		ResizeWindow(#W_Main, #PB_Ignore, #PB_Ignore, x, y)
		
		x	=	ImageWidth(#ID_PIC)	:	If	WindowWidth(#W_Main)		>	x	:	x	=	WindowWidth(#W_Main)		:	EndIf
		y	=	ImageHeight(#ID_PIC)	:	If	WindowHeight(#W_Main)	>	y	:	y	=	WindowHeight(#W_Main)	:	EndIf
			
		CanvasGadget(#G_Canvas, 0, 0, x, y)	:	DisableGadget(#G_Canvas, 1)
		
		StartDrawing(CanvasOutput(#G_Canvas))
		If	ImageDepth(#ID_PIC, #PB_Image_OriginalDepth)>24	Or	OutputWidth()>ImageWidth(#ID_PIC)	Or	OutputHeight()>ImageHeight(#ID_PIC)	; 32Bit(AlphaChannel) -> Raster!
			Box(0, 0, OutputWidth(), OutputHeight(), #White)
			For	y	=	0	To	OutputHeight()	/	#PA_RASTER
				For	x	=	0	To	OutputWidth()	/	(#PA_RASTER<<1)
					Box((x * #PA_RASTER << 1) + i * #PA_RASTER, y * #PA_RASTER, #PA_RASTER, #PA_RASTER, $D2D2D2)
				Next
				i!1
			Next
		EndIf
		DrawingMode(#PB_2DDrawing_AlphaBlend)
		DrawImage(ImageID(#ID_PIC), 0, 0)
		StopDrawing()
		
		ShowWindow_(WindowID(#W_Main), #SW_SHOWNORMAL)
		UpdateWindow_(WindowID(#W_Main))
		Sleep_(300)
		
		UseGadgetList(hGL)
		
	EndIf
	
	ProcedureReturn	IsImage(#ID_PIC)

EndProcedure