// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMLyric.pas' rev: 24.00 (Windows)

#ifndef WmlyricHPP
#define WmlyricHPP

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

//-- user supplied -----------------------------------------------------------

namespace Wmlyric
{
//-- type declarations -------------------------------------------------------
class DELPHICLASS TWMLyric;
class PASCALIMPLEMENTATION TWMLyric : public Wmserial::TWMSerial
{
	typedef Wmserial::TWMSerial inherited;
	
private:
	System::UnicodeString FCaption;
	System::Word FDeviceID;
	System::Syncobjs::TCriticalSection* FCriticalSection;
	void __fastcall SetCaption(System::UnicodeString AValue);
	void __fastcall SetDeviceID(System::Word AValue);
	int __fastcall SendCommand(System::Byte ACMD, System::UnicodeString ADataBuf, int ADataSize);
	
protected:
	virtual void __fastcall DataEvent(void);
	
public:
	__fastcall virtual TWMLyric(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMLyric(void);
	bool __fastcall CheckSum(System::AnsiString AValue);
	int __fastcall TransmitCommand(System::Byte ACMD, System::UnicodeString ADataBuf, int ADataSize);
	int __fastcall Read(System::Byte AFrameBuffer, int AMsgNo, System::Byte ADisplayMode, System::UnicodeString *ADataBuf, const int ADataBuf_Size);
	
__published:
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property System::Word DeviceID = {read=FDeviceID, write=SetDeviceID, nodefault};
};


//-- var, const, procedure ---------------------------------------------------
static const int LYRIC_NAK_SYNTAX = int(0x805001);
static const int LYRIC_NAK_SCRIPT = int(0x805002);
static const int LYRIC_NAK_DIRECTORY = int(0x805003);
static const int LYRIC_NAK_MESSAGE = int(0x805004);
static const int LYRIC_NAK_VALUE = int(0x805005);
static const int LYRIC_NAK_IGNORED = int(0x805006);
static const int LYRIC_NAK_COMMAND = int(0x805007);
static const int LYRIC_NAK_NOTAVAILABLE = int(0x805008);
}	/* namespace Wmlyric */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMLYRIC)
using namespace Wmlyric;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmlyricHPP
