// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMSerial.pas' rev: 24.00 (Windows)

#ifndef WmserialHPP
#define WmserialHPP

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
#include <System.Win.Registry.hpp>	// Pascal unit
#include <Vcl.Dialogs.hpp>	// Pascal unit
#include <System.SyncObjs.hpp>	// Pascal unit
#include <Winapi.MMSystem.hpp>	// Pascal unit
#include <Winapi.Winsock2.hpp>	// Pascal unit

//-- user supplied -----------------------------------------------------------

namespace Wmserial
{
//-- type declarations -------------------------------------------------------
enum DECLSPEC_DENUM TControlType : unsigned int { ctSerial, ctSocket };

enum DECLSPEC_DENUM TComPortType : unsigned int { ptRS232, ptRS422, ptRS485 };

enum DECLSPEC_DENUM TComPortBaudRate : unsigned int { br2400, br4800, br9600, br14400, br19200, br38400, br56000, br57600, br115200 };

enum DECLSPEC_DENUM TComPortDataBits : unsigned int { db5Bits, db6Bits, db7BITS, db8BITS };

enum DECLSPEC_DENUM TComPortStopBits : unsigned int { sb1Bits, sb1HalfBits, sb2Bits };

enum DECLSPEC_DENUM TComPortParity : unsigned int { ptNone, ptOdd, ptEven, ptMark, ptSpace };

enum DECLSPEC_DENUM TComPortHwHandshaking : unsigned int { hhNone, hhNoneRtsOn, hhRtsCts };

enum DECLSPEC_DENUM TComPortSwHandshaking : unsigned int { shNone, shXOnXOff };

#pragma pack(push,1)
struct DECLSPEC_DRECORD TTypeConvWord
{
	
public:
	System::Word vType;
	union
	{
		struct 
		{
			char c2;
			char c1;
		};
		struct 
		{
			System::Word vtWord;
		};
		
	};
};
#pragma pack(pop)


struct DECLSPEC_DRECORD TTypeConvInt64
{
	#pragma pack(push,1)
	
public:
	__int64 vType;
	union
	{
		struct 
		{
			__int64 vtInt64;
		};
		struct 
		{
			char c8;
			char c7;
			char c6;
			char c5;
			char c4;
			char c3;
			char c2;
			char c1;
		};
		
	};
	#pragma pack(pop)
};


struct DECLSPEC_DRECORD TTypeConvDouble
{
	#pragma pack(push,1)
	
public:
	__int64 vType;
	union
	{
		struct 
		{
			double vtDouble;
		};
		struct 
		{
			char c8;
			char c7;
			char c6;
			char c5;
			char c4;
			char c3;
			char c2;
			char c1;
		};
		
	};
	#pragma pack(pop)
};


struct DECLSPEC_DRECORD TTypeConvInt
{
	#pragma pack(push,1)
	
public:
	int vType;
	union
	{
		struct 
		{
			unsigned vtDWord;
		};
		struct 
		{
			int vtInteger;
		};
		struct 
		{
			char c4;
			char c3;
			char c2;
			char c1;
		};
		struct 
		{
			float vtSingle;
		};
		
	};
	#pragma pack(pop)
};


struct DECLSPEC_DRECORD TTypeConvSmallInt
{
	#pragma pack(push,1)
	
public:
	short vType;
	union
	{
		struct 
		{
			System::Word vtWord;
		};
		struct 
		{
			char c2;
			char c1;
		};
		struct 
		{
			short vtSmallInt;
		};
		
	};
	#pragma pack(pop)
};


struct DECLSPEC_DRECORD TTypeConvSingle
{
	#pragma pack(push,1)
	
public:
	int vType;
	union
	{
		struct 
		{
			float vtSingle;
		};
		struct 
		{
			char c4;
			char c3;
			char c2;
			char c1;
		};
		
	};
	#pragma pack(pop)
};


class DELPHICLASS TAsyncThread;
class DELPHICLASS TWMSerial;
class PASCALIMPLEMENTATION TAsyncThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TWMSerial* FWMSerial;
	unsigned FEventMask;
	unsigned FRxCount;
	bool FTxEmpty;
	void __fastcall PortEvent(void);
	
public:
	NativeUInt ASyncComHandle;
	NativeUInt CloseEvent;
	NativeUInt SockReadEvent;
	virtual void __fastcall Execute(void);
public:
	/* TThread.Create */ inline __fastcall TAsyncThread(void)/* overload */ : System::Classes::TThread() { }
	/* TThread.Create */ inline __fastcall TAsyncThread(bool CreateSuspended)/* overload */ : System::Classes::TThread(CreateSuspended) { }
	/* TThread.Destroy */ inline __fastcall virtual ~TAsyncThread(void) { }
	
};


enum DECLSPEC_DENUM TLogKind : unsigned int { lkSend, lkReceive, lkTest };

typedef void __fastcall (__closure *TOnDataEvent)(System::TObject* Sender, System::UnicodeString Buffer);

class PASCALIMPLEMENTATION TWMSerial : public System::Classes::TComponent
{
	typedef System::Classes::TComponent inherited;
	
private:
	System::Syncobjs::TCriticalSection* FCriticalSection;
	
protected:
	TControlType FControlType;
	System::UnicodeString FControlIP;
	System::Word FControlPort;
	NativeUInt FSocketHandle;
	NativeUInt FSocketEvent;
	bool FSocketConnected;
	NativeUInt FComPortHandle;
	int FComPort;
	TComPortBaudRate FComPortBaudRate;
	TComPortDataBits FComPortDataBits;
	TComPortStopBits FComPortStopBits;
	TComPortParity FComPortParity;
	TComPortHwHandshaking FComPortHwHandshaking;
	TComPortSwHandshaking FComPortSwHandshaking;
	System::Word FComPortInBufSize;
	System::Word FComPortOutBufSize;
	bool FEnableDTROnOpen;
	System::Word FOutputTimeout;
	HWND FNotifyWnd;
	System::Classes::TStringList* FComPortNames;
	TAsyncThread* FAsyncThread;
	System::Classes::TNotifyEvent FOnDataEvent;
	int FTimeOut;
	NativeUInt FSyncMsgEvent;
	System::UnicodeString FErrorString;
	int FLastResult;
	System::AnsiString FReceivedData;
	System::AnsiString FReceivedBuffer;
	System::UnicodeString FLogPath;
	bool FLogEnabled;
	System::UnicodeString FLogExt;
	bool FOverlapMode;
	System::UnicodeString LastErrMsg;
	unsigned __fastcall GetRxCount(void);
	bool __fastcall GetTxEmpty(void);
	int __fastcall WriteLog(TLogKind ALogKind, void * ABuffer, int ADataSize);
	unsigned __fastcall WaitForResult(int ACount, NativeUInt *AHandles, const int AHandles_Size, bool AWaitAll, unsigned AMillSecond, unsigned AWakeMask);
	unsigned __fastcall MsgWaitForHandles(unsigned ACount, NativeUInt *AHandles, const int AHandles_Size, unsigned ATimeOut, unsigned AWakeMask);
	void __fastcall SetControlType(TControlType AValue);
	void __fastcall SetComPort(int AValue);
	void __fastcall SetComPortBaudRate(TComPortBaudRate AValue);
	void __fastcall SetComPortDataBits(TComPortDataBits AValue);
	void __fastcall SetComPortStopBits(TComPortStopBits AValue);
	void __fastcall SetComPortParity(TComPortParity AValue);
	void __fastcall SetComPortHwHandshaking(TComPortHwHandshaking AValue);
	void __fastcall SetComPortSwHandshaking(TComPortSwHandshaking AValue);
	void __fastcall SetComPortInBufSize(System::Word AValue);
	void __fastcall SetComPortOutBufSize(System::Word AValue);
	void __fastcall SetTimeOut(const int AValue);
	void __fastcall SetOverlapMode(const bool AValue);
	void __fastcall ApplyComPortSettings(void);
	virtual void __fastcall DataEvent(void);
	
public:
	__fastcall virtual TWMSerial(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMSerial(void);
	bool __fastcall Connect(void);
	bool __fastcall Connected(void);
	bool __fastcall Disconnect(void);
	void __fastcall FlushBuffers(bool AInBuf, bool AOutBuf);
	System::Word __fastcall OutFreeSpace(void);
	void __fastcall ToggleDTR(bool AOnOff);
	void __fastcall ToggleRTS(bool AOnOff);
	int __fastcall SendData(void * ABuffer, int ADataSize);
	int __fastcall ReadData(void * ABuffer, int ADataSize);
	int __fastcall SendString(System::AnsiString AStr);
	int __fastcall ReadString(System::AnsiString &AStr, int ADataSize);
	virtual int __fastcall SendReceiveData(System::AnsiString ACommand, int ALen);
	virtual int __fastcall ReceiveData(void) = 0 ;
	int __fastcall Receive(void * ABuffer, int ADataSize);
	__property unsigned RxCount = {read=GetRxCount, nodefault};
	__property int LastResult = {read=FLastResult, write=FLastResult, nodefault};
	__property System::AnsiString ReceivedBuffer = {read=FReceivedBuffer, write=FReceivedBuffer};
	__property System::AnsiString ReceivedData = {read=FReceivedData, write=FReceivedData};
	__property NativeUInt SyncMsgEvent = {read=FSyncMsgEvent, nodefault};
	__property bool TxEmpty = {read=GetTxEmpty, nodefault};
	
__published:
	__property TControlType ControlType = {read=FControlType, write=SetControlType, default=0};
	__property System::UnicodeString ControlIP = {read=FControlIP, write=FControlIP};
	__property System::Word ControlPort = {read=FControlPort, write=FControlPort, nodefault};
	__property int ComPort = {read=FComPort, write=SetComPort, default=0};
	__property TComPortBaudRate ComPortBaudRate = {read=FComPortBaudRate, write=SetComPortBaudRate, default=5};
	__property TComPortDataBits ComPortDataBits = {read=FComPortDataBits, write=SetComPortDataBits, default=3};
	__property TComPortStopBits ComPortStopBits = {read=FComPortStopBits, write=SetComPortStopBits, default=0};
	__property TComPortParity ComPortParity = {read=FComPortParity, write=SetComPortParity, default=0};
	__property TComPortHwHandshaking ComPortHwHandshaking = {read=FComPortHwHandshaking, write=SetComPortHwHandshaking, default=0};
	__property TComPortSwHandshaking ComPortSwHandshaking = {read=FComPortSwHandshaking, write=SetComPortSwHandshaking, default=0};
	__property System::Word ComPortInBufSize = {read=FComPortInBufSize, write=SetComPortInBufSize, default=2048};
	__property System::Word ComPortOutBufSize = {read=FComPortOutBufSize, write=SetComPortOutBufSize, default=2048};
	__property bool EnableDTROnOpen = {read=FEnableDTROnOpen, write=FEnableDTROnOpen, default=1};
	__property System::Word OutputTimeout = {read=FOutputTimeout, write=FOutputTimeout, default=4000};
	__property System::Classes::TNotifyEvent OnDataEvent = {read=FOnDataEvent, write=FOnDataEvent};
	__property int TimeOut = {read=FTimeOut, write=SetTimeOut, default=1000};
	__property System::UnicodeString ErrorString = {read=FErrorString};
	__property System::UnicodeString LogPath = {read=FLogPath, write=FLogPath};
	__property bool LogEnabled = {read=FLogEnabled, write=FLogEnabled, nodefault};
	__property System::UnicodeString LogExt = {read=FLogExt, write=FLogExt};
};


//-- var, const, procedure ---------------------------------------------------
static const System::Word READ_TIMEOUT = System::Word(0x3e8);
static const System::Word WM_SOCKET_MESSAGE = System::Word(0x1401);
static const System::Int8 DCB_Binary = System::Int8(0x1);
static const System::Int8 DCB_ParityCheck = System::Int8(0x2);
static const System::Int8 DCB_OutxCtsFlow = System::Int8(0x4);
static const System::Int8 DCB_OutxDsrFlow = System::Int8(0x8);
static const System::Int8 DCB_DtrControlMask = System::Int8(0x30);
static const System::Int8 DCB_DtrControlDisable = System::Int8(0x0);
static const System::Int8 DCB_DtrControlEnable = System::Int8(0x10);
static const System::Int8 DCB_DtrControlHandshake = System::Int8(0x20);
static const System::Int8 DCB_DsrSensivity = System::Int8(0x40);
static const System::Byte DCB_TXContinueOnXoff = System::Byte(0x80);
static const System::Word DCB_OutX = System::Word(0x100);
static const System::Word DCB_InX = System::Word(0x200);
static const System::Word DCB_ErrorChar = System::Word(0x400);
static const System::Word DCB_NullStrip = System::Word(0x800);
static const System::Word DCB_RtsControlMask = System::Word(0x3000);
static const System::Int8 DCB_RtsControlDisable = System::Int8(0x0);
static const System::Word DCB_RtsControlEnable = System::Word(0x1000);
static const System::Word DCB_RtsControlHandshake = System::Word(0x2000);
static const System::Word DCB_RtsControlToggle = System::Word(0x3000);
static const System::Word DCB_AbortOnError = System::Word(0x4000);
static const unsigned DCB_Reserveds = unsigned(0xffff8000);
static const System::Int8 MAX_RETRY = System::Int8(0x3);
static const System::Int8 D_OK = System::Int8(0x0);
static const System::Int8 D_FALSE = System::Int8(0x1);
static const System::Int8 E_NAK_UNDEFINED = System::Int8(0x1);
static const System::Int8 E_NAK_SYNTAX = System::Int8(0x2);
static const System::Int8 E_NAK_CHECKSUM = System::Int8(0x4);
static const System::Int8 E_NAK_PARITY = System::Int8(0x10);
static const System::Int8 E_NAK_OVERRUN = System::Int8(0x20);
static const System::Int8 E_NAK_FRAMING = System::Int8(0x40);
static const System::Byte E_NAK_TIMEOUT = System::Byte(0x80);
static const System::Byte E_NAK_IGNORED = System::Byte(0x8f);
static const System::Byte E_TIMEOUT = System::Byte(0xf0);
#define INIT_TIMECODE L"00:00:00:00"
#define IDLE_TIMECODE L"--:--:--:--"
extern DELPHI_PACKAGE System::Word __fastcall PAnsiCharToWord(char * AValue);
extern DELPHI_PACKAGE System::Word __fastcall PAnsiCharToWordR(char * AValue);
extern DELPHI_PACKAGE short __fastcall PAnsiCharToSmallInt(char * AValue);
extern DELPHI_PACKAGE short __fastcall PAnsiCharToSmallIntR(char * AValue);
extern DELPHI_PACKAGE int __fastcall PAnsiCharToInt(char * AValue);
extern DELPHI_PACKAGE int __fastcall PAnsiCharToInt2(char * AValue);
extern DELPHI_PACKAGE int __fastcall PAnsiCharToInt3(char * AValue);
extern DELPHI_PACKAGE int __fastcall PAnsiCharToIntR(char * AValue);
extern DELPHI_PACKAGE int __fastcall PAnsiCharToIntR2(char * AValue);
extern DELPHI_PACKAGE int __fastcall PAnsiCharToIntR3(char * AValue);
extern DELPHI_PACKAGE __int64 __fastcall PAnsiCharToInt64(char * AValue);
extern DELPHI_PACKAGE float __fastcall PAnsiCharToSingle(char * AValue);
extern DELPHI_PACKAGE double __fastcall PAnsiCharToDouble(char * AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall PAnsiCharToHexCode(char * AValue, int ADataSize);
extern DELPHI_PACKAGE System::AnsiString __fastcall PAnsiCharToString(char * AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall WordToAnsiString(System::Word AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall WordToAnsiStringR(System::Word AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall WordToAnsiStringWithCRC(short AValue, int &ACrc);
extern DELPHI_PACKAGE System::AnsiString __fastcall DWordToAnsiString(unsigned AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall DWordToAnsiStringR(unsigned AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall DWordToAnsiStringWithCrc(unsigned AValue, int &ACrc);
extern DELPHI_PACKAGE System::AnsiString __fastcall SmallIntToAnsiString(short AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall SmallIntToAnsiStringR(short AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall IntToAnsiString(int AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall IntToAnsiString2(int AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall IntToAnsiString3(int AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall IntToAnsiStringR(int AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall IntToAnsiStringR2(int AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall IntToAnsiStringR3(int AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall Int64ToAnsiString(__int64 AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall SingleToAnsiString(float AValue);
extern DELPHI_PACKAGE System::AnsiString __fastcall DoubleToAnsiString(double AValue);
extern DELPHI_PACKAGE int __fastcall IntToBCD(int AValue);
extern DELPHI_PACKAGE int __fastcall BCDToInt(int AValue);
extern DELPHI_PACKAGE System::UnicodeString __fastcall EncodeTimeCode(const int AHour, const int AMinute, const int ASecond, const int AFrame, bool AExtended = false);
extern DELPHI_PACKAGE void __fastcall DecodeTimeCode(System::UnicodeString ATimeCode, /* out */ int &AHour, /* out */ int &AMinute, /* out */ int &ASecond, /* out */ int &AFrame);
extern DELPHI_PACKAGE System::UnicodeString __fastcall FrameToTimeCode(int AFrame, bool ADropFrame);
extern DELPHI_PACKAGE int __fastcall TimeCodeToFrame(System::UnicodeString ATC, bool ADropFrame);
extern DELPHI_PACKAGE System::UnicodeString __fastcall GetTimeCodeDuration(System::UnicodeString ATC1, System::UnicodeString ATC2, bool ADropFrame);
extern DELPHI_PACKAGE System::UnicodeString __fastcall GetPlusTimeCode(System::UnicodeString ATC1, System::UnicodeString ATC2, bool ADropFrame);
extern DELPHI_PACKAGE System::UnicodeString __fastcall GetMinusTimeCode(System::UnicodeString ATC1, System::UnicodeString ATC2, bool ADropFrame);
extern DELPHI_PACKAGE bool __fastcall IsValidTimeCode(System::UnicodeString ATC, bool ADropFrame);
}	/* namespace Wmserial */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMSERIAL)
using namespace Wmserial;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmserialHPP
