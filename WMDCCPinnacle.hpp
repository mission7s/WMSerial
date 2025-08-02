// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMDCCPinnacle.pas' rev: 24.00 (Windows)

#ifndef WmdccpinnacleHPP
#define WmdccpinnacleHPP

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
#include <WMPinnacle.hpp>	// Pascal unit

//-- user supplied -----------------------------------------------------------

namespace Wmdccpinnacle
{
//-- type declarations -------------------------------------------------------
typedef void __fastcall (__closure *TOnTimeCodeChanged)(System::Classes::TComponent* Sender, System::UnicodeString TC);

typedef void __fastcall (__closure *TOnStatusChanged)(System::Classes::TComponent* Sender, Wmpinnacle::TPortStateStatus &PortStateStatus);

class DELPHICLASS TWMDCCPinnacle;
class PASCALIMPLEMENTATION TWMDCCPinnacle : public Wmdcctools::TWMDCCClient
{
	typedef Wmdcctools::TWMDCCClient inherited;
	
private:
	System::UnicodeString FDeviceTypeName;
	int FPortNumber;
	System::Classes::TStringList* FIDList;
	Wmpinnacle::TPortStateStatus FPortStateStatus;
	Wmpinnacle::TPortSystemStatus FPortSystemStatus;
	Wmpinnacle::TPortErrorStatus FPortErrorStatus;
	Wmpinnacle::TPortSettings FPortSettings;
	Wmpinnacle::TPortSupportedMediaFormats FPortSupportedMediaFormats;
	System::UnicodeString FRemainTC;
	System::UnicodeString FCurrentTC;
	bool FIDActivate;
	System::UnicodeString FActiveID;
	System::UnicodeString FStorageTimeTotal;
	System::UnicodeString FStorageTimeAvailable;
	int FNumberOfIDsStored;
	Wmpinnacle::TDiskStatus FDiskStatus;
	Wmpinnacle::TSubSystemStatus FSubSystemStatus;
	System::UnicodeString FStandardTime;
	System::Word FMinimumFreeSpacePercentage;
	System::Word FIDRemainCount;
	System::UnicodeString FDurationTC;
	Wmpinnacle::TIDRequest FIDRequest;
	Wmpinnacle::TAudioSampleRate FAudioSampleRate;
	Wmpinnacle::TAudioSampleMode FAudioSampleMode;
	int FSystemBitRate;
	short FVideoBitRate;
	short FAudioBitRate;
	Wmpinnacle::TVideoStandard FVideoStandard;
	short FHorizontalResolution;
	short FVerticalResolution;
	bool FClosedCaption;
	System::UnicodeString FSoftwareRevision;
	Wmpinnacle::TDecoderConfiguration FDecoderConfiguration;
	int FAudioFormat;
	int FAudioValue;
	System::UnicodeString FUserInfoValue;
	System::Word FUserInfoRemainCount;
	System::UnicodeString FUserInfoKeyWord;
	bool FEmbeddedAudio;
	Wmpinnacle::TVideoAttributes FVideoAttributes;
	int FEncodeRates;
	System::UnicodeString FStartTC;
	int FIDAudioFormat1;
	int FIDAudioFormat2;
	int FIDAudioFormat3;
	int FIDAudioValue1;
	int FIDAudioValue2;
	int FIDAudioValue3;
	int FCurrentByteCount;
	int FFinalByteCount;
	System::Byte FParameter;
	System::UnicodeString FParameterLimit;
	bool FParameterSupported;
	bool FEncoderAutoStop;
	bool FDropFrame;
	Wmpinnacle::TAudioQueMode FAudioQueMode;
	bool FAudioQueContinued;
	bool FGenLockMode;
	short FBurstPhase;
	short FHuePhase;
	int FHorizontalSyncTiming;
	int FVerticalLine;
	int FVerticalField;
	int FDiskTotal;
	int FDiskAvailable;
	Wmpinnacle::TPortProtocol FPortProtocol;
	int FAudioLevel;
	TOnTimeCodeChanged FOnTimeCodeChanged;
	TOnStatusChanged FOnStatusChanged;
	int __fastcall TransmitCommand(System::Byte CMD1, System::Byte CMD2, System::UnicodeString DataBuf, int DataSize);
	void __fastcall DeviceTypeNameEvent(System::UnicodeString ABuffer);
	void __fastcall OpenEvent(System::UnicodeString ABuffer);
	void __fastcall NextEvent(System::UnicodeString ABuffer);
	void __fastcall PortStatusEvent(System::UnicodeString ABuffer);
	void __fastcall PositionRequestEvent(System::UnicodeString ABuffer);
	void __fastcall ActiveIDEvent(System::UnicodeString ABuffer);
	void __fastcall DeviceTypeEvent(System::UnicodeString ABuffer);
	void __fastcall SystemStatusEvent(System::UnicodeString ABuffer);
	void __fastcall ListEvent(System::UnicodeString ABuffer);
	void __fastcall SizeEvent(System::UnicodeString ABuffer);
	void __fastcall IDsAddedToMainArchiveEvent(System::UnicodeString ABuffer);
	void __fastcall IDRequestEvent(System::UnicodeString ABuffer);
	void __fastcall CompressSettingsEvent(System::UnicodeString ABuffer);
	void __fastcall IDsAddedEvent(System::UnicodeString ABuffer);
	void __fastcall IDsDeletedEvent(System::UnicodeString ABuffer);
	void __fastcall DecoderSettingsEvent(System::UnicodeString ABuffer);
	void __fastcall SoftwareRevisionQueryEvent(System::UnicodeString ABuffer);
	void __fastcall DecoderConfigurationQueryEvent(System::UnicodeString ABuffer);
	void __fastcall AudioFormatQueryEvent(System::UnicodeString ABuffer);
	void __fastcall UserInfoQueryEvent(System::UnicodeString ABuffer);
	void __fastcall UserInfoListEvent(System::UnicodeString ABuffer);
	void __fastcall EmbeddedAudioQueryEvent(System::UnicodeString ABuffer);
	void __fastcall IDQueryEvent(System::UnicodeString ABuffer);
	void __fastcall IDInfoQueryEvent(System::UnicodeString ABuffer);
	void __fastcall IDByteCountEvent(System::UnicodeString ABuffer);
	void __fastcall MediaParametersQueryEvent(System::UnicodeString ABuffer);
	void __fastcall ParameterLimitsEvent(System::UnicodeString ABuffer);
	void __fastcall ParametersSupportedEvent(System::UnicodeString ABuffer);
	void __fastcall EncoderAutoStopQueryEvent(System::UnicodeString ABuffer);
	void __fastcall DropFrameQueryEvent(System::UnicodeString ABuffer);
	void __fastcall AudioQueQueryEvent(System::UnicodeString ABuffer);
	void __fastcall VideoStandardQueryEvent(System::UnicodeString ABuffer);
	void __fastcall GenLockModeQueryEvent(System::UnicodeString ABuffer);
	void __fastcall SubcarrierAdjustQueryEvent(System::UnicodeString ABuffer);
	void __fastcall HorizontalSyncTimingQueryEvent(System::UnicodeString ABuffer);
	void __fastcall VerticalLineInfoQueryEvent(System::UnicodeString ABuffer);
	void __fastcall DiskStorageSizeEvent(System::UnicodeString ABuffer);
	void __fastcall ProtocolQueryEvent(System::UnicodeString ABuffer);
	void __fastcall AudioLevelEvent(System::UnicodeString ABuffer);
	
protected:
	virtual void __fastcall GenerateEvent(System::Byte ACmd1, System::Byte ACmd2, System::Byte ACmd3, System::UnicodeString ABuffer);
	
public:
	__fastcall virtual TWMDCCPinnacle(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMDCCPinnacle(void);
	int __fastcall CmdWhileBusy(void);
	int __fastcall SetProtocol(Wmpinnacle::TPortProtocol PortProtocol, bool Continue);
	int __fastcall GetDeviceTypeName(void);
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
	int __fastcall SetVideoStandard(Wmpinnacle::TVideoStandard Value);
	int __fastcall SetVerticalLineInfo(int Nbr, int Line, int Field);
	int __fastcall SetGPI(bool Value);
	int __fastcall SetSubcarrierAdjust(short BurstPhase, short HuePhase);
	int __fastcall SetHorizontalSyncTiming(int Value);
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
	int __fastcall GetNext(int Count);
	int __fastcall GetPortStateStatus(void);
	int __fastcall GetPortSystemStatus(bool Extended = true);
	int __fastcall GetPortErrorStatus(void);
	int __fastcall GetPortSettings(void);
	int __fastcall GetPortSupportedMediaFormats(void);
	int __fastcall GetPositionRequest(Wmpinnacle::TPositionType PositionType);
	int __fastcall GetActiveID(void);
	int __fastcall GetDeviceType(void);
	int __fastcall GetStorageTimeRemaining(bool Extended = false);
	int __fastcall GetNumberOfIDsStored(bool Extended = false);
	int __fastcall GetDiskStatus(void);
	int __fastcall GetSubSystemStatus(void);
	int __fastcall GetStandardTime(void);
	int __fastcall GetMinimumFreeSpacePercentage(void);
	int __fastcall GetList(Wmpinnacle::TListType ListType);
	int __fastcall GetSize(System::UnicodeString ID);
	int __fastcall GetIDsAddedToMainArchive(Wmpinnacle::TListType ListType);
	int __fastcall GetIDRequest(System::UnicodeString ID);
	int __fastcall GetAudioSampleRateAndMode(void);
	int __fastcall GetCompressSystemBitRate(void);
	int __fastcall GetCompressVideoBitRate(void);
	int __fastcall GetCompressAudioBitRate(void);
	int __fastcall GetVideoStandardAndResolution(void);
	int __fastcall GetClosedCaption(void);
	int __fastcall GetIDsAdded(void);
	int __fastcall GetIDsDeleted(void);
	int __fastcall GetDecoderVideoStandard(void);
	int __fastcall GetSoftwareRevisionQuery(void);
	int __fastcall GetDecoderConfigurationQuery(void);
	int __fastcall GetAudioFormatQuery(System::Byte PairID);
	int __fastcall GetUserInfoQuery(System::UnicodeString Keyword);
	int __fastcall GetUserInfoList(System::UnicodeString Keyword);
	int __fastcall GetEmbededdAudoioQuery(void);
	int __fastcall GetIDQuery(System::UnicodeString ID);
	int __fastcall GetIDInfoVideoAttributes(System::UnicodeString ID);
	int __fastcall GetIDInfoEncodeRates(System::UnicodeString ID);
	int __fastcall GetIDInfoTimeCode(System::UnicodeString ID);
	int __fastcall GetIDInfoAudio(System::UnicodeString ID);
	int __fastcall GetIDByteCount(System::UnicodeString ID);
	int __fastcall GetMediaParametersQuery(System::Byte Cmd);
	int __fastcall GetParameterLimits(System::Byte Cmd, System::Byte Parameter);
	int __fastcall GetParametersSupported(System::Byte Cmd, System::Byte Parameter, System::Byte OptParam);
	int __fastcall GetEncoderAutoStopQuery(void);
	int __fastcall GetDropFrameQuery(void);
	int __fastcall GetAudioQueQuery(void);
	int __fastcall GetVideoStandardQuery(void);
	int __fastcall GetGenLockModeQuery(void);
	int __fastcall GetSubcarrierAdjustQuery(void);
	int __fastcall GetHorizontalSyncTimingQuery(void);
	int __fastcall GetVerticalLineInfoQuery(int Nbr);
	int __fastcall GetDiskStorageSize(void);
	int __fastcall GetProtocolQuery(void);
	int __fastcall GetAudioLevel(int Level);
	__property System::UnicodeString DeviceTypeName = {read=FDeviceTypeName};
	__property int PortNumber = {read=FPortNumber, default=0};
	__property System::Classes::TStringList* IDList = {read=FIDList};
	__property Wmpinnacle::TPortStateStatus PortStateStatus = {read=FPortStateStatus};
	__property Wmpinnacle::TPortSystemStatus PortSystemStatus = {read=FPortSystemStatus};
	__property Wmpinnacle::TPortErrorStatus PortErrorStatus = {read=FPortErrorStatus};
	__property Wmpinnacle::TPortSettings PortSettings = {read=FPortSettings};
	__property Wmpinnacle::TPortSupportedMediaFormats PortSupportedMediaFormats = {read=FPortSupportedMediaFormats};
	__property System::UnicodeString RemainTC = {read=FRemainTC};
	__property System::UnicodeString CurrentTC = {read=FCurrentTC};
	__property bool IDActivate = {read=FIDActivate, nodefault};
	__property System::UnicodeString ActiveID = {read=FActiveID};
	__property System::UnicodeString StorageTimeTotal = {read=FStorageTimeTotal};
	__property System::UnicodeString StorageTimeAvailable = {read=FStorageTimeAvailable};
	__property int NumberOfIDsStored = {read=FNumberOfIDsStored, nodefault};
	__property Wmpinnacle::TDiskStatus DiskStatus = {read=FDiskStatus};
	__property Wmpinnacle::TSubSystemStatus SubSystemStatus = {read=FSubSystemStatus};
	__property System::UnicodeString StandardTime = {read=FStandardTime};
	__property System::Word MinimumFreeSpacePercentage = {read=FMinimumFreeSpacePercentage, nodefault};
	__property System::Word IDRemainCount = {read=FIDRemainCount, nodefault};
	__property System::UnicodeString DurationTC = {read=FDurationTC};
	__property Wmpinnacle::TIDRequest IDRequest = {read=FIDRequest};
	__property Wmpinnacle::TAudioSampleRate AudioSampleRate = {read=FAudioSampleRate, nodefault};
	__property Wmpinnacle::TAudioSampleMode AudioSampleMode = {read=FAudioSampleMode, nodefault};
	__property int SystemBitRate = {read=FSystemBitRate, nodefault};
	__property short VideoBitRate = {read=FVideoBitRate, nodefault};
	__property short AudioBitRate = {read=FAudioBitRate, nodefault};
	__property Wmpinnacle::TVideoStandard VideoStandard = {read=FVideoStandard, nodefault};
	__property short HorizontalResolution = {read=FHorizontalResolution, nodefault};
	__property short VerticalResolution = {read=FVerticalResolution, nodefault};
	__property bool ClosedCaption = {read=FClosedCaption, default=0};
	__property System::UnicodeString SoftwareRevision = {read=FSoftwareRevision};
	__property Wmpinnacle::TDecoderConfiguration DecoderConfiguration = {read=FDecoderConfiguration};
	__property int AudioFormat = {read=FAudioFormat, nodefault};
	__property int AudioValue = {read=FAudioValue, nodefault};
	__property System::UnicodeString UserInfoValue = {read=FUserInfoValue};
	__property System::Word UserInfoRemainCount = {read=FUserInfoRemainCount, nodefault};
	__property System::UnicodeString UserInfoKeyWord = {read=FUserInfoKeyWord};
	__property bool EmbeddedAudio = {read=FEmbeddedAudio, nodefault};
	__property Wmpinnacle::TVideoAttributes VideoAttributes = {read=FVideoAttributes};
	__property int EncodeRates = {read=FEncodeRates, nodefault};
	__property System::UnicodeString StartTC = {read=FStartTC};
	__property int IDAudioFormat1 = {read=FIDAudioFormat1, nodefault};
	__property int IDAudioFormat2 = {read=FIDAudioFormat2, nodefault};
	__property int IDAudioFormat3 = {read=FIDAudioFormat3, nodefault};
	__property int IDAudioValue1 = {read=FIDAudioValue1, nodefault};
	__property int IDAudioValue2 = {read=FIDAudioValue2, nodefault};
	__property int IDAudioValue3 = {read=FIDAudioValue3, nodefault};
	__property int CurrentByteCount = {read=FCurrentByteCount, nodefault};
	__property int FinalByteCount = {read=FFinalByteCount, nodefault};
	__property System::Byte Parameter = {read=FParameter, nodefault};
	__property System::UnicodeString ParameterLimit = {read=FParameterLimit};
	__property bool ParameterSupported = {read=FParameterSupported, default=0};
	__property bool EncoderAutoStop = {read=FEncoderAutoStop, default=0};
	__property bool DropFrame = {read=FDropFrame, nodefault};
	__property Wmpinnacle::TAudioQueMode AudioQueMode = {read=FAudioQueMode, nodefault};
	__property bool AudioQueContinued = {read=FAudioQueContinued, nodefault};
	__property bool GenLockMode = {read=FGenLockMode, nodefault};
	__property short BurstPhase = {read=FBurstPhase, nodefault};
	__property short HuePhase = {read=FHuePhase, nodefault};
	__property int HorizontalSyncTiming = {read=FHorizontalSyncTiming, nodefault};
	__property int VerticalLine = {read=FVerticalLine, nodefault};
	__property int VerticalField = {read=FVerticalField, nodefault};
	__property int DiskTotal = {read=FDiskTotal, nodefault};
	__property int DiskAvailable = {read=FDiskAvailable, nodefault};
	__property Wmpinnacle::TPortProtocol PortProtocol = {read=FPortProtocol, nodefault};
	__property int AudioLevel = {read=FAudioLevel, nodefault};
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
}	/* namespace Wmdccpinnacle */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMDCCPINNACLE)
using namespace Wmdccpinnacle;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmdccpinnacleHPP
