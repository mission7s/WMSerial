// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMLocal.pas' rev: 24.00 (Windows)

#ifndef WmlocalHPP
#define WmlocalHPP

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

namespace Wmlocal
{
//-- type declarations -------------------------------------------------------
struct DECLSPEC_DRECORD TPortStatus
{
public:
	bool Idle;
	bool Cue;
	bool PlayRecord;
	bool Still;
	bool Jog;
	bool Shuttle;
	bool PortBusy;
	bool CueDone;
};


struct DECLSPEC_DRECORD TPortSystemStatus
{
public:
	bool RecordFailed;
	bool RecordCompleted;
	bool CopyFailed;
	bool CopyCompleted;
	bool MoveFailed;
	bool MoveCompleted;
	bool DeleteFailed;
	bool DeleteCompleted;
};


typedef void __fastcall (__closure *TOnConnectChanged)(System::Classes::TComponent* Sender, bool AConnected);

typedef void __fastcall (__closure *TOnTimeCodeChanged)(System::Classes::TComponent* Sender, System::UnicodeString ATC);

typedef void __fastcall (__closure *TOnStatusChanged)(System::Classes::TComponent* Sender, TPortStatus &APortStatus);

typedef void __fastcall (__closure *TOnSystemStatusChanged)(System::Classes::TComponent* Sender, TPortSystemStatus &APortSystemStatus);

class DELPHICLASS TWMLocal;
class DELPHICLASS TStatusThread;
class PASCALIMPLEMENTATION TWMLocal : public Wmserial::TWMSerial
{
	typedef Wmserial::TWMSerial inherited;
	
private:
	TStatusThread* FStatusThread;
	System::Syncobjs::TCriticalSection* FCriticalSection;
	System::UnicodeString FCaption;
	int FDeviceID;
	TPortStatus FPortStatus;
	TPortSystemStatus FPortSystemStatus;
	System::UnicodeString FCurrentTC;
	bool FConnected;
	bool FAutoStatus;
	TOnConnectChanged FOnConnectChanged;
	TOnTimeCodeChanged FOnTimeCodeChanged;
	TOnStatusChanged FOnStatusChanged;
	TOnSystemStatusChanged FOnSystemStatusChanged;
	void __fastcall SetCaption(System::UnicodeString AValue);
	void __fastcall SetDeviceID(int AValue);
	void __fastcall SetAutoStatus(bool AValue);
	int __fastcall SendCommand(System::Byte Cmd1, System::Byte Cmd2, System::UnicodeString DataBuf, int DataSize);
	int __fastcall SendResponse(System::Byte Cmd1, System::Byte Cmd2, System::Byte Cmd3, System::UnicodeString DataBuf, int DataSize);
	
protected:
	virtual void __fastcall DataEvent(void);
	
public:
	__fastcall virtual TWMLocal(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMLocal(void);
	bool __fastcall CheckSum(System::AnsiString AValue, int AByteCount);
	int __fastcall TransmitStatus(System::Byte Cmd1, System::Byte Cmd2, System::UnicodeString DataBuf, int DataSize);
	int __fastcall TransmitCommand(System::Byte Cmd1, System::Byte Cmd2, System::UnicodeString DataBuf, int DataSize);
	int __fastcall Stop(void);
	int __fastcall Play(void);
	int __fastcall Rec(void);
	int __fastcall Pause(void);
	int __fastcall PlayCue(System::UnicodeString ID);
	int __fastcall RecordCue(System::UnicodeString ID, System::UnicodeString DurationTC);
	int __fastcall IDCopy(System::UnicodeString SourceID, System::UnicodeString TargetPath, System::UnicodeString TargetID);
	int __fastcall IDMove(System::UnicodeString SourceID, System::UnicodeString TargetPath, System::UnicodeString TargetID);
	int __fastcall IDRemove(System::UnicodeString ID);
	int __fastcall GetPortStatus(TPortStatus &PortStatus, TPortSystemStatus &PortSystemStatus);
	int __fastcall GetPosition(System::UnicodeString &TC);
	int __fastcall GetDropFrame(bool &DropFrame);
	int __fastcall GetFrameRate(double &FrameRate);
	int __fastcall GetSize(System::UnicodeString ID, __int64 &Size);
	int __fastcall GetDuration(System::UnicodeString ID, System::UnicodeString &TC);
	__property TPortStatus PortStatus = {read=FPortStatus};
	__property TPortSystemStatus PortSystemStatus = {read=FPortSystemStatus};
	__property System::UnicodeString CurrentTC = {read=FCurrentTC};
	
__published:
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property int DeviceID = {read=FDeviceID, write=SetDeviceID, nodefault};
	__property bool AutoStatus = {read=FAutoStatus, write=SetAutoStatus, nodefault};
	__property TOnConnectChanged OnConnectChanged = {read=FOnConnectChanged, write=FOnConnectChanged};
	__property TOnTimeCodeChanged OnTimeCodeChanged = {read=FOnTimeCodeChanged, write=FOnTimeCodeChanged};
	__property TOnStatusChanged OnStatusChanged = {read=FOnStatusChanged, write=FOnStatusChanged};
	__property TOnSystemStatusChanged OnSystemStatusChanged = {read=FOnSystemStatusChanged, write=FOnSystemStatusChanged};
};


class PASCALIMPLEMENTATION TStatusThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TWMLocal* FLocal;
	NativeUInt FExecuteEvent;
	NativeUInt FCompleteEvent;
	bool FSaveConnected;
	TPortStatus FSaveStatus;
	TPortSystemStatus FSaveSystemStatus;
	System::UnicodeString FSaveTC;
	void __fastcall DoStatus(void);
	void __fastcall DoControl(void);
	
protected:
	virtual void __fastcall Execute(void);
	
public:
	__fastcall TStatusThread(TWMLocal* ALocal);
	__fastcall virtual ~TStatusThread(void);
};


//-- var, const, procedure ---------------------------------------------------
static const System::Int8 LOCAL_NAK_UNDEFINED = System::Int8(0x1);
static const System::Int8 LOCAL_NAK_SYNTAX = System::Int8(0x2);
static const System::Int8 LOCAL_NAK_CHECKSUM = System::Int8(0x4);
static const System::Int8 LOCAL_NAK_PARITY = System::Int8(0x10);
static const System::Int8 LOCAL_NAK_OVERRUN = System::Int8(0x20);
static const System::Int8 LOCAL_NAK_FRAMING = System::Int8(0x40);
static const System::Byte LOCAL_NAK_TIMEOUT = System::Byte(0x80);
}	/* namespace Wmlocal */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMLOCAL)
using namespace Wmlocal;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmlocalHPP
