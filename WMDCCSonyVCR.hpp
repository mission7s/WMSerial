// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMDCCSonyVCR.pas' rev: 24.00 (Windows)

#ifndef WmdccsonyvcrHPP
#define WmdccsonyvcrHPP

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
#include <WMSonyVCR.hpp>	// Pascal unit

//-- user supplied -----------------------------------------------------------

namespace Wmdccsonyvcr
{
//-- type declarations -------------------------------------------------------
typedef void __fastcall (__closure *TOnTimeCodeChanged)(System::Classes::TComponent* Sender, bool DropFrame, System::UnicodeString TC, System::UnicodeString UB);

typedef void __fastcall (__closure *TOnStatusChanged)(System::Classes::TComponent* Sender, Wmsonyvcr::TStatusSense &StatusSense);

class DELPHICLASS TWMDCCSonyVCR;
class PASCALIMPLEMENTATION TWMDCCSonyVCR : public Wmdcctools::TWMDCCClient
{
	typedef Wmdcctools::TWMDCCClient inherited;
	
private:
	System::Word FDeviceType;
	bool FDropFrame;
	System::UnicodeString FTC;
	System::UnicodeString FUB;
	Wmsonyvcr::TStatusSense FStatusSense;
	System::UnicodeString FExtendedVTRStatusData;
	System::UnicodeString FSignalControlData;
	System::UnicodeString FSupportedSignalData;
	System::UnicodeString FVideoControlData;
	System::UnicodeString FAudioControlData;
	System::UnicodeString FHMData;
	System::UnicodeString FRemainTC;
	System::Word FDT;
	System::Byte FCommandSpeedData1;
	System::Byte FCommandSpeedData2;
	System::Byte FVariableMemorySpeedData1;
	System::Byte FVariableMemorySpeedData2;
	System::UnicodeString FEditPresetData;
	System::UnicodeString FPrerollTC;
	System::Byte FTapeAutoData;
	System::Byte FServoREFData;
	System::Byte FTimerModeData;
	System::UnicodeString FPostrollTC;
	System::Byte FRecordInhibitData1;
	System::Byte FRecordInhibitData2;
	System::Byte FDeltaTPlayPresetStatus;
	System::Byte FDeltaTPlayPresetSpeed1;
	System::Byte FDeltaTPlayPresetSpeed2;
	System::Byte FDAInputStatus;
	System::Byte FDASysEmphasisStatus;
	System::Byte FDAInpEmphasisStatus;
	System::Byte FDAPBEmphasisStatus;
	System::UnicodeString FExtendedDAInputData;
	System::Byte FDASamplingFreq;
	System::Byte FVITCBypassData;
	System::Byte FLTCGeneratorModeData1;
	System::Byte FLTCGeneratorModeData2;
	System::Byte FVITCGeneratorModeData1;
	System::Byte FVITCGeneratorModeData2;
	System::Byte FRecordLTCData;
	System::Byte FVideoInputData1;
	System::Byte FVideoInputData2;
	System::Byte FSuperImposeData;
	System::UnicodeString FAudioMonitorChannelData;
	TOnTimeCodeChanged FOnTimeCodeChanged;
	TOnStatusChanged FOnStatusChanged;
	int __fastcall TransmitCommand(System::Byte CMD1, System::Byte CMD2, System::UnicodeString DataBuf, int DataSize);
	Wmsonyvcr::TStatusSense __fastcall StatusSenseEvent(System::UnicodeString ABuffer);
	
protected:
	virtual void __fastcall GenerateEvent(System::Byte ACmd1, System::Byte ACmd2, System::Byte ACmd3, System::UnicodeString ABuffer);
	
public:
	__fastcall virtual TWMDCCSonyVCR(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMDCCSonyVCR(void);
	int __fastcall LocalDisable(void);
	int __fastcall DeviceTypeRequest(void);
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
	int __fastcall GetTCGenDataSense(System::Byte DataType);
	int __fastcall GetCurrentTimeSense(System::Byte DataType);
	int __fastcall GetInDataSense(void);
	int __fastcall GetOutDataSense(void);
	int __fastcall GetAInDataSense(void);
	int __fastcall GetAOutDataSense(void);
	int __fastcall GetStatusSense(void);
	int __fastcall GetExtendedVTRStatusSense(System::Byte Block);
	int __fastcall GetSignalControlDataSense(System::Byte VideoSet, System::Byte AudioSet);
	int __fastcall GetSupportedSignalSense(System::Byte Block);
	int __fastcall GetVideoControlDataSense(System::Byte Block, System::Byte DataNo);
	int __fastcall GetAudioControlDataSense(System::Byte Block, System::Byte DataNo);
	int __fastcall GetLocalKeyMapSense(void);
	int __fastcall GetHMDataSense(System::Byte DataType);
	int __fastcall GetRemainTimeSense(void);
	int __fastcall GetCommandSpeedSense(void);
	int __fastcall GetVariableMemorySpeedSense(void);
	int __fastcall GetEditPresetSense(System::Byte Block);
	int __fastcall GetPrerollTimeSense(void);
	int __fastcall GetTapeAutoSense(void);
	int __fastcall GetServoREFSense(void);
	int __fastcall GetTimerModeSense(void);
	int __fastcall GetPostrollTimeSense(void);
	int __fastcall GetRecordInhibitSense(void);
	int __fastcall GetDeltaTPlayPresetSense(void);
	int __fastcall GetDAInputSense(void);
	int __fastcall GetDASysEmphasisSense(void);
	int __fastcall GetDAInpEmphasisSense(void);
	int __fastcall GetDAPBEmphasisSense(void);
	int __fastcall GetExtendedDAInputSense(System::Byte Channel);
	int __fastcall GetDASamplingFreqSense(void);
	int __fastcall GetVITCBypassSense(void);
	int __fastcall GetLTCGeneratorModeSense(void);
	int __fastcall GetVITCGeneratorModeSense(void);
	int __fastcall GetRecordLTCSense(void);
	int __fastcall GetVideoInputSense(void);
	int __fastcall GetSuperImposeSense(void);
	int __fastcall GetAudioMonitorChannelSense(void);
	__property System::Word DeviceType = {read=FDeviceType, nodefault};
	__property bool DropFrame = {read=FDropFrame, nodefault};
	__property System::UnicodeString TC = {read=FTC};
	__property System::UnicodeString UB = {read=FUB};
	__property Wmsonyvcr::TStatusSense StatusSense = {read=FStatusSense};
	__property System::UnicodeString ExtendedVTRStatusData = {read=FExtendedVTRStatusData};
	__property System::UnicodeString SignalControlData = {read=FSignalControlData};
	__property System::UnicodeString SupportedSignalData = {read=FSupportedSignalData};
	__property System::UnicodeString VideoControlData = {read=FVideoControlData};
	__property System::UnicodeString AudioControlData = {read=FAudioControlData};
	__property System::UnicodeString HMData = {read=FHMData};
	__property System::UnicodeString RemainTC = {read=FRemainTC};
	__property System::Word DT = {read=FDT, nodefault};
	__property System::Byte CommandSpeedData1 = {read=FCommandSpeedData1, nodefault};
	__property System::Byte CommandSpeedData2 = {read=FCommandSpeedData2, nodefault};
	__property System::Byte VariableMemorySpeedData1 = {read=FVariableMemorySpeedData1, nodefault};
	__property System::Byte VariableMemorySpeedData2 = {read=FVariableMemorySpeedData2, nodefault};
	__property System::UnicodeString EditPresetData = {read=FEditPresetData};
	__property System::UnicodeString PrerollTC = {read=FPrerollTC};
	__property System::Byte TapeAutoData = {read=FTapeAutoData, nodefault};
	__property System::Byte ServoREFData = {read=FServoREFData, nodefault};
	__property System::Byte TimerModeData = {read=FTimerModeData, nodefault};
	__property System::UnicodeString PostrollTC = {read=FPostrollTC};
	__property System::Byte RecordInhibitData1 = {read=FRecordInhibitData1, nodefault};
	__property System::Byte RecordInhibitData2 = {read=FRecordInhibitData2, nodefault};
	__property System::Byte DeltaTPlayPresetStatus = {read=FDeltaTPlayPresetStatus, nodefault};
	__property System::Byte DeltaTPlayPresetSpeed1 = {read=FDeltaTPlayPresetSpeed1, nodefault};
	__property System::Byte DeltaTPlayPresetSpeed2 = {read=FDeltaTPlayPresetSpeed2, nodefault};
	__property System::Byte DAInputStatus = {read=FDAInputStatus, nodefault};
	__property System::Byte DASysEmphasisStatus = {read=FDASysEmphasisStatus, nodefault};
	__property System::Byte DAPBEmphasisStatus = {read=FDAPBEmphasisStatus, nodefault};
	__property System::UnicodeString ExtendedDAInputData = {read=FExtendedDAInputData};
	__property System::Byte DASamplingFreq = {read=FDASamplingFreq, nodefault};
	__property System::Byte VITCBypassData = {read=FVITCBypassData, nodefault};
	__property System::Byte LTCGeneratorModeData1 = {read=FLTCGeneratorModeData1, nodefault};
	__property System::Byte LTCGeneratorModeData2 = {read=FLTCGeneratorModeData2, nodefault};
	__property System::Byte VITCGeneratorModeData1 = {read=FVITCGeneratorModeData1, nodefault};
	__property System::Byte VITCGeneratorModeData2 = {read=FVITCGeneratorModeData2, nodefault};
	__property System::Byte RecordLTCData = {read=FRecordLTCData, nodefault};
	__property System::Byte VideoInputData1 = {read=FVideoInputData1, nodefault};
	__property System::Byte VideoInputData2 = {read=FVideoInputData2, nodefault};
	__property System::Byte SuperImposeData = {read=FSuperImposeData, nodefault};
	__property System::UnicodeString AudioMonitorChannelData = {read=FAudioMonitorChannelData};
	__property LastResult;
	__property LastErrorCode;
	__property OnAllocateChanged;
	
__published:
	__property DCCSerial;
	__property DeviceID;
	__property TOnTimeCodeChanged OnTimeCodeChanged = {read=FOnTimeCodeChanged, write=FOnTimeCodeChanged};
	__property TOnStatusChanged OnStatusChanged = {read=FOnStatusChanged, write=FOnStatusChanged};
};


//-- var, const, procedure ---------------------------------------------------
}	/* namespace Wmdccsonyvcr */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMDCCSONYVCR)
using namespace Wmdccsonyvcr;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmdccsonyvcrHPP
