// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMDCCMatrox.pas' rev: 24.00 (Windows)

#ifndef WmdccmatroxHPP
#define WmdccmatroxHPP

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
#include <WMMatrox.hpp>	// Pascal unit

//-- user supplied -----------------------------------------------------------

namespace Wmdccmatrox
{
//-- type declarations -------------------------------------------------------
class DELPHICLASS TWMDCCMatrox;
class PASCALIMPLEMENTATION TWMDCCMatrox : public Wmdcctools::TWMDCCClient
{
	typedef Wmdcctools::TWMDCCClient inherited;
	
private:
	Wmmatrox::TMtxPortStatus FPortStatus;
	int FCurrentFrame;
	int FFrameCount;
	int __fastcall TransmitCommand(System::Byte CMD1, System::Byte CMD2, System::UnicodeString DataBuf, int DataSize);
	void __fastcall PortStatusEvent(System::UnicodeString ABuffer);
	void __fastcall PositionRequestEvent(System::UnicodeString ABuffer);
	
protected:
	virtual void __fastcall GenerateEvent(System::Byte ACmd1, System::Byte ACmd2, System::Byte ACmd3, System::UnicodeString ABuffer);
	
public:
	__fastcall virtual TWMDCCMatrox(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMDCCMatrox(void);
	int __fastcall Stop(void);
	int __fastcall Play(void);
	int __fastcall Rec(void);
	int __fastcall Pause(void);
	int __fastcall RecordCue(System::UnicodeString FileName, System::UnicodeString DurationTC);
	int __fastcall PlayCue(System::UnicodeString FileName);
	int __fastcall RecordCueWithData(System::UnicodeString FileName, System::UnicodeString StartTC, System::UnicodeString DurationTC);
	int __fastcall PlayCueWithData(System::UnicodeString FileName, System::UnicodeString StartTC, System::UnicodeString DurationTC);
	int __fastcall GetPortStatus(void);
	int __fastcall GetPositionFrame(void);
	int __fastcall GetFrameCount(void);
	__property Wmmatrox::TMtxPortStatus PortStatus = {read=FPortStatus, nodefault};
	__property int CurrentFrame = {read=FCurrentFrame, nodefault};
	__property int FrameCount = {read=FFrameCount, nodefault};
	__property LastResult;
	__property LastErrorCode;
	
__published:
	__property DCCSerial;
	__property DeviceID;
};


//-- var, const, procedure ---------------------------------------------------
}	/* namespace Wmdccmatrox */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMDCCMATROX)
using namespace Wmdccmatrox;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmdccmatroxHPP
