// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMLouth.pas' rev: 24.00 (Windows)

#ifndef WmlouthHPP
#define WmlouthHPP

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

namespace Wmlouth
{
//-- type declarations -------------------------------------------------------
enum DECLSPEC_DENUM TAudioSampleRate : unsigned char { srUnKnown, sr32000, sr44100, sr48000 };

enum DECLSPEC_DENUM TAudioSampleMode : unsigned char { smUnKnown, smStereo, smDual, smJoint, smMono };

enum DECLSPEC_DENUM TVideoStandard : unsigned char { vsNTSC, vsPAL };

enum DECLSPEC_DENUM TVideoFormat : unsigned char { vfMpeg420, vfMpeg422 };

enum DECLSPEC_DENUM TVideoSubFormat : unsigned char { vfsGopIBP, vfsGopIB, vsfGopIOnly };

enum DECLSPEC_DENUM TAudioQueMode : unsigned char { aqOFF, aqPausedFrameAfter30, aqPausedFrameBefore30, aqPausedFrameAfter100, aqPausedFrameBefore100 };

enum DECLSPEC_DENUM TPortProtocol : unsigned char { ppNotSelectedPort, ppLouth, ppOdetics };

struct DECLSPEC_DRECORD TPortStateStatus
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
	bool IDsAdded;
	bool IDsDeleted;
	bool IDsAddedToPeerArch;
	bool NoTimeCode;
};


struct DECLSPEC_DRECORD TPortErrorStatus
{
public:
	bool SystemError;
	bool IllegalValue;
	bool InvalidPort;
	bool WrongPortType;
	bool PortLocked;
	bool NotEnoughDiskSpace;
	bool CmdWhileBusy;
	bool NotSupported;
	bool InvalidID;
	bool IDNotFound;
	bool IDAleadyExists;
	bool IDStillRecording;
	bool IDCuedOrPlaying;
	bool XFerFailed;
	bool XFerComplete;
	bool IDDeleteProtected;
	bool NotInCueState;
	bool CueNotDone;
	bool PortNotIdle;
	bool PortActive;
	bool PortIdle;
	bool OperationFailed;
	bool SystemReboot;
};


struct DECLSPEC_DRECORD TPortSettings
{
public:
	bool Off;
	bool Composite;
	bool SVideo;
	bool YUV;
	bool D1;
	bool GPIEnabled;
};


struct DECLSPEC_DRECORD TPortSupportedMediaFormats
{
public:
	bool JPEG;
	bool MPEG420;
	bool MPEG422;
};


enum DECLSPEC_DENUM TPositionType : unsigned char { ptCurrent, ptRemain };

struct DECLSPEC_DRECORD TDiskStatus
{
public:
	bool DiskNearFull;
};


struct DECLSPEC_DRECORD TSubSystemStatus
{
public:
	bool PeerAvailable;
	bool LocalArchiveAvailable;
	bool SystemArchiveAvailable;
	bool LocalArchiveFull;
	bool SystemArchiveFull;
};


enum DECLSPEC_DENUM TListType : unsigned char { ltAlphanumeric, ltFIFO };

struct DECLSPEC_DRECORD TIDRequest
{
public:
	bool InDisk;
	bool InMarkedForXFer;
	bool InRemoteSystem;
	bool DeleteProtected;
	bool InArchive;
	bool ArchivePending;
	bool InXFer;
	bool OperationPending;
};


struct DECLSPEC_DRECORD TDecoderConfiguration
{
public:
	bool LastFrame;
	bool EOF;
	bool IreSetup;
};


struct DECLSPEC_DRECORD TVideoAttributes
{
public:
	TVideoStandard MediaStandard;
	TVideoFormat MediaFormat;
	TVideoSubFormat MediaSubFormat;
};


typedef void __fastcall (__closure *TOnConnectChanged)(System::Classes::TComponent* Sender, bool AConnected);

typedef void __fastcall (__closure *TOnTimeCodeChanged)(System::Classes::TComponent* Sender, System::UnicodeString ATC);

typedef void __fastcall (__closure *TOnStateStatusChanged)(System::Classes::TComponent* Sender, TPortStateStatus &APortStateStatus);

class DELPHICLASS TWMLouth;
class DELPHICLASS TStatusThread;
class PASCALIMPLEMENTATION TWMLouth : public Wmserial::TWMSerial
{
	typedef Wmserial::TWMSerial inherited;
	
private:
	TStatusThread* FStatusThread;
	System::UnicodeString FCaption;
	System::Word FDeviceID;
	System::Syncobjs::TCriticalSection* FCriticalSection;
	int FPortNumber;
	TPortStateStatus FPortStateStatus;
	System::UnicodeString FCurrentTC;
	bool FConnected;
	bool FAutoStatus;
	TOnConnectChanged FOnConnectChanged;
	TOnTimeCodeChanged FOnTimeCodeChanged;
	TOnStateStatusChanged FOnStateStatusChanged;
	void __fastcall SetCaption(System::UnicodeString AValue);
	void __fastcall SetDeviceID(System::Word AValue);
	void __fastcall SetPortNumber(int AValue);
	void __fastcall SetAutoStatus(bool AValue);
	int __fastcall SendCommand(System::Byte ACMD1, System::Byte ACMD2, System::UnicodeString ADataBuf, int ADataSize);
	
protected:
	virtual void __fastcall DataEvent(void);
	
public:
	__fastcall virtual TWMLouth(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMLouth(void);
	bool __fastcall CheckSum(System::AnsiString AValue);
	int __fastcall TransmitAck(void);
	int __fastcall TransmitNack(System::Byte ANakError);
	int __fastcall TransmitResponse(System::Byte ACMD1, System::Byte ACMD2, System::AnsiString ADataBuf, int ADataSize);
	int __fastcall TransmitStatus(System::Byte ACMD1, System::Byte ACMD2, System::AnsiString ADataBuf, int ADataSize);
	int __fastcall TransmitCommand(System::Byte ACMD1, System::Byte ACMD2, System::UnicodeString ADataBuf, int ADataSize);
	int __fastcall CmdWhileBusy(void);
	int __fastcall LocalDisable(void);
	int __fastcall LocalEnable(void);
	int __fastcall ArchiveDelete(System::UnicodeString AID);
	int __fastcall DeleteProtect(System::UnicodeString AID);
	int __fastcall DeleteUnProtect(System::UnicodeString AID);
	int __fastcall Stop(void);
	int __fastcall Play(void);
	int __fastcall Rec(void);
	int __fastcall Freeze(void);
	int __fastcall Pause(void);
	int __fastcall Step(void);
	int __fastcall Continue(void);
	int __fastcall Jog(int AValue);
	int __fastcall Shuttle(int AValue);
	int __fastcall Unfreeze(void);
	int __fastcall EEMode(bool AValue);
	int __fastcall IDRename(System::UnicodeString ASourceID, System::UnicodeString ATargetID);
	int __fastcall PresetStandardTime(System::Byte ATCMode, System::UnicodeString ATC);
	int __fastcall NewCopy(System::UnicodeString ASourceID, System::UnicodeString ATargetID, System::UnicodeString AMarkInTC, System::UnicodeString ADurationTC);
	int __fastcall SortMode(System::Byte AValue);
	int __fastcall ClosePort(int APortNumber);
	int __fastcall SelectPort(int APortNumber);
	int __fastcall RecordCue(System::UnicodeString AID, System::UnicodeString ADurationTC);
	int __fastcall PlayCue(System::UnicodeString AID);
	int __fastcall PlayCueWithData(System::UnicodeString AID, System::UnicodeString AStartTC, System::UnicodeString ADurationTC);
	int __fastcall IDDelete(System::UnicodeString AID);
	int __fastcall MarkArchiveGet(System::UnicodeString AID);
	int __fastcall DiskClear(void);
	int __fastcall ArchivePut(System::UnicodeString AID);
	int __fastcall SetMinimumFreeSpace(int APercent);
	int __fastcall RecordCueWithData(System::UnicodeString AID, System::UnicodeString AStartTC, System::UnicodeString ADurationTC);
	int __fastcall SelectLogicalDrive(System::Byte AValue);
	int __fastcall SystemDeleteID(System::UnicodeString AID);
	int __fastcall Preset(void);
	int __fastcall SetVideoBitRate(int ABitRate);
	int __fastcall SetAudioSampleRate(System::Byte ASampleRate);
	int __fastcall SetAudioBitrate(System::Byte ABitRate);
	int __fastcall SetAudioInLevel(System::Word ALevel);
	int __fastcall SetAudioOutLevel(System::Word ALevel);
	int __fastcall SetVideoCompParameters(int AParam);
	int __fastcall SelectOutput(System::Byte AOutput);
	int __fastcall SelectInput(System::Byte AInput);
	int __fastcall RecordMode(System::Word AMode);
	int __fastcall SetSubcarrierAdjust(short ABurstPhase, short AHuePhase);
	int __fastcall SetHorizentalSyncTiming(System::Word AValue);
	int __fastcall SetDiskPreroll(System::Byte AFrame, System::Byte ASecond);
	int __fastcall LouthCopy(System::UnicodeString ASourceID, System::Byte ASourceNode, System::Byte ATargetNode);
	int __fastcall LouthDelete(System::UnicodeString AID, System::Byte ANode);
	int __fastcall CopyTerminate(System::Byte ATargetNode, System::UnicodeString AID);
	int __fastcall Open(int APortNumber, System::Byte ALockMode);
	int __fastcall GetNext(int &ARemainIDCount, System::Classes::TStringList* &AIDList);
	int __fastcall GetLastResponse(int &AResponse);
	int __fastcall GetPortStateStatus(TPortStateStatus &APortStateStatus);
	int __fastcall GetPortSystemStatus(TPortSystemStatus &APortSystemStatus, bool AExtend = true);
	int __fastcall GetPortErrorStatus(TPortErrorStatus &APortErrorStatus);
	int __fastcall GetPortSettings(TPortSettings &APortSettings);
	int __fastcall GetPortSupportedMediaFormats(TPortSupportedMediaFormats &APortSupportedMediaFormats);
	int __fastcall GetPositionRequest(TPositionType APositionType, System::UnicodeString &ATC);
	int __fastcall GetActiveID(bool &AActivate, System::UnicodeString &AActiveID);
	int __fastcall GetStorageTimeRemaining(System::UnicodeString &ATotalTC, System::UnicodeString &AAvailableTC, bool AExtended = false);
	int __fastcall GetNumberOfIDsStored(int &AIDCount, bool AExtended = false);
	int __fastcall GetDiskStatus(TDiskStatus &ADiskStatus);
	int __fastcall GetSubSystemStatus(TSubSystemStatus &ASubSystemStatus);
	int __fastcall GetStandardTime(System::UnicodeString &AStandardTime);
	int __fastcall GetMinimumFreeSpacePercentage(int &APercent);
	int __fastcall GetList(TListType AListType, int &ARemainIDCount, System::Classes::TStringList* &AIDList);
	int __fastcall GetSize(System::UnicodeString AID, System::UnicodeString &ADurationTC);
	int __fastcall GetIDsAddedToMainArchive(TListType AListType, int &ARemainIDCount, System::Classes::TStringList* &AIDList);
	int __fastcall GetIDRequest(System::UnicodeString AID, TIDRequest &AIDRequest);
	int __fastcall GetAudioSampleRateAndMode(TAudioSampleRate &AAudioSampleRate, TAudioSampleMode &AAudioSampleMode);
	int __fastcall GetCompressSystemBitRate(int &ASystemBitRate);
	int __fastcall GetCompressVideoBitRate(int &AVideoBitRate);
	int __fastcall GetCompressAudioBitRate(int &AAudioBitRate);
	int __fastcall GetVideoStandardAndResolution(TVideoStandard &AVideoStandard, int &AHorizontalResolution, int &AVerticalResolution);
	int __fastcall GetClosedCaption(bool &AClosedCaption);
	int __fastcall GetIDsAdded(int &ARemainIDCount, System::Classes::TStringList* &AIDList);
	int __fastcall GetIDsDeleted(int &ARemainIDCount, System::Classes::TStringList* &AIDList);
	int __fastcall AbortMacro(System::Word AValue);
	int __fastcall ActiveMacroList(System::Word &AMacroList);
	int __fastcall CopyFileMacro(System::Word AMacroNum, System::Byte ASource, System::Byte ADestination);
	int __fastcall GetFromArchiveMacro(System::Word AMacroNum);
	int __fastcall SendArchiveMacro(System::Word AMacroNum);
	int __fastcall PrepareIDToPlay(System::Word AMacroNum, System::Byte APrepareFH, System::UnicodeString AID, System::UnicodeString AStartTC, System::UnicodeString AEndTC);
	int __fastcall CloseIDFromPlay(System::Word AMacroNum, System::UnicodeString AID);
	__property TPortStateStatus PortStateStatus = {read=FPortStateStatus};
	__property System::UnicodeString CurrentTC = {read=FCurrentTC};
	
__published:
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property System::Word DeviceID = {read=FDeviceID, write=SetDeviceID, nodefault};
	__property int PortNumber = {read=FPortNumber, write=SetPortNumber, nodefault};
	__property bool AutoStatus = {read=FAutoStatus, write=SetAutoStatus, nodefault};
	__property TOnConnectChanged OnConnectChanged = {read=FOnConnectChanged, write=FOnConnectChanged};
	__property TOnTimeCodeChanged OnTimeCodeChanged = {read=FOnTimeCodeChanged, write=FOnTimeCodeChanged};
	__property TOnStateStatusChanged OnStateStatusChanged = {read=FOnStateStatusChanged, write=FOnStateStatusChanged};
};


class PASCALIMPLEMENTATION TStatusThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TWMLouth* FLouth;
	NativeUInt FExecuteEvent;
	NativeUInt FCompleteEvent;
	bool FSaveConnected;
	TPortStateStatus FSaveStateStatus;
	System::UnicodeString FSaveTC;
	void __fastcall DoStatus(void);
	void __fastcall DoControl(void);
	
protected:
	virtual void __fastcall Execute(void);
	
public:
	__fastcall TStatusThread(TWMLouth* ALouth);
	__fastcall virtual ~TStatusThread(void);
};


//-- var, const, procedure ---------------------------------------------------
static const System::Int8 LOUTH_NAK_UNDEFINED = System::Int8(0x1);
static const System::Int8 LOUTH_NAK_SYNTAX = System::Int8(0x2);
static const System::Int8 LOUTH_NAK_CHECKSUM = System::Int8(0x4);
static const System::Int8 LOUTH_NAK_PARITY = System::Int8(0x10);
static const System::Int8 LOUTH_NAK_OVERRUN = System::Int8(0x20);
static const System::Int8 LOUTH_NAK_FRAMING = System::Int8(0x40);
static const System::Byte LOUTH_NAK_TIMEOUT = System::Byte(0x80);
}	/* namespace Wmlouth */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMLOUTH)
using namespace Wmlouth;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmlouthHPP
