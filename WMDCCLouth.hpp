// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMDCCLouth.pas' rev: 24.00 (Windows)

#ifndef WmdcclouthHPP
#define WmdcclouthHPP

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
#include <WMLouth.hpp>	// Pascal unit

//-- user supplied -----------------------------------------------------------

namespace Wmdcclouth
{
//-- type declarations -------------------------------------------------------
typedef void __fastcall (__closure *TOnTimeCodeChanged)(System::Classes::TComponent* Sender, System::UnicodeString TC);

typedef void __fastcall (__closure *TOnStatusChanged)(System::Classes::TComponent* Sender, Wmlouth::TPortStateStatus &PortStateStatus);

class DELPHICLASS TWMDCCLouth;
class PASCALIMPLEMENTATION TWMDCCLouth : public Wmdcctools::TWMDCCClient
{
	typedef Wmdcctools::TWMDCCClient inherited;
	
private:
	int FPortNumber;
	System::Classes::TStringList* FIDList;
	int FLastResponse;
	Wmlouth::TPortStateStatus FPortStateStatus;
	Wmlouth::TPortSystemStatus FPortSystemStatus;
	Wmlouth::TPortErrorStatus FPortErrorStatus;
	Wmlouth::TPortSettings FPortSettings;
	Wmlouth::TPortSupportedMediaFormats FPortSupportedMediaFormats;
	System::UnicodeString FRemainTC;
	System::UnicodeString FCurrentTC;
	bool FIDActivate;
	System::UnicodeString FActiveID;
	System::UnicodeString FStorageTimeTotal;
	System::UnicodeString FStorageTimeAvailable;
	int FNumberOfIDsStored;
	Wmlouth::TDiskStatus FDiskStatus;
	Wmlouth::TSubSystemStatus FSubSystemStatus;
	System::UnicodeString FStandardTime;
	System::Word FMinimumFreeSpacePercentage;
	System::Word FIDRemainCount;
	System::UnicodeString FDurationTC;
	Wmlouth::TIDRequest FIDRequest;
	Wmlouth::TAudioSampleRate FAudioSampleRate;
	Wmlouth::TAudioSampleMode FAudioSampleMode;
	int FSystemBitRate;
	Wmlouth::TVideoStandard FVideoStandard;
	short FVideoBitRate;
	short FAudioBitRate;
	short FHorizontalResolution;
	short FVerticalResolution;
	bool FClosedCaption;
	Wmlouth::TDecoderConfiguration FDecoderConfiguration;
	System::Word FActiveMacroListCount;
	TOnTimeCodeChanged FOnTimeCodeChanged;
	TOnStatusChanged FOnStatusChanged;
	int __fastcall TransmitCommand(System::Byte CMD1, System::Byte CMD2, System::UnicodeString DataBuf, int DataSize);
	void __fastcall OpenEvent(System::UnicodeString ABuffer);
	void __fastcall NextEvent(System::UnicodeString ABuffer);
	void __fastcall LastResponseEvent(System::UnicodeString ABuffer);
	void __fastcall PortStatusEvent(System::UnicodeString ABuffer);
	void __fastcall PositionRequestEvent(System::UnicodeString ABuffer);
	void __fastcall ActiveIDEvent(System::UnicodeString ABuffer);
	void __fastcall SystemStatusEvent(System::UnicodeString ABuffer);
	void __fastcall ListEvent(System::UnicodeString ABuffer);
	void __fastcall SizeEvent(System::UnicodeString ABuffer);
	void __fastcall IDsAddedToMainArchiveEvent(System::UnicodeString ABuffer);
	void __fastcall IDRequestEvent(System::UnicodeString ABuffer);
	void __fastcall CompressSettingsEvent(System::UnicodeString ABuffer);
	void __fastcall IDsAddedEvent(System::UnicodeString ABuffer);
	void __fastcall IDsDeletedEvent(System::UnicodeString ABuffer);
	void __fastcall DecoderSettingsEvent(System::UnicodeString ABuffer);
	void __fastcall DecoderConfigurationQueryEvent(System::UnicodeString ABuffer);
	void __fastcall ActiveMacroListEvent(System::UnicodeString ABuffer);
	
protected:
	virtual void __fastcall GenerateEvent(System::Byte ACmd1, System::Byte ACmd2, System::Byte ACmd3, System::UnicodeString ABuffer);
	
public:
	__fastcall virtual TWMDCCLouth(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMDCCLouth(void);
	int __fastcall CmdWhileBusy(void);
	int __fastcall SetProtocol(Wmlouth::TPortProtocol PortProtocol, bool Continue);
	int __fastcall ArchiveDelete(System::UnicodeString ID);
	int __fastcall DeleteProtect(System::UnicodeString ID);
	int __fastcall DeleteUnProtect(System::UnicodeString ID);
	int __fastcall Stop(void);
	int __fastcall Play(void);
	int __fastcall Rec(void);
	int __fastcall Freeze(void);
	int __fastcall Pause(void);
	int __fastcall Step(void);
	int __fastcall Continue(void);
	int __fastcall Jog(int Value);
	int __fastcall Shuttle(int Value);
	int __fastcall Unfreeze(void);
	int __fastcall EEMode(bool Value);
	int __fastcall IDRename(System::UnicodeString SourceID, System::UnicodeString TargetID);
	int __fastcall PresetStandardTime(System::Byte TCMode, System::UnicodeString TC);
	int __fastcall NewCopy(System::UnicodeString SourceID, System::UnicodeString TargetID, System::UnicodeString MarkInTC, System::UnicodeString DurationTC);
	int __fastcall SortMode(System::Byte Value);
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
	int __fastcall SelectLogicalDrive(System::Byte Value);
	int __fastcall SystemDeleteID(System::UnicodeString ID);
	int __fastcall Preset(void);
	int __fastcall SetVideoBitRate(int BitRate);
	int __fastcall SetAudioSampleRate(System::Byte SampleRate);
	int __fastcall SetAudioBitrate(System::Byte BitRate);
	int __fastcall SetAudioInLevel(System::Word Level);
	int __fastcall SetAudioOutLevel(System::Word Level);
	int __fastcall SetVideoCompParameters(int Param);
	int __fastcall SelectOutput(System::Byte Output);
	int __fastcall SelectInput(System::Byte Input);
	int __fastcall RecordMode(System::Word Mode);
	int __fastcall SetSubcarrierAdjust(short BurstPhase, short HuePhase);
	int __fastcall SetHorizentalSyncTiming(System::Word Value);
	int __fastcall SetDiskPreroll(System::Byte Frame, System::Byte Second);
	int __fastcall LouthCopy(System::UnicodeString SourceID, System::Byte SourceNode, System::Byte TargetNode);
	int __fastcall LouthDelete(System::UnicodeString ID, System::Byte Node);
	int __fastcall CopyTerminate(System::Byte TargetNode, System::UnicodeString ID);
	int __fastcall Open(int PortNumber, System::Byte LockMode);
	int __fastcall GetNext(int Count);
	int __fastcall GetLastResponse(void);
	int __fastcall GetPortStateStatus(void);
	int __fastcall GetPortSystemStatus(bool Extended = true);
	int __fastcall GetPortErrorStatus(void);
	int __fastcall GetPortSettings(void);
	int __fastcall GetPortSupportedMediaFormats(void);
	int __fastcall GetPositionRequest(Wmlouth::TPositionType PositionType);
	int __fastcall GetActiveID(void);
	int __fastcall GetStorageTimeRemaining(bool Extended = false);
	int __fastcall GetNumberOfIDsStored(bool Extended = false);
	int __fastcall GetDiskStatus(void);
	int __fastcall GetSubSystemStatus(void);
	int __fastcall GetStandardTime(void);
	int __fastcall GetMinimumFreeSpacePercentage(void);
	int __fastcall GetList(Wmlouth::TListType ListType);
	int __fastcall GetSize(System::UnicodeString ID);
	int __fastcall GetIDsAddedToMainArchive(Wmlouth::TListType ListType);
	int __fastcall GetIDRequest(System::UnicodeString ID);
	int __fastcall GetAudioSampleRateAndMode(void);
	int __fastcall GetCompressSystemBitRate(void);
	int __fastcall GetCompressVideoBitRate(void);
	int __fastcall GetCompressAudioBitRate(void);
	int __fastcall GetVideoStandardAndResolution(void);
	int __fastcall GetClosedCaption(void);
	int __fastcall GetIDsAdded(void);
	int __fastcall GetIDsDeleted(void);
	int __fastcall AbortMacro(System::Word Value);
	int __fastcall ActiveMacroList(void);
	int __fastcall CopyFileMacro(System::Word MacroNum, System::Byte Source, System::Byte Destination);
	int __fastcall GetFromArchiveMacro(System::Word MacroNum);
	int __fastcall SendArchiveMacro(System::Word MacroNum);
	int __fastcall PrepareIDToPlay(System::Word MacroNum, System::Byte PrepareFH, System::UnicodeString ID, System::UnicodeString StartTC, System::UnicodeString EndTC);
	int __fastcall CloseIDFromPlay(System::Word MacroNum, System::UnicodeString ID);
	__property int PortNumber = {read=FPortNumber, default=0};
	__property System::Classes::TStringList* IDList = {read=FIDList};
	__property int LastResponse = {read=FLastResponse, nodefault};
	__property Wmlouth::TPortStateStatus PortStateStatus = {read=FPortStateStatus};
	__property Wmlouth::TPortSystemStatus PortSystemStatus = {read=FPortSystemStatus};
	__property Wmlouth::TPortErrorStatus PortErrorStatus = {read=FPortErrorStatus};
	__property Wmlouth::TPortSettings PortSettings = {read=FPortSettings};
	__property Wmlouth::TPortSupportedMediaFormats PortSupportedMediaFormats = {read=FPortSupportedMediaFormats};
	__property System::UnicodeString RemainTC = {read=FRemainTC};
	__property System::UnicodeString CurrentTC = {read=FCurrentTC};
	__property bool IDActivate = {read=FIDActivate, nodefault};
	__property System::UnicodeString ActiveID = {read=FActiveID};
	__property System::UnicodeString StorageTimeTotal = {read=FStorageTimeTotal};
	__property System::UnicodeString StorageTimeAvailable = {read=FStorageTimeAvailable};
	__property int NumberOfIDsStored = {read=FNumberOfIDsStored, nodefault};
	__property Wmlouth::TDiskStatus DiskStatus = {read=FDiskStatus};
	__property Wmlouth::TSubSystemStatus SubSystemStatus = {read=FSubSystemStatus};
	__property System::UnicodeString StandardTime = {read=FStandardTime};
	__property System::Word MinimumFreeSpacePercentage = {read=FMinimumFreeSpacePercentage, nodefault};
	__property System::Word IDRemainCount = {read=FIDRemainCount, nodefault};
	__property System::UnicodeString DurationTC = {read=FDurationTC};
	__property Wmlouth::TIDRequest IDRequest = {read=FIDRequest};
	__property Wmlouth::TAudioSampleRate AudioSampleRate = {read=FAudioSampleRate, nodefault};
	__property Wmlouth::TAudioSampleMode AudioSampleMode = {read=FAudioSampleMode, nodefault};
	__property int SystemBitRate = {read=FSystemBitRate, nodefault};
	__property short VideoBitRate = {read=FVideoBitRate, nodefault};
	__property short AudioBitRate = {read=FAudioBitRate, nodefault};
	__property Wmlouth::TVideoStandard VideoStandard = {read=FVideoStandard, nodefault};
	__property short HorizontalResolution = {read=FHorizontalResolution, nodefault};
	__property short VerticalResolution = {read=FVerticalResolution, nodefault};
	__property bool ClosedCaption = {read=FClosedCaption, default=0};
	__property Wmlouth::TDecoderConfiguration DecoderConfiguration = {read=FDecoderConfiguration};
	__property System::Word ActiveMacroListCount = {read=FActiveMacroListCount, nodefault};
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
}	/* namespace Wmdcclouth */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMDCCLOUTH)
using namespace Wmdcclouth;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmdcclouthHPP
