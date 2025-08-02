// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMDCCOtariReel.pas' rev: 24.00 (Windows)

#ifndef WmdccotarireelHPP
#define WmdccotarireelHPP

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
#include <WMSonyVCR.hpp>	// Pascal unit

//-- user supplied -----------------------------------------------------------

namespace Wmdccotarireel
{
//-- type declarations -------------------------------------------------------
class DELPHICLASS TWMDCCOtariReel;
class PASCALIMPLEMENTATION TWMDCCOtariReel : public Wmdcctools::TWMDCCClient
{
	typedef Wmdcctools::TWMDCCClient inherited;
	
private:
	int __fastcall TransmitCommand(System::Byte Cmd1, System::Byte Cmd2, System::UnicodeString DataBuf, int DataSize);
	
protected:
	virtual void __fastcall GenerateEvent(System::Byte ACmd1, System::Byte ACmd2, System::Byte ACmd3, System::UnicodeString ABuffer);
	
public:
	__fastcall virtual TWMDCCOtariReel(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMDCCOtariReel(void);
	int __fastcall StandByOn1(void);
	int __fastcall StandByOn2(void);
	int __fastcall StandByOn3(void);
	int __fastcall Stop(void);
	int __fastcall Play(void);
	int __fastcall Rec(void);
	int __fastcall FastFWD(void);
	int __fastcall Rewind(void);
	__property LastResult;
	__property LastErrorCode;
	
__published:
	__property DCCSerial;
	__property DeviceID;
};


//-- var, const, procedure ---------------------------------------------------
}	/* namespace Wmdccotarireel */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMDCCOTARIREEL)
using namespace Wmdccotarireel;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmdccotarireelHPP
