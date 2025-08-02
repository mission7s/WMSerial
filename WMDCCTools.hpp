// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMDCCTools.pas' rev: 24.00 (Windows)

#ifndef WmdcctoolsHPP
#define WmdcctoolsHPP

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
#include <WMClient.hpp>	// Pascal unit

//-- user supplied -----------------------------------------------------------

namespace Wmdcctools
{
//-- type declarations -------------------------------------------------------
typedef void __fastcall (__closure *TOnConnectChanged)(System::Classes::TComponent* Sender, bool AConnected);

class DELPHICLASS TWMDCCSerial;
class DELPHICLASS TStatusThread;
class DELPHICLASS TWMDCCClient;
class PASCALIMPLEMENTATION TWMDCCSerial : public Wmserial::TWMSerial
{
	typedef Wmserial::TWMSerial inherited;
	
private:
	TStatusThread* FStatusThread;
	System::Syncobjs::TCriticalSection* FCriticalSection;
	System::Classes::TList* FClients;
	System::UnicodeString FCaption;
	int FClientID;
	NativeUInt FSyncCommandEvent;
	bool FConnected;
	bool FAutoStatus;
	TOnConnectChanged FOnConnectChanged;
	void __fastcall SetCaption(System::UnicodeString AValue);
	void __fastcall SetClientID(int AValue);
	void __fastcall SetAutoStatus(bool AValue);
	TWMDCCClient* __fastcall GetClient(int AIndex);
	TWMDCCClient* __fastcall FindClient(const System::Word ADeviceID);
	int __fastcall SendCommand(System::Byte CMD1, System::Byte CMD2, System::Byte CMD3, System::UnicodeString DataBuf, int DataSize);
	void __fastcall ConstructClient(TWMDCCClient* AClient);
	
protected:
	virtual void __fastcall DataEvent(void);
	
public:
	__fastcall virtual TWMDCCSerial(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMDCCSerial(void);
	bool __fastcall CheckSum(System::AnsiString AValue);
	int __fastcall TransmitStatus(System::Byte CMD1, System::Byte CMD2, System::Byte CMD3, System::UnicodeString DataBuf, int DataSize);
	int __fastcall TransmitCommand(System::Byte CMD1, System::Byte CMD2, System::Byte CMD3, System::UnicodeString DataBuf, int DataSize);
	int __fastcall SyncCommand(void);
	int __fastcall SyncSleep(int DeviceID, unsigned SleepTime);
	int __fastcall ChannelQuery(int *DeviceIDs, const int DeviceIDs_Size);
	int __fastcall ChannelAllocate(int DeviceID);
	int __fastcall ChannelFree(int DeviceID);
	int __fastcall GetTimeCodeChanged(int DeviceID);
	int __fastcall GetStatusChanged(int DeviceID);
	__property TWMDCCClient* Clients[int Index] = {read=GetClient};
	
__published:
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property int ClientID = {read=FClientID, write=SetClientID, nodefault};
	__property bool AutoStatus = {read=FAutoStatus, write=SetAutoStatus, nodefault};
	__property TOnConnectChanged OnConnectChanged = {read=FOnConnectChanged, write=FOnConnectChanged};
};


class PASCALIMPLEMENTATION TStatusThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TWMDCCSerial* FDCCSerial;
	NativeUInt FExecuteEvent;
	NativeUInt FCompleteEvent;
	bool FSaveConnected;
	void __fastcall DoControl(void);
	
protected:
	virtual void __fastcall Execute(void);
	
public:
	__fastcall TStatusThread(TWMDCCSerial* ADCCSerial);
	__fastcall virtual ~TStatusThread(void);
};


typedef void __fastcall (__closure *TOnAllocateChanged)(System::Classes::TComponent* Sender, bool Allocated);

typedef void __fastcall (__closure *TOnDCCEvent)(System::Classes::TComponent* Sender, System::Byte ACmd1, System::Byte ACmd2, System::Byte ACmd3, System::UnicodeString ABuffer);

class PASCALIMPLEMENTATION TWMDCCClient : public System::Classes::TComponent
{
	typedef System::Classes::TComponent inherited;
	
private:
	TWMDCCSerial* FDCCSerial;
	System::UnicodeString FCaption;
	TOnAllocateChanged FOnAllocateChanged;
	TOnDCCEvent FOnDCCEvent;
	void __fastcall SetDCCSerial(TWMDCCSerial* AValue);
	void __fastcall SetCaption(System::UnicodeString AValue);
	void __fastcall SetDeviceID(System::Word AValue);
	
protected:
	System::Word FDeviceID;
	bool FAllocated;
	int FLastResult;
	int FLastErrorCode;
	virtual void __fastcall GenerateEvent(System::Byte ACmd1, System::Byte ACmd2, System::Byte ACmd3, System::UnicodeString ABuffer);
	__property TWMDCCSerial* DCCSerial = {read=FDCCSerial, write=SetDCCSerial};
	__property System::Word DeviceID = {read=FDeviceID, write=SetDeviceID, nodefault};
	__property int LastResult = {read=FLastResult, nodefault};
	__property int LastErrorCode = {read=FLastErrorCode, nodefault};
	__property TOnDCCEvent OnDCCEvent = {read=FOnDCCEvent, write=FOnDCCEvent};
	
public:
	__fastcall virtual TWMDCCClient(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMDCCClient(void);
	
__published:
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property bool Allocated = {read=FAllocated, nodefault};
	__property TOnAllocateChanged OnAllocateChanged = {read=FOnAllocateChanged, write=FOnAllocateChanged};
};


//-- var, const, procedure ---------------------------------------------------
static const int E_DEVICE_NOT_ALLOCATED = int(-2147479551);
static const int E_DEVICE_ALLREADY_ALLOCATED = int(-2147479550);
static const int E_DEVICE_ANOTHER_ALLOCATED = int(-2147479549);
static const int E_DEVICE_UNDEFINED = int(-2147475457);
static const int E_SYNC_TIMEOUT = int(-2147475455);
static const int E_SYNC_NO_DEVICE = int(-2147475454);
static const int E_IGNORED = int(-2147418113);
}	/* namespace Wmdcctools */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMDCCTOOLS)
using namespace Wmdcctools;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmdcctoolsHPP
