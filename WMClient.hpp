// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMClient.pas' rev: 24.00 (Windows)

#ifndef WmclientHPP
#define WmclientHPP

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

namespace Wmclient
{
//-- type declarations -------------------------------------------------------
class DELPHICLASS TWMClient;
class PASCALIMPLEMENTATION TWMClient : public Wmserial::TWMSerial
{
	typedef Wmserial::TWMSerial inherited;
	
private:
	System::Syncobjs::TCriticalSection* FCriticalSection;
	System::Classes::TList* FClients;
	System::UnicodeString FCaption;
	int FDeviceID;
	void __fastcall SetCaption(System::UnicodeString AValue);
	void __fastcall SetDeviceID(int AValue);
	int __fastcall SendCommand(System::Byte Cmd1, System::Byte Cmd2, System::Byte Cmd3, System::UnicodeString DataBuf, int DataSize);
	
protected:
	virtual void __fastcall DataEvent(void);
	
public:
	__fastcall virtual TWMClient(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMClient(void);
	bool __fastcall CheckSum(System::UnicodeString AValue);
	int __fastcall TransmitCommand(System::Byte Cmd1, System::Byte Cmd2, System::Byte Cmd3, System::UnicodeString DataBuf, int DataSize);
	int __fastcall TransmitResponse(System::Byte Cmd1, System::Byte Cmd2, System::Byte Cmd3, System::UnicodeString DataBuf, int DataSize);
	int __fastcall TransmitAck(System::UnicodeString DataBuf);
	
__published:
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property int DeviceID = {read=FDeviceID, write=SetDeviceID, nodefault};
};


//-- var, const, procedure ---------------------------------------------------
static const System::Int8 CLIENT_NAK_UNDEFINED = System::Int8(0x1);
static const System::Int8 CLIENT_NAK_SYNTAX = System::Int8(0x2);
static const System::Int8 CLIENT_NAK_CHECKSUM = System::Int8(0x4);
static const System::Int8 CLIENT_NAK_PARITY = System::Int8(0x10);
static const System::Int8 CLIENT_NAK_OVERRUN = System::Int8(0x20);
static const System::Int8 CLIENT_NAK_FRAMING = System::Int8(0x40);
static const System::Byte CLIENT_NAK_TIMEOUT = System::Byte(0x80);
}	/* namespace Wmclient */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMCLIENT)
using namespace Wmclient;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmclientHPP
