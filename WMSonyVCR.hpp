// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMSonyVCR.pas' rev: 24.00 (Windows)

#ifndef WmsonyvcrHPP
#define WmsonyvcrHPP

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

namespace Wmsonyvcr
{
//-- type declarations -------------------------------------------------------
enum DECLSPEC_DENUM TTimerMode : unsigned char { tmTimecode, tmTimer1 };

enum DECLSPEC_DENUM TTapeDirection : unsigned char { tdFWD, tdREV };

enum DECLSPEC_DENUM TDTTraceMode : unsigned char { dtField, dtFrame };

struct DECLSPEC_DRECORD TStatusSense
{
public:
	bool Local;
	bool HeadError;
	bool TapeTrouble;
	bool RefVdMissing;
	bool CassetteOut;
	bool Play;
	bool Rec;
	bool FastFoward;
	bool Rewind;
	bool Eject;
	bool Stop;
	bool TensionRelease;
	bool StandBy;
	bool CueUpComplete;
	bool Still;
	TTapeDirection TapeDirection;
	bool VarMode;
	bool Jog;
	bool Shuttle;
	bool TsoMode;
	bool ServoLock;
	bool InMode;
	bool OutMode;
	bool AudioIn;
	bool AudioOut;
	bool CFMode;
	bool FreezeOn;
	bool AutoMode;
	bool PrerollOrCueUp;
	bool Preview;
	bool AutoEdit;
	bool Review;
	bool Edit;
	bool FullEEOn;
	bool SelectEEOn;
	bool A1Cue;
	bool A2Cue;
	bool TimeCodeLTC;
	bool Video;
	bool Assemble;
	bool Insert;
	bool LampREV;
	bool LampFWD;
	bool LampStill;
	bool InOutStatus;
	bool SyncActive;
	bool AudioSplit;
	bool VarMemoryActive;
	bool VarMemoryMode;
	bool RecInhibit;
	bool SystemAlarm;
	bool ServoAlarm;
	bool ColorFrameLock;
	bool EndOfTape;
	bool NearEndOfTape;
	bool LostLock;
	bool BuzzerOn;
	bool VideoLack;
	bool FunctionAbort;
	bool FeedMode;
	bool FeedReady;
	bool FeedExecute;
	TDTTraceMode DTTraceMode;
	bool DA1;
	bool DA2;
	bool DA3;
	bool DA4;
	bool DA5;
	bool DA6;
	bool DA7;
	bool DA8;
	bool Thread;
	bool TapeEnd;
	bool TapeTop;
	bool DA9;
	bool DA10;
	bool DA11;
	bool DA12;
};


typedef void __fastcall (__closure *TOnConnectChanged)(System::Classes::TComponent* Sender, bool AConnected);

typedef void __fastcall (__closure *TOnTimeCodeChanged)(System::Classes::TComponent* Sender, bool ADropFrame, System::UnicodeString ATC, System::UnicodeString AUB);

typedef void __fastcall (__closure *TOnTimerModeChanged)(System::Classes::TComponent* Sender, TTimerMode ATimerMode);

typedef void __fastcall (__closure *TOnStatusChanged)(System::Classes::TComponent* Sender, TStatusSense &AStatusSence);

class DELPHICLASS TWMSonyVCR;
class DELPHICLASS TStatusThread;
class PASCALIMPLEMENTATION TWMSonyVCR : public Wmserial::TWMSerial
{
	typedef Wmserial::TWMSerial inherited;
	
private:
	TStatusThread* FStatusThread;
	System::UnicodeString FCaption;
	System::Word FDeviceID;
	System::Syncobjs::TCriticalSection* FCriticalSection;
	TStatusSense FStatusSense;
	System::UnicodeString FCurrentTC;
	System::UnicodeString FCurrentUB;
	bool FCurrentDropFrame;
	TTimerMode FCurrentTimerMode;
	bool FConnected;
	bool FAutoStatus;
	TOnConnectChanged FOnConnectChanged;
	TOnTimeCodeChanged FOnTimeCodeChanged;
	TOnTimerModeChanged FOnTimerModeChanged;
	TOnStatusChanged FOnStatusChanged;
	void __fastcall SetCaption(System::UnicodeString AValue);
	void __fastcall SetDeviceID(System::Word AValue);
	void __fastcall SetAutoStatus(bool AValue);
	int __fastcall SendCommand(System::Byte CMD1, System::Byte CMD2, System::UnicodeString DataBuf, int DataSize);
	
protected:
	virtual void __fastcall DataEvent(void);
	
public:
	__fastcall virtual TWMSonyVCR(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMSonyVCR(void);
	bool __fastcall CheckSum(System::AnsiString AValue);
	int __fastcall TransmitStatus(System::Byte Cmd1, System::Byte Cmd2, System::UnicodeString DataBuf, int DataSize);
	int __fastcall TransmitCommand(System::Byte CMD1, System::Byte CMD2, System::UnicodeString DataBuf, int DataSize);
	int __fastcall TransmitResponse(System::Byte CMD1, System::Byte CMD2, System::UnicodeString DataBuf, int DataSize);
	int __fastcall TransmitAck(void);
	int __fastcall TransmitNak(System::Byte AResult);
	int __fastcall LocalDisable(void);
	int __fastcall DeviceTypeRequest(System::Word &DeviceType);
	int __fastcall LocalEnable(void);
	int __fastcall Stop(void);
	int __fastcall Play(void);
	int __fastcall Rec(void);
	int __fastcall StandByOFF(void);
	int __fastcall StandByON(void);
	int __fastcall DMCStart(void);
	int __fastcall Eject(void);
	int __fastcall FastFWD(void);
	int __fastcall Rewind(void);
	int __fastcall JogFWD(System::Byte Data1, System::Byte Data2 = (System::Byte)(0x0));
	int __fastcall VarFWD(System::Byte Data1, System::Byte Data2 = (System::Byte)(0x0));
	int __fastcall ShuttleFWD(System::Byte Data1, System::Byte Data2 = (System::Byte)(0x0));
	int __fastcall JogREV(System::Byte Data1, System::Byte Data2 = (System::Byte)(0x0));
	int __fastcall VarREV(System::Byte Data1, System::Byte Data2 = (System::Byte)(0x0));
	int __fastcall ShuttleREV(System::Byte Data1, System::Byte Data2 = (System::Byte)(0x0));
	int __fastcall Preroll(void);
	int __fastcall CueUpwithData(System::UnicodeString TC);
	int __fastcall SyncPlay(void);
	int __fastcall ProgramPlayPlus(System::Byte Data);
	int __fastcall ProgramPlayMinus(System::Byte Data);
	int __fastcall DMCPreroll(void);
	int __fastcall Preview(void);
	int __fastcall Review(void);
	int __fastcall AutoEdit(void);
	int __fastcall DMCRun(void);
	int __fastcall DMCPreview(void);
	int __fastcall TensionRelease(void);
	int __fastcall AntiCLogTimerDisable(void);
	int __fastcall AntiCLogTimerEnable(void);
	int __fastcall DMCSetFWD(System::Byte Data1, System::Byte Data2 = (System::Byte)(0x0));
	int __fastcall DMCSetREV(System::Byte Data1, System::Byte Data2 = (System::Byte)(0x0));
	int __fastcall FullEEOff(void);
	int __fastcall FullEEOn(void);
	int __fastcall SelectEEOn(void);
	int __fastcall EditOff(void);
	int __fastcall EditOn(void);
	int __fastcall FreezeOff(void);
	int __fastcall FreezeOn(void);
	int __fastcall Timer1Preset(System::UnicodeString TC, bool DropFrame = false);
	int __fastcall TimeCodePreset(System::UnicodeString TC, bool ColorFraming, bool DropFrame = false);
	int __fastcall UsersBitPreset(System::UnicodeString UB);
	int __fastcall UsersBitWithFlagPreset(System::UnicodeString UB, System::Byte Flag);
	int __fastcall Timer1Reset(void);
	int __fastcall InEntry(void);
	int __fastcall OutEntry(void);
	int __fastcall AInEntry(void);
	int __fastcall AOutEntry(void);
	int __fastcall InDataPreset(System::UnicodeString TC);
	int __fastcall OutDataPreset(System::UnicodeString TC);
	int __fastcall AInDataPreset(System::UnicodeString TC);
	int __fastcall AOutDataPreset(System::UnicodeString TC);
	int __fastcall InShiftPlus(void);
	int __fastcall InShiftMinus(void);
	int __fastcall OutShiftPlus(void);
	int __fastcall OutShiftMinus(void);
	int __fastcall AInShiftPlus(void);
	int __fastcall AInShiftMinus(void);
	int __fastcall AOutShiftPlus(void);
	int __fastcall AOutShiftMinus(void);
	int __fastcall InReset(void);
	int __fastcall OutReset(void);
	int __fastcall AInReset(void);
	int __fastcall AOutReset(void);
	int __fastcall InRecall(void);
	int __fastcall OutRecall(void);
	int __fastcall AInRecall(void);
	int __fastcall AOutRecall(void);
	int __fastcall LostLockReset(void);
	int __fastcall EditPreset(System::Byte Data1, System::Byte Data2);
	int __fastcall PrerollTimePreset(System::UnicodeString TC);
	int __fastcall TapeAutoSelect(System::Byte Data);
	int __fastcall ServoReferenceSelect(System::Byte Data);
	int __fastcall HeadSelect(System::Byte Data);
	int __fastcall ColorFrameSelect(System::Byte Data);
	int __fastcall TimerModeSelect(System::Byte Data);
	int __fastcall InputCheck(System::Byte Data);
	int __fastcall PBFieldFrameSel(System::Byte Data);
	int __fastcall EditFieldSelect(System::Byte Data);
	int __fastcall FreezeModeSelect(System::Byte Data);
	int __fastcall PostRollTime(System::UnicodeString TC);
	int __fastcall PreReadModeSelect(System::Byte Data);
	int __fastcall RecINHPreset(System::Byte Data);
	int __fastcall DeltaTPlayPreset(bool FeedPlay, System::Byte Data2, System::Byte Data3 = (System::Byte)(0x0));
	int __fastcall AutoModeOff(void);
	int __fastcall AutoModeOn(void);
	int __fastcall AudioSplitOff(void);
	int __fastcall AudioSplitOn(void);
	int __fastcall VarMemOff(void);
	int __fastcall VarMemOn(void);
	int __fastcall VideoReferenceDisableOff(void);
	int __fastcall VideoReferenceDisableOn(void);
	int __fastcall DAInputSelect(System::Byte Data1, System::Byte Data2);
	int __fastcall DASysEmphasisPreset(System::Byte Data1, System::Byte Data2);
	int __fastcall ExtendedDAInputSelect(System::Byte Data1, System::Byte Data2);
	int __fastcall VITCByPass(System::Byte Data);
	int __fastcall LTCGeneratorModeSelect(System::Byte Data1, System::Byte Data2);
	int __fastcall RecordLTCSelect(System::Byte Data);
	int __fastcall VideoInputSelect(System::Word Data);
	int __fastcall OutputVideoLevel(bool Flag, System::Word Data);
	int __fastcall OutputSetupLevel(bool Flag, System::Byte Data = (System::Byte)(0x0));
	int __fastcall OutputChromaLevel(bool Flag, System::Word Data = (System::Word)(0x0));
	int __fastcall ExtendedOutputVideoLevelControl(System::Byte DataType, System::Word Data23, System::Word Data45, System::Word Data67);
	int __fastcall OutputHPhase(bool Flag, System::Byte Data = (System::Byte)(0x0));
	int __fastcall OutputSCPhase(bool Flag, System::Word Data = (System::Word)(0x0));
	int __fastcall OutputVideoHue(bool Flag, System::Byte Data = (System::Byte)(0x0));
	int __fastcall OutputSystemPhase(int Data);
	int __fastcall SuperImpose(System::Byte Data);
	int __fastcall VideoControlDataSet(void);
	int __fastcall AudioInputLevel(System::Byte DataType, System::Word DA1, System::Word DA2, System::Word DA3, System::Word DA4);
	int __fastcall AudioOutputLevel(System::Byte DataType, System::Word DA1, System::Word DA2, System::Word DA3, System::Word DA4);
	int __fastcall ExtendedAudioInputLevel(System::Byte AuxAudioChannel, System::Byte MainAudioChannel, int Data);
	int __fastcall ExtendedAudioOutputLevel(System::Byte AuxAudioChannel, System::Byte MainAudioChannel, int Data);
	int __fastcall AudioOutputPhase(int DataType, int Data);
	int __fastcall CrossFadeTimePreset(System::Byte DataType, System::Word Data23, System::Word Data45, System::Word Data67, System::Word Data89);
	int __fastcall AudioMonitorChannelSelect(System::Byte AuxAudioLeftChannel, System::Byte AuxAudioRightChannel, System::Byte MainAudioLeftChannel, System::Byte MainAudioRightChannel);
	int __fastcall AudioControlDataSet(void);
	int __fastcall LocalKeyMapControl(bool TTP, System::Byte Data2, System::Byte Data3);
	int __fastcall StillOffTime(System::Word Minute, System::Word Second);
	int __fastcall StandByOffTime(System::Word Minute, System::Word Second);
	int __fastcall GetTCGenDataSense(System::Byte DataType, bool &DropFrame, System::UnicodeString &TC, System::UnicodeString &UB);
	int __fastcall GetCurrentTimeSense(System::Byte DataType, bool &DropFrame, System::UnicodeString &TC, System::UnicodeString &UB);
	int __fastcall GetInDataSense(bool &DropFrame, System::UnicodeString &TC);
	int __fastcall GetOutDataSense(bool &DropFrame, System::UnicodeString &TC);
	int __fastcall GetAInDataSense(bool &DropFrame, System::UnicodeString &TC);
	int __fastcall GetAOutDataSense(bool &DropFrame, System::UnicodeString &TC);
	int __fastcall GetStatusSense(TStatusSense &StatusSense);
	int __fastcall GetExtendedVTRStatusSense(System::Byte Block, System::UnicodeString &ExtendedVTRStatusData);
	int __fastcall GetSignalControlDataSense(System::Byte VideoSet, System::Byte AudioSet, System::UnicodeString &SignalControlData);
	int __fastcall GetSupportedSignalSense(System::Byte Block, System::UnicodeString &SupportedSignalData);
	int __fastcall GetVideoControlDataSense(System::Byte Block, System::Byte DataNo, System::UnicodeString &VideoControlData);
	int __fastcall GetAudioControlDataSense(System::Byte Block, System::Byte DataNo, System::UnicodeString &AudioControlData);
	int __fastcall GetLocalKeyMapSense(void);
	int __fastcall GetHMDataSense(System::Byte DataType, System::UnicodeString &HMData);
	int __fastcall GetRemainTimeSense(bool &DropFrame, System::UnicodeString &TC, System::Word &DT);
	int __fastcall GetCommandSpeedSense(System::Byte &CommandSpeedData1, System::Byte &CommandSpeedData2);
	int __fastcall GetVariableMemorySpeedSense(System::Byte &VariableMemorySpeedData1, System::Byte &VariableMemorySpeedData2);
	int __fastcall GetEditPresetSense(System::Byte Block, System::UnicodeString &EditPresetData);
	int __fastcall GetPrerollTimeSense(bool &DropFrame, System::UnicodeString &TC);
	int __fastcall GetTapeAutoSense(System::Byte &TapeAutoData);
	int __fastcall GetServoREFSense(System::Byte &ServoREFData);
	int __fastcall GetTimerModeSense(TTimerMode &TimerMode);
	int __fastcall GetPostrollTimeSense(bool &DropFrame, System::UnicodeString &TC);
	int __fastcall GetRecordInhibitSense(System::Byte &RecordInhibitData1, System::Byte &RecordInhibitData2);
	int __fastcall GetDeltaTPlayPresetSense(System::Byte &DeltaTPlayPresetStatus, System::Byte &DeltaTPlayPresetSpeed1, System::Byte &DeltaTPlayPresetSpeed2);
	int __fastcall GetDAInputSense(System::Byte &DAInputStatus);
	int __fastcall GetDASysEmphasisSense(System::Byte &DASysEmphasisStatus);
	int __fastcall GetDAInpEmphasisSense(System::Byte &DAInpEmphasisStatus);
	int __fastcall GetDAPBEmphasisSense(System::Byte &DAPBEmphasisStatus);
	int __fastcall GetExtendedDAInputSense(System::Byte Channel, System::UnicodeString ExtendedDAInputData);
	int __fastcall GetDASamplingFreqSense(System::Byte &DASamplingFreq);
	int __fastcall GetVITCBypassSense(System::Byte &VITCBypassData);
	int __fastcall GetLTCGeneratorModeSense(System::Byte &LTCGeneratorModeData1, System::Byte &LTCGeneratorModeData2);
	int __fastcall GetVITCGeneratorModeSense(System::Byte &VITCGeneratorModeData1, System::Byte &VITCGeneratorModeData2);
	int __fastcall GetRecordLTCSense(System::Byte &RecordLTCData);
	int __fastcall GetVideoInputSense(System::Byte &VideoInputData1, System::Byte &VideoInputData2);
	int __fastcall GetSuperImposeSense(System::Byte &SuperImposeData);
	int __fastcall GetAudioMonitorChannelSense(System::UnicodeString &AudioMonitorChannelData);
	int __fastcall SetBeforeFrame(void);
	int __fastcall SetAfterFrame(void);
	__property TStatusSense StatusSense = {read=FStatusSense};
	__property System::UnicodeString CurrentTC = {read=FCurrentTC};
	__property System::UnicodeString CurrentUB = {read=FCurrentUB};
	__property bool CurrentDropFrame = {read=FCurrentDropFrame, nodefault};
	
__published:
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property System::Word DeviceID = {read=FDeviceID, write=SetDeviceID, nodefault};
	__property bool AutoStatus = {read=FAutoStatus, write=SetAutoStatus, nodefault};
	__property TOnConnectChanged OnConnectChanged = {read=FOnConnectChanged, write=FOnConnectChanged};
	__property TOnTimeCodeChanged OnTimeCodeChanged = {read=FOnTimeCodeChanged, write=FOnTimeCodeChanged};
	__property TOnTimerModeChanged OnTimerModeChanged = {read=FOnTimerModeChanged, write=FOnTimerModeChanged};
	__property TOnStatusChanged OnStatusChanged = {read=FOnStatusChanged, write=FOnStatusChanged};
};


class PASCALIMPLEMENTATION TStatusThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TWMSonyVCR* FSonyVCR;
	NativeUInt FExecuteEvent;
	NativeUInt FCompleteEvent;
	bool FSaveConnected;
	TStatusSense FSaveStatusSense;
	System::UnicodeString FSaveTC;
	System::UnicodeString FSaveUB;
	bool FSaveDropFrame;
	TTimerMode FSaveTimerMode;
	void __fastcall DoStatus(void);
	void __fastcall DoControl(void);
	
protected:
	virtual void __fastcall Execute(void);
	
public:
	__fastcall TStatusThread(TWMSonyVCR* ASonyVCR);
	__fastcall virtual ~TStatusThread(void);
};


//-- var, const, procedure ---------------------------------------------------
static const System::Int8 SONY_VCR_NAK_UNDEFINED = System::Int8(0x1);
static const System::Int8 SONY_VCR_NAK_SYNTAX = System::Int8(0x2);
static const System::Int8 SONY_VCR_NAK_CHECKSUM = System::Int8(0x4);
static const System::Int8 SONY_VCR_NAK_PARITY = System::Int8(0x10);
static const System::Int8 SONY_VCR_NAK_OVERRUN = System::Int8(0x20);
static const System::Int8 SONY_VCR_NAK_FRAMING = System::Int8(0x40);
static const System::Byte SONY_VCR_NAK_TIMEOUT = System::Byte(0x80);
static const System::Int8 ACKCMD1 = System::Int8(0x10);
static const System::Int8 ACKCMD2 = System::Int8(0x1);
static const System::Int8 NAKCMD1 = System::Int8(0x11);
static const System::Int8 NAKCMD2 = System::Int8(0x12);
static const System::Int8 tcLTC = System::Int8(0x1);
static const System::Int8 tcTimer = System::Int8(0x4);
static const System::Int8 NTSC = System::Int8(0x0);
static const System::Int8 PAL_M = System::Int8(0x0);
static const System::Int8 PAL = System::Int8(0x1);
static const System::Int8 SECAM = System::Int8(0x1);
static const System::Int8 STILL = System::Int8(0x0);
static const System::Int8 GENTC = System::Int8(0x1);
static const System::Int8 GENUB = System::Int8(0x10);
static const System::Int8 GENTCUB = System::Int8(0x11);
static const System::Int8 NONDROPFRM = System::Int8(0x0);
static const System::Int8 DROPFRM = System::Int8(0x1);
static const System::Int8 NONCOLORFRM = System::Int8(0x0);
static const System::Int8 COLORFRM = System::Int8(0x1);
static const System::Int8 TIMECODE = System::Int8(0x0);
static const System::Int8 TIMER1 = System::Int8(0x1);
static const System::Byte DEPEENDSONDEVICE = System::Byte(0xff);
static const System::Int8 AUTO = System::Int8(0x0);
static const System::Int8 TAPE = System::Int8(0x1);
static const System::Int8 EXTERN = System::Int8(0x1);
static const System::Int8 INPUT = System::Int8(0x2);
static const System::Int8 RPHEAD = System::Int8(0x0);
static const System::Int8 PLAYHEAD = System::Int8(0x1);
static const System::Int8 FIELD2 = System::Int8(0x1);
static const System::Int8 FIELD4 = System::Int8(0x2);
static const System::Int8 FIELD8 = System::Int8(0x3);
static const System::Int8 RELEASEEEMODE = System::Int8(0x0);
static const System::Int8 FORCEDEEMODE = System::Int8(0x1);
static const System::Int8 FIELD = System::Int8(0x0);
static const System::Int8 FRAME = System::Int8(0x1);
static const System::Int8 FIELD_1_2 = System::Int8(0x0);
static const System::Int8 FIELD_1 = System::Int8(0x1);
static const System::Int8 FIELD_2 = System::Int8(0x2);
static const System::Int8 FRAME_1_2 = System::Int8(0x3);
static const System::Int8 FRAME_2_1 = System::Int8(0x4);
static const System::Int8 DISABLE = System::Int8(0x0);
static const System::Int8 ENABLE = System::Int8(0x1);
static const System::Int8 DIGITALAUDIO = System::Int8(0x0);
static const System::Int8 ANALOGAUDIO = System::Int8(0x1);
static const System::Int8 NOCHANGE = System::Int8(0x10);
static const System::Int8 DAOFF = System::Int8(0x0);
static const System::Int8 DAON = System::Int8(0xf);
static const System::Int8 ANALOG = System::Int8(0x0);
static const System::Int8 AES_EBU = System::Int8(0x1);
static const System::Int8 SDI = System::Int8(0x2);
static const System::Int8 SDTI = System::Int8(0x3);
static const System::Int8 INTERNAL_SG = System::Int8(0xe);
static const System::Int8 NO_CHANGE = System::Int8(0xf);
static const System::Int8 RECORDLTC = System::Int8(0x0);
static const System::Int8 RECORDVITC = System::Int8(0x1);
static const System::Int8 GENERATELTC = System::Int8(0x0);
static const System::Int8 EXTERNALLTC = System::Int8(0x1);
static const System::Word ANALOG_COMPOSITE = System::Word(0x101);
static const System::Word ANALOG_COMPONENT = System::Word(0x102);
static const System::Word SDI_INP = System::Word(0x202);
static const System::Word DUB_INP = System::Word(0x208);
static const System::Word SDTI_INP = System::Word(0x802);
static const System::Word INTERNAL_GENERATOR = System::Word(0x800);
static const System::Int8 COMPOSITE = System::Int8(0x10);
static const System::Int8 YPbPr = System::Int8(0x20);
static const System::Int8 GBR = System::Int8(0x40);
static const System::Byte HDYPbPr = System::Byte(0xa0);
static const System::Int8 SUPERIMPOSEOFF = System::Int8(0x0);
static const System::Int8 SUPERIMPOSEON = System::Int8(0x1);
static const System::Int8 AUDIO = System::Int8(0x1);
static const System::Int8 VIDEO = System::Int8(0x2);
extern DELPHI_PACKAGE System::UnicodeString __fastcall PAnsiCharToTC(char * Buffer, bool &DropFrame);
extern DELPHI_PACKAGE System::UnicodeString __fastcall PAnsiCharToUB(char * Buffer);
}	/* namespace Wmsonyvcr */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMSONYVCR)
using namespace Wmsonyvcr;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmsonyvcrHPP
