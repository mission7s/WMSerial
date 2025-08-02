// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMPinnacle.pas' rev: 24.00 (Windows)

#ifndef WmpinnacleHPP
#define WmpinnacleHPP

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

namespace Wmpinnacle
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

class DELPHICLASS TWMPinnacle;
class DELPHICLASS TStatusThread;
class PASCALIMPLEMENTATION TWMPinnacle : public Wmserial::TWMSerial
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
	int __fastcall SendCommand(System::Byte CMD1, System::Byte CMD2, System::UnicodeString DataBuf, int DataSize);
	
protected:
	virtual void __fastcall DataEvent(void);
	
public:
	__fastcall virtual TWMPinnacle(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMPinnacle(void);
	bool __fastcall CheckSum(System::AnsiString AValue);
	int __fastcall TransmitStatus(System::Byte Cmd1, System::Byte Cmd2, System::UnicodeString DataBuf, int DataSize);
	int __fastcall TransmitCommand(System::Byte CMD1, System::Byte CMD2, System::UnicodeString DataBuf, int DataSize);
	int __fastcall CmdWhileBusy(void);
	int __fastcall SetProtocol(TPortProtocol PortProtocol, bool Continue);
	int __fastcall GetDeviceTypeName(System::UnicodeString &DeviceTypeName);
	int __fastcall ArchiveDelete(System::UnicodeString ID);
	int __fastcall DeleteProtect(System::UnicodeString ID);
	int __fastcall DeleteUnProtect(System::UnicodeString ID);
	int __fastcall Stop(void);
	int __fastcall Play(void);
	int __fastcall Rec(void);
	int __fastcall Pause(void);
	int __fastcall Step(void);
	int __fastcall Continue(void);
	int __fastcall Jog(int Value);
	int __fastcall Shuttle(int Value);
	int __fastcall IDRename(System::UnicodeString SourceID, System::UnicodeString TargetID);
	int __fastcall NewCopy(System::UnicodeString SourceID, System::UnicodeString TargetID);
	int __fastcall ClosePort(int PortNumber);
	int __fastcall SelectPort(int PortNumber);
	int __fastcall RecordCue(System::UnicodeString ID, System::UnicodeString DurationTC);
	int __fastcall PlayCue(System::UnicodeString ID);
	int __fastcall PlayCueWithData(System::UnicodeString ID, System::UnicodeString StartTC, System::UnicodeString DurationTC);
	int __fastcall IDDelete(System::UnicodeString ID);
	int __fastcall MarkArchiveGet(System::UnicodeString ID);
	int __fastcall DiskClear(void);
	int __fastcall ArchivePut(System::UnicodeString ID);
	int __fastcall SetMinimumFreeSpace(int Percent);
	int __fastcall RecordCueWithData(System::UnicodeString ID, System::UnicodeString StartTC, System::UnicodeString DurationTC);
	int __fastcall Preset(void);
	int __fastcall SetSystemBitRate(int BitRate);
	int __fastcall SetVideoStandard(TVideoStandard Value);
	int __fastcall SetVertLineInfo(System::Byte Nbr, System::Byte Line, System::Byte Field);
	int __fastcall SetGPI(bool Value);
	int __fastcall SetSubcarrierAdjust(short BurstPhase, short HuePhase);
	int __fastcall SetHorizentalSyncTiming(System::Byte Value);
	int __fastcall LouthCopy(System::UnicodeString SourceID, System::Byte SourceNode, System::Byte TargetNode);
	int __fastcall CopyTerminate(System::Byte TargetNode, System::UnicodeString ID);
	int __fastcall Copy(System::Byte SourceNode, System::UnicodeString SourceID, System::Byte BitMask, System::Byte TargetNode, System::UnicodeString TargetID);
	int __fastcall UserInfoOpen(System::Byte Mode, System::UnicodeString ID);
	int __fastcall UserInfoClose(void);
	int __fastcall UserInfoAdd(System::UnicodeString KeyWord, System::UnicodeString Value);
	int __fastcall UserInfoModify(System::UnicodeString KeyWord, System::UnicodeString Value);
	int __fastcall UserInfoDelete(System::UnicodeString KeyWord);
	int __fastcall SetEmbeddedAudio(bool Value);
	int __fastcall PlayCueWithFrame(System::UnicodeString ID, int Position, int Duration);
	int __fastcall OutputProgramID(System::Word ProgramID);
	int __fastcall SetGenLockMode(bool Value);
	int __fastcall SetDecoderConfiguration(int Value);
	int __fastcall SetDropFrame(bool Value);
	int __fastcall SetEncoderAutoStop(bool Value);
	int __fastcall TimeDelayRecordCue(System::UnicodeString ID, System::UnicodeString DurationTC, System::UnicodeString MaxTimeTC);
	int __fastcall TimeDelayRecordCueWithData(System::UnicodeString ID, System::UnicodeString StartTC, System::UnicodeString DurationTC, System::UnicodeString MaxTimeTC);
	int __fastcall TimeDelay(System::UnicodeString ID, int DecoderPort, System::UnicodeString TimeDelayTC, System::UnicodeString MarkInTC, System::UnicodeString DurationTC);
	int __fastcall CancelTimeDelay(System::UnicodeString ID, int DecoderPort);
	int __fastcall AudioCue(System::Byte Value1, System::Byte Value2);
	int __fastcall SetMediaParameters(System::Byte Cmd, System::Byte Parameter);
	int __fastcall SetAudioFormat(System::Byte PairID, System::Byte Format, System::Byte Value);
	int __fastcall SetStartOfClip(System::UnicodeString ID, System::UnicodeString StartTC);
	int __fastcall Open(int PortNumber, System::Byte LockMode);
	int __fastcall GetNext(int &RemainIDCount, System::Classes::TStringList* &IDList);
	int __fastcall GetPortStateStatus(TPortStateStatus &PortStateStatus);
	int __fastcall GetPortSystemStatus(TPortSystemStatus &PortSystemStatus, bool Extend = true);
	int __fastcall GetPortErrorStatus(TPortErrorStatus &PortErrorStatus);
	int __fastcall GetPortSettings(TPortSettings &PortSettings);
	int __fastcall GetPortSupportedMediaFormats(TPortSupportedMediaFormats &PortSupportedMediaFormats);
	int __fastcall GetPositionRequest(TPositionType PositionType, System::UnicodeString &TC);
	int __fastcall GetActiveID(bool &Activate, System::UnicodeString &ActiveID);
	int __fastcall GetDeviceType(System::UnicodeString &DeviceTypeName);
	int __fastcall GetStorageTimeRemaining(System::UnicodeString &TotalTC, System::UnicodeString &AvailableTC, bool Extended = false);
	int __fastcall GetNumberOfIDsStored(int &IDCount, bool Extended = false);
	int __fastcall GetDiskStatus(TDiskStatus &DiskStatus);
	int __fastcall GetSubSystemStatus(TSubSystemStatus &SubSystemStatus);
	int __fastcall GetStandardTime(System::UnicodeString &StandardTime);
	int __fastcall GetMinimumFreeSpacePercentage(int &Percent);
	int __fastcall GetList(TListType ListType, int &RemainIDCount, System::Classes::TStringList* &IDList);
	int __fastcall GetSize(System::UnicodeString ID, System::UnicodeString &DurationTC);
	int __fastcall GetIDsAddedToMainArchive(TListType ListType, int &RemainIDCount, System::Classes::TStringList* &IDList);
	int __fastcall GetIDRequest(System::UnicodeString ID, TIDRequest &IDRequest);
	int __fastcall GetAudioSampleRateAndMode(TAudioSampleRate &AudioSampleRate, TAudioSampleMode &AudioSampleMode);
	int __fastcall GetCompressSystemBitRate(int &SystemBitRate);
	int __fastcall GetCompressVideoBitRate(int &VideoBitRate);
	int __fastcall GetCompressAudioBitRate(int &AudioBitRate);
	int __fastcall GetVideoStandardAndResolution(TVideoStandard &VideoStandard, int &HorizontalResolution, int &VerticalResolution);
	int __fastcall GetClosedCaption(bool &ClosedCaption);
	int __fastcall GetIDsAdded(int &RemainIDCount, System::Classes::TStringList* &IDList);
	int __fastcall GetIDsDeleted(int &RemainIDCount, System::Classes::TStringList* &IDList);
	int __fastcall GetDecoderVideoStandard(TVideoStandard &VideoStandard);
	int __fastcall GetSoftwareRevisionQuery(System::UnicodeString &Revision);
	int __fastcall GetDecoderConfigurationQuery(TDecoderConfiguration &DecoderConfiguration);
	int __fastcall GetAudioFormatQuery(System::Byte PairID, int &Format, int &Value);
	int __fastcall GetUserInfoQuery(System::UnicodeString Keyword, System::UnicodeString &Value);
	int __fastcall GetUserInfoList(System::UnicodeString Keyword, int &RemainCount, System::UnicodeString &Value);
	int __fastcall GetEmbededdAudoioQuery(bool &EmbeddedAudio);
	int __fastcall GetIDQuery(System::UnicodeString ID, TIDRequest &IDRequest);
	int __fastcall GetIDInfoVideoAttributes(System::UnicodeString ID, TVideoAttributes &VideoAttributes);
	int __fastcall GetIDInfoEncodeRates(System::UnicodeString ID, int &EncodeRates);
	int __fastcall GetIDInfoTimeCode(System::UnicodeString ID, System::UnicodeString &StartTC, System::UnicodeString &DurationTC);
	int __fastcall GetIDInfoAudio(System::UnicodeString ID, int &Format1, int &Format2, int &Format3, int &Value1, int &Value2, int &Value3);
	int __fastcall GetIDByteCount(System::UnicodeString ID, int &Current, int &Final);
	int __fastcall GetMediaParametersQuery(System::Byte Cmd, System::Byte &Parameter);
	int __fastcall GetParameterLimits(System::Byte Cmd, System::Byte Parameter, System::UnicodeString &Value);
	int __fastcall GetParametersSupported(System::Byte Cmd, System::Byte Parameter, System::Byte OptParam, bool &Supported);
	int __fastcall GetEncoderAutoStopQuery(bool &AutoStop);
	int __fastcall GetDropFrameQuery(bool &DropFrame);
	int __fastcall GetAudioQueQuery(TAudioQueMode &AudioQueMode, bool &Continued);
	int __fastcall GetVideoStandardQuery(TVideoStandard &VideoStandard);
	int __fastcall GetGenLockModeQuery(bool &GenLockMode);
	int __fastcall GetSubcarrierAdjustQuery(int &BurstPhase, int &HuePhase);
	int __fastcall GetHorizontalSyncTimingQuery(int &Value);
	int __fastcall GetVerticalLineInfoQuery(int Nbr, int &Line, int &Field);
	int __fastcall GetDiskStorageSize(int &Total, int &Available);
	int __fastcall GetProtocolQuery(TPortProtocol &PortProtocol);
	int __fastcall GetAudioLevel(int Level, int &Value);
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
	TWMPinnacle* FPinnacle;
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
	__fastcall TStatusThread(TWMPinnacle* APinnacle);
	__fastcall virtual ~TStatusThread(void);
};


//-- var, const, procedure ---------------------------------------------------
static const System::Int8 PINNACLE_NAK_UNDEFINED = System::Int8(0x1);
static const System::Int8 PINNACLE_NAK_SYNTAX = System::Int8(0x2);
static const System::Int8 PINNACLE_NAK_CHECKSUM = System::Int8(0x4);
static const System::Int8 PINNACLE_NAK_PARITY = System::Int8(0x10);
static const System::Int8 PINNACLE_NAK_OVERRUN = System::Int8(0x20);
static const System::Int8 PINNACLE_NAK_FRAMING = System::Int8(0x40);
static const System::Byte PINNACLE_NAK_TIMEOUT = System::Byte(0x80);
}	/* namespace Wmpinnacle */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMPINNACLE)
using namespace Wmpinnacle;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmpinnacleHPP
