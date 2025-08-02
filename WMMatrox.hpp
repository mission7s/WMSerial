// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMMatrox.pas' rev: 24.00 (Windows)

#ifndef WmmatroxHPP
#define WmmatroxHPP

#pragma delphiheader begin
#pragma option push
#pragma option -w-      // All warnings off
#pragma option -Vx      // Zero-length empty class member 
#pragma pack(push,8)
#include <System.hpp>	// Pascal unit
#include <SysInit.hpp>	// Pascal unit
#include <Vcl.Forms.hpp>	// Pascal unit
#include <Winapi.Windows.hpp>	// Pascal unit
#include <Winapi.Messages.hpp>	// Pascal unit
#include <System.SysUtils.hpp>	// Pascal unit
#include <System.Classes.hpp>	// Pascal unit
#include <WMSerial.hpp>	// Pascal unit
#include <System.SyncObjs.hpp>	// Pascal unit
#include <Vcl.Dialogs.hpp>	// Pascal unit

//-- user supplied -----------------------------------------------------------

namespace Wmmatrox
{
//-- type declarations -------------------------------------------------------
enum DECLSPEC_DENUM TMtxPortStatus : unsigned char { psUninitialized, psStopped, psPaused, psPlaying, psStatusError };

class DELPHICLASS TWMMatrox;
class PASCALIMPLEMENTATION TWMMatrox : public Wmserial::TWMSerial
{
	typedef Wmserial::TWMSerial inherited;
	
private:
	System::UnicodeString FCaption;
	System::Word FDeviceID;
	System::Syncobjs::TCriticalSection* FCriticalSection;
	void __fastcall SetCaption(System::UnicodeString AValue);
	void __fastcall SetDeviceID(System::Word AValue);
	int __fastcall SendCommand(System::Byte Cmd1, System::Byte Cmd2, System::UnicodeString DataBuf, int DataSize);
	
protected:
	virtual void __fastcall DataEvent(void);
	
public:
	__fastcall virtual TWMMatrox(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMMatrox(void);
	bool __fastcall CheckSum(System::AnsiString AValue);
	int __fastcall TransmitCommand(System::Byte Cmd1, System::Byte Cmd2, System::UnicodeString DataBuf, int DataSize);
	int __fastcall TransmitResponse(System::Byte Cmd1, System::Byte Cmd2, System::UnicodeString DataBuf, int DataSize);
	int __fastcall Stop(void);
	int __fastcall Play(void);
	int __fastcall Rec(void);
	int __fastcall Pause(void);
	int __fastcall RecordCue(System::UnicodeString FileName, System::UnicodeString DurationTC);
	int __fastcall PlayCue(System::UnicodeString FileName);
	int __fastcall RecordCueWithData(System::UnicodeString FileName, System::UnicodeString StartTC, System::UnicodeString DurationTC);
	int __fastcall PlayCueWithData(System::UnicodeString FileName, System::UnicodeString StartTC, System::UnicodeString DurationTC);
	int __fastcall GetPortStatus(TMtxPortStatus &PortStatus);
	int __fastcall GetPositionFrame(int &CurrentFrame);
	int __fastcall GetFrameCount(int &FrameCount);
	
__published:
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property System::Word DeviceID = {read=FDeviceID, write=SetDeviceID, nodefault};
};


//-- var, const, procedure ---------------------------------------------------
static const System::Int8 MATROX_NAK_UNDEFINED = System::Int8(0x1);
static const System::Int8 MATROX_NAK_SYNTAX = System::Int8(0x2);
static const System::Int8 MATROX_NAK_CHECKSUM = System::Int8(0x4);
static const System::Int8 MATROX_NAK_PARITY = System::Int8(0x10);
static const System::Int8 MATROX_NAK_OVERRUN = System::Int8(0x20);
static const System::Int8 MATROX_NAK_FRAMING = System::Int8(0x40);
static const System::Byte MATROX_NAK_TIMEOUT = System::Byte(0x80);
}	/* namespace Wmmatrox */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMMATROX)
using namespace Wmmatrox;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmmatroxHPP
