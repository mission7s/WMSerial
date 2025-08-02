// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMDCCNewsScroll.pas' rev: 24.00 (Windows)

#ifndef WmdccnewsscrollHPP
#define WmdccnewsscrollHPP

#pragma delphiheader begin
#pragma option push
#pragma option -w-      // All warnings off
#pragma option -Vx      // Zero-length empty class member 
#pragma pack(push,8)
#include <System.hpp>	// Pascal unit
#include <SysInit.hpp>	// Pascal unit
#include <Winapi.Windows.hpp>	// Pascal unit
#include <Winapi.Messages.hpp>	// Pascal unit
#include <System.SysUtils.hpp>	// Pascal unit
#include <System.Classes.hpp>	// Pascal unit
#include <Vcl.Graphics.hpp>	// Pascal unit
#include <Vcl.Controls.hpp>	// Pascal unit
#include <Vcl.Forms.hpp>	// Pascal unit
#include <Vcl.Dialogs.hpp>	// Pascal unit
#include <System.SyncObjs.hpp>	// Pascal unit
#include <WMSerial.hpp>	// Pascal unit
#include <WMDCCTools.hpp>	// Pascal unit
#include <WMNewsScroll.hpp>	// Pascal unit

//-- user supplied -----------------------------------------------------------

namespace Wmdccnewsscroll
{
//-- type declarations -------------------------------------------------------
class DELPHICLASS TWMDCCNewsScroll;
class PASCALIMPLEMENTATION TWMDCCNewsScroll : public Wmdcctools::TWMDCCClient
{
	typedef Wmdcctools::TWMDCCClient inherited;
	
private:
	Wmnewsscroll::TPortStatus FPortStatus;
	bool FScrollMoveEnabled;
	int __fastcall TransmitCommand(System::Byte CMD, System::UnicodeString DataBuf, int DataSize);
	void __fastcall PortStatusEvent(System::UnicodeString ABuffer);
	void __fastcall ScrollMoveEnabledEvent(System::UnicodeString ABuffer);
	
protected:
	virtual void __fastcall GenerateEvent(System::Byte ACmd1, System::Byte ACmd2, System::Byte ACmd3, System::UnicodeString ABuffer);
	
public:
	__fastcall virtual TWMDCCNewsScroll(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMDCCNewsScroll(void);
	int __fastcall ConnectNewsScroll(void);
	int __fastcall DisconnectNewsScroll(void);
	int __fastcall GetPortStatus(void);
	int __fastcall SetTempleteName(System::UnicodeString TempleteName);
	int __fastcall SetTempleteData(System::UnicodeString TempleteData);
	int __fastcall SetPage(int PageNumber);
	int __fastcall OpenTemplete(void);
	int __fastcall CloseTemplete(void);
	int __fastcall ContinueTempleteData(System::UnicodeString TempleteData);
	int __fastcall FinishTempleteData(System::UnicodeString TempleteData);
	int __fastcall PlayScroll(bool Scroll, bool Logo, bool Clock);
	int __fastcall StopScroll(bool Scroll, bool Logo, bool Clock);
	int __fastcall PlayCut(void);
	int __fastcall StopCut(void);
	int __fastcall PlayCutAll(void);
	int __fastcall SetScroll(bool Value);
	int __fastcall SetLogo(bool Value);
	int __fastcall SetColck(bool Value);
	int __fastcall SetScrollLocType(Wmnewsscroll::TLocType LocType);
	int __fastcall SetAutoScroll(bool Value);
	int __fastcall SetAutoScrollMode(Wmnewsscroll::TScrollMode ScrollMode, System::Word Minute, System::Word Count, System::Word Term);
	int __fastcall SetBox(bool Value);
	int __fastcall SetBoxLocType(Wmnewsscroll::TLocType LocType);
	int __fastcall SetScrollSpeed(System::Byte Speed);
	__property Wmnewsscroll::TPortStatus PortStatus = {read=FPortStatus};
	__property bool ScrollMoveEnabled = {read=FScrollMoveEnabled, nodefault};
	__property LastResult;
	__property LastErrorCode;
	
__published:
	__property DCCSerial;
	__property DeviceID;
};


//-- var, const, procedure ---------------------------------------------------
}	/* namespace Wmdccnewsscroll */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMDCCNEWSSCROLL)
using namespace Wmdccnewsscroll;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmdccnewsscrollHPP
