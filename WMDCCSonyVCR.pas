unit WMDCCSonyVCR;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, SyncObjs,
  WMSerial, WMDCCTools, WMSonyVCR;

type
  TOnTimeCodeChanged = procedure(Sender: TComponent; DropFrame: Boolean; TC, UB: String) of object;
  TOnStatusChanged = procedure(Sender: TComponent; StatusSense: TStatusSense) of object;

  TWMDCCSonyVCR = class(TWMDCCClient)
  private
    { Private declarations }
    FDeviceType: Word;

    FDropFrame: Boolean;
    FTC: String;
    FUB: String;
    FStatusSense: TStatusSense;
    FExtendedVTRStatusData: String;
    FSignalControlData: String;
    FSupportedSignalData: String;
    FVideoControlData: String;
    FAudioControlData: String;
    FHMData: String;
    FRemainTC: String;
    FDT: Word;
    FCommandSpeedData1: Byte;
    FCommandSpeedData2: Byte;
    FVariableMemorySpeedData1: Byte;
    FVariableMemorySpeedData2: Byte;
    FEditPresetData: String;
    FPrerollTC: String;
    FTapeAutoData: Byte;
    FServoREFData: Byte;
    FTimerModeData: Byte;
    FPostrollTC: String;
    FRecordInhibitData1: Byte;
    FRecordInhibitData2: Byte;
    FDeltaTPlayPresetStatus: Byte;
    FDeltaTPlayPresetSpeed1: Byte;
    FDeltaTPlayPresetSpeed2: Byte;
    FDAInputStatus: Byte;
    FDASysEmphasisStatus: Byte;
    FDAInpEmphasisStatus: Byte;
    FDAPBEmphasisStatus: Byte;
    FExtendedDAInputData: String;
    FDASamplingFreq: Byte;
    FVITCBypassData: Byte;
    FLTCGeneratorModeData1: Byte;
    FLTCGeneratorModeData2: Byte;
    FVITCGeneratorModeData1: Byte;
    FVITCGeneratorModeData2: Byte;
    FRecordLTCData: Byte;
    FVideoInputData1: Byte;
    FVideoInputData2: Byte;
    FSuperImposeData: Byte;
    FAudioMonitorChannelData: String;

    FOnTimeCodeChanged: TOnTimeCodeChanged;
    FOnStatusChanged: TOnStatusChanged;

    function TransmitCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;

    function StatusSenseEvent(ABuffer: AnsiString): TStatusSense;
  protected
    procedure GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: AnsiString); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    // System Control
    function LocalDisable: Integer;
    function DeviceTypeRequest: Integer;
    function LocalEnable: Integer;

    // Transport Control
    function Stop: Integer;
    function Play: Integer;
    function Rec: Integer;
    function StandByOFF: Integer;
    function StandByON: Integer;
    function DMCStart: Integer;
    function Eject: Integer;
    function FastFWD: Integer;
    function Rewind: Integer;
    function JogFWD(Data1: Byte; Data2: Byte = 0): Integer;
    function VarFWD(Data1: Byte; Data2: Byte = 0): Integer;
    function ShuttleFWD(Data1: Byte; Data2: Byte = 0): Integer;
    function JogREV(Data1: Byte; Data2: Byte = 0): Integer;
    function VarREV(Data1: Byte; Data2: Byte = 0): Integer;
    function ShuttleREV(Data1: Byte; Data2: Byte = 0): Integer;
    function Preroll: Integer;
    function CueUpwithData(TC: String): Integer;
    function SyncPlay: Integer;
    function ProgramPlayPlus(Data: Byte): Integer;
    function ProgramPlayMinus(Data: Byte): Integer;
    function DMCPreroll: Integer;
    function Preview: Integer;
    function Review: Integer;
    function AutoEdit: Integer;
    function DMCRun: Integer;
    function DMCPreview: Integer;
    function TensionRelease: Integer;
    function AntiCLogTimerDisable: Integer;
    function AntiCLogTimerEnable: Integer;
    function DMCSetFWD(Data1: Byte; Data2: Byte = 0): Integer;
    function DMCSetREV(Data1: Byte; Data2: Byte = 0): Integer;
    function FullEEOff: Integer;
    function FullEEOn: Integer;
    function SelectEEOn: Integer;
    function EditOff: Integer;
    function EditOn: Integer;
    function FreezeOff: Integer;
    function FreezeOn: Integer;

    // Preset & Select Control
    function Timer1Preset(TC: String; DropFrame: Boolean = False): Integer;
    function TimeCodePreset(TC: String; ColorFraming: Boolean; DropFrame: Boolean = False): Integer;
    function UsersBitPreset(UB: String): Integer;
    function UsersBitWithFlagPreset(UB: String; Flag: Byte): Integer;
    function Timer1Reset: Integer;
    function InEntry: Integer;
    function OutEntry: Integer;
    function AInEntry: Integer;
    function AOutEntry: Integer;
    function InDataPreset(TC: String): Integer;
    function OutDataPreset(TC: String): Integer;
    function AInDataPreset(TC : String): Integer;
    function AOutDataPreset(TC : String): Integer;
    function InShiftPlus: Integer;
    function InShiftMinus: Integer;
    function OutShiftPlus: Integer;
    function OutShiftMinus: Integer;
    function AInShiftPlus: Integer;
    function AInShiftMinus: Integer;
    function AOutShiftPlus: Integer;
    function AOutShiftMinus: Integer;
    function InReset: Integer;
    function OutReset: Integer;
    function AInReset: Integer;
    function AOutReset: Integer;
    function InRecall: Integer;
    function OutRecall: Integer;
    function AInRecall: Integer;
    function AOutRecall: Integer;
    function LostLockReset: Integer;
    function EditPreset(Data1, Data2: Byte): Integer; // 추가 분석 필요
    function PrerollTimePreset(TC: String): Integer;
    function TapeAutoSelect(Data: Byte): Integer;
    function ServoReferenceSelect(Data: Byte): Integer;
    function HeadSelect(Data: Byte): Integer;
    function ColorFrameSelect(Data: Byte): Integer;
    function TimerModeSelect(Data: Byte): Integer;
    function InputCheck(Data: Byte): Integer;
    function PBFieldFrameSel(Data: Byte): Integer;
    function EditFieldSelect(Data: Byte): Integer;
    function FreezeModeSelect(Data: Byte): Integer;
    function PostRollTime(TC: String): Integer;
    function PreReadModeSelect(Data: Byte): Integer;
    function RecINHPreset(Data: Byte): Integer;
    function DeltaTPlayPreset(FeedPlay: Boolean; Data2: Byte; Data3: Byte = 0): Integer;
    function AutoModeOff: Integer;
    function AutoModeOn: Integer;
    function AudioSplitOff: Integer;
    function AudioSplitOn: Integer;
    function VarMemOff: Integer;
    function VarMemOn: Integer;
    function VideoReferenceDisableOff: Integer;
    function VideoReferenceDisableOn: Integer;
    function DAInputSelect(Data1, Data2: Byte): Integer; // 추가 분석 필요
    function DASysEmphasisPreset(Data1, Data2: Byte): Integer; // 추가 분석 필요
    function ExtendedDAInputSelect(Data1, Data2: Byte): Integer; // 추가 분석 필요
    function VITCByPass(Data: Byte): Integer;
    function LTCGeneratorModeSelect(Data1, Data2: Byte): Integer;
    function RecordLTCSelect(Data: Byte): Integer;
    function VideoInputSelect(Data: Word): Integer;
    function OutputVideoLevel(Flag: Boolean; Data: Word): Integer;
    function OutputSetupLevel(Flag: Boolean; Data: Byte = 0): Integer;
    function OutputChromaLevel(Flag: Boolean; Data: Word = 0): Integer;
    function ExtendedOutputVideoLevelControl(DataType: Byte; Data23, Data45, Data67: Word): Integer;
    function OutputHPhase(Flag: Boolean; Data: Byte = 0): Integer;
    function OutputSCPhase(Flag: Boolean; Data: Word = 0): Integer;
    function OutputVideoHue(Flag: Boolean; Data: Byte = 0): Integer;
    function OutputSystemPhase(Data: Integer): Integer;
    function SuperImpose(Data: Byte): Integer;
    function VideoControlDataSet: Integer; // 추가 분석 필요
    function AudioInputLevel(DataType: Byte; DA1, DA2, DA3, DA4: Word): Integer;
    function AudioOutputLevel(DataType: Byte; DA1, DA2, DA3, DA4: Word): Integer;
    function ExtendedAudioInputLevel(AuxAudioChannel, MainAudioChannel: Byte; Data: Integer): Integer;
    function ExtendedAudioOutputLevel(AuxAudioChannel, MainAudioChannel: Byte; Data: Integer): Integer;
    function AudioOutputPhase(DataType, Data: Integer): Integer;
    function CrossFadeTimePreset(DataType: Byte; Data23, Data45, Data67, Data89: Word): Integer;
    function AudioMonitorChannelSelect(AuxAudioLeftChannel, AuxAudioRightChannel, MainAudioLeftChannel, MainAudioRightChannel: Byte): Integer;
    function AudioControlDataSet: Integer;//?
    function LocalKeyMapControl(TTP: Boolean; Data2, Data3: Byte): Integer;
    function StillOffTime(Minute, Second: Word): Integer;
    function StandByOffTime(Minute, Second: Word): Integer;

    // Sense Request Control
    function GetTCGenDataSense(DataType: Byte): Integer;
    function GetCurrentTimeSense(DataType: Byte): Integer;
    function GetInDataSense: Integer;
    function GetOutDataSense: Integer;
    function GetAInDataSense: Integer;
    function GetAOutDataSense: Integer;
    function GetStatusSense: Integer;
//    function ExtendedServoStatus(var TapeSpeed: Integer; var TapeDirection: TTapeDirection): Integer;
//    function ExtendedErrorStatus(var ErrorLevel: Byte; var DataErrorLevel: Byte): Integer;
    function GetExtendedVTRStatusSense(Block: Byte): Integer;
    function GetSignalControlDataSense(VideoSet: Byte; AudioSet: Byte): Integer;
    function GetSupportedSignalSense(Block: Byte): Integer;
    function GetVideoControlDataSense(Block: Byte; DataNo: Byte): Integer;
    function GetAudioControlDataSense(Block: Byte; DataNo: Byte): Integer;
    function GetLocalKeyMapSense: Integer; // 추가 분석 필요
    function GetHMDataSense(DataType: Byte): Integer;
    function GetRemainTimeSense: Integer;
    function GetCommandSpeedSense: Integer;
    function GetVariableMemorySpeedSense: Integer;
    function GetEditPresetSense(Block: Byte): Integer;
    function GetPrerollTimeSense: Integer;
    function GetTapeAutoSense: Integer;
    function GetServoREFSense: Integer;
    function GetTimerModeSense: Integer;
    function GetPostrollTimeSense: Integer;
    function GetRecordInhibitSense: Integer;
    function GetDeltaTPlayPresetSense: Integer;
    function GetDAInputSense: Integer;
    function GetDASysEmphasisSense: Integer;
    function GetDAInpEmphasisSense: Integer;
    function GetDAPBEmphasisSense: Integer;
    function GetExtendedDAInputSense(Channel: Byte): Integer;
    function GetDASamplingFreqSense: Integer;
    function GetVITCBypassSense: Integer;
    function GetLTCGeneratorModeSense: Integer;
    function GetVITCGeneratorModeSense: Integer;
    function GetRecordLTCSense: Integer;
    function GetVideoInputSense: Integer;
    function GetSuperImposeSense: Integer;
    function GetAudioMonitorChannelSense: Integer;

    property DeviceType: Word read FDeviceType;
    property DropFrame: Boolean read FDropFrame;
    property TC: String read FTC;
    property UB: String read FUB;
    property StatusSense: TStatusSense read FStatusSense;
    property ExtendedVTRStatusData: String read FExtendedVTRStatusData;
    property SignalControlData: String read FSignalControlData;
    property SupportedSignalData: String read FSupportedSignalData;
    property VideoControlData: String read FVideoControlData;
    property AudioControlData: String read FAudioControlData;
    property HMData: String read FHMData;
    property RemainTC: String read FRemainTC;
    property DT: Word read FDT;
    property CommandSpeedData1: Byte read FCommandSpeedData1;
    property CommandSpeedData2: Byte read FCommandSpeedData2;
    property VariableMemorySpeedData1: Byte read FVariableMemorySpeedData1;
    property VariableMemorySpeedData2: Byte read FVariableMemorySpeedData2;
    property EditPresetData: String read FEditPresetData;
    property PrerollTC: String read FPrerollTC;
    property TapeAutoData: Byte read FTapeAutoData;
    property ServoREFData: Byte read FServoREFData;
    property TimerModeData: Byte read FTimerModeData;
    property PostrollTC: String read FPostrollTC;
    property RecordInhibitData1: Byte read FRecordInhibitData1;
    property RecordInhibitData2: Byte read FRecordInhibitData2;
    property DeltaTPlayPresetStatus: Byte read FDeltaTPlayPresetStatus;
    property DeltaTPlayPresetSpeed1: Byte read FDeltaTPlayPresetSpeed1;
    property DeltaTPlayPresetSpeed2: Byte read FDeltaTPlayPresetSpeed2;
    property DAInputStatus: Byte read FDAInputStatus;
    property DASysEmphasisStatus: Byte read FDASysEmphasisStatus;
    property DAPBEmphasisStatus: Byte read FDAPBEmphasisStatus;
    property ExtendedDAInputData: String read FExtendedDAInputData;
    property DASamplingFreq: Byte read FDASamplingFreq;
    property VITCBypassData: Byte read FVITCBypassData;
    property LTCGeneratorModeData1: Byte read FLTCGeneratorModeData1;
    property LTCGeneratorModeData2: Byte read FLTCGeneratorModeData2;
    property VITCGeneratorModeData1: Byte read FVITCGeneratorModeData1;
    property VITCGeneratorModeData2: Byte read FVITCGeneratorModeData2;
    property RecordLTCData: Byte read FRecordLTCData;
    property VideoInputData1: Byte read FVideoInputData1;
    property VideoInputData2: Byte read FVideoInputData2;
    property SuperImposeData: Byte read FSuperImposeData;
    property AudioMonitorChannelData: String read FAudioMonitorChannelData;

    property LastResult;
    property LastErrorCode;

    property OnAllocateChanged;
  published
    { Published declarations }
    property DCCSerial;
    property DeviceID;

    property OnTimeCodeChanged: TOnTimeCodeChanged read FOnTimeCodeChanged write FOnTimeCodeChanged;
    property OnStatusChanged: TOnStatusChanged read FOnStatusChanged write FOnStatusChanged;
  end;

implementation

{ TWMDCCSonyVCR }

constructor TWMDCCSonyVCR.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
end;

destructor TWMDCCSonyVCR.Destroy;
begin
  inherited Destroy;
end;

function TWMDCCSonyVCR.TransmitCommand(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;

  if DCCSerial <> nil then
  begin
    Buffer := AnsiChar(FDeviceID) + DataBuf;
    Result := DCCSerial.TransmitCommand($60, Cmd1, Cmd2, Buffer, Length(Buffer));
  end;  
  FLastResult := Result;
end;

procedure TWMDCCSonyVCR.GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: AnsiString);
var
  DataSize: Integer;
  SaveDropFrame: Boolean;
  SaveTC, SaveUB: String;
  SaveStatusSense: TStatusSense;
begin
  inherited;

  if ABuffer = '' then exit;

  // VCR Event
  if (ACmd1 = $00) and (ACmd2 = $60) then
  begin
    case ACmd3 of
      $01:  // Time Code Changed
        begin
//          TC := PAnsiCharToTC(@ABuffer[1], DropFrame);
//          UB := PAnsiCharToUB(@ABuffer[5]);
          SaveTC := FTC;
          SaveUB := FUB;
          SaveDropFrame := FDropFrame;
          FTC := PAnsiCharToTC(@ABuffer[1], FDropFrame);
          FUB := PAnsiCharToUB(@ABuffer[5]);

          if Assigned(FOnTimeCodeChanged) then
            if (SaveTC <> FTC) or
               (SaveUB <> FUB) or
               (SaveDropFrame <> FDropFrame) then
              FOnTimeCodeChanged(Self, FDropFrame, FTC, FUB);
        end;
      $02:  // Status Sense Changed
        begin
//          StatusSense := StatusSenseEvent(ABuffer);
          SaveStatusSense := FStatusSense;
          FStatusSense := StatusSenseEvent(ABuffer);
          if Assigned(FOnStatusChanged) then
            // Data 0
            if (SaveStatusSense.Local <> FStatusSense.Local) or
               (SaveStatusSense.HeadError <> FStatusSense.HeadError) or
               (SaveStatusSense.TapeTrouble <> FStatusSense.TapeTrouble) or
               (SaveStatusSense.RefVdMissing <> FStatusSense.RefVdMissing) or
               (SaveStatusSense.CassetteOut <> FStatusSense.CassetteOut) or
            // Data 1
               (SaveStatusSense.Play <> FStatusSense.Play) or
               (SaveStatusSense.Rec <> FStatusSense.Rec) or
               (SaveStatusSense.FastFoward <> FStatusSense.FastFoward) or
               (SaveStatusSense.Rewind <> FStatusSense.Rewind) or
               (SaveStatusSense.Eject <> FStatusSense.Eject) or
               (SaveStatusSense.Stop <> FStatusSense.Stop) or
               (SaveStatusSense.TensionRelease <> FStatusSense.TensionRelease) or
               (SaveStatusSense.StandBy <> FStatusSense.StandBy) or

            // Data 2
               (SaveStatusSense.CueUpComplete <> FStatusSense.CueUpComplete) or
               (SaveStatusSense.Still <> FStatusSense.Still) or
               (SaveStatusSense.TapeDirection <> FStatusSense.TapeDirection) or
               (SaveStatusSense.VarMode <> FStatusSense.VarMode) or
               (SaveStatusSense.Jog <> FStatusSense.Jog) or
               (SaveStatusSense.Shuttle <> FStatusSense.Shuttle) or
               (SaveStatusSense.TsoMode <> FStatusSense.TsoMode) or
               (SaveStatusSense.ServoLock <> FStatusSense.ServoLock) or

            // Data 3
               (SaveStatusSense.InMode <> FStatusSense.InMode) or
               (SaveStatusSense.OutMode <> FStatusSense.OutMode) or
               (SaveStatusSense.AudioIn <> FStatusSense.AudioIn) or
               (SaveStatusSense.AudioOut <> FStatusSense.AudioOut) or
               (SaveStatusSense.CFMode <> FStatusSense.CFMode) or
               (SaveStatusSense.FreezeOn <> FStatusSense.FreezeOn) or
               (SaveStatusSense.AutoMode <> FStatusSense.AutoMode) or

            // Data 4
               (SaveStatusSense.PrerollOrCueUp <> FStatusSense.PrerollOrCueUp) or
               (SaveStatusSense.Preview <> FStatusSense.Preview) or
               (SaveStatusSense.AutoEdit <> FStatusSense.AutoEdit) or
               (SaveStatusSense.Review <> FStatusSense.Review) or
               (SaveStatusSense.Edit <> FStatusSense.Edit) or
               (SaveStatusSense.FullEEOn <> FStatusSense.FullEEOn) or
               (SaveStatusSense.SelectEEOn <> FStatusSense.SelectEEOn) or
            // Data 5
               (SaveStatusSense.A1Cue <> FStatusSense.A1Cue) or
               (SaveStatusSense.A2Cue <> FStatusSense.A2Cue) or
               (SaveStatusSense.TimeCodeLTC <> FStatusSense.TimeCodeLTC) or
               (SaveStatusSense.Video <> FStatusSense.Video) or
               (SaveStatusSense.Assemble <> FStatusSense.Assemble) or
               (SaveStatusSense.Insert <> FStatusSense.Insert) or
            // Data 6
               (SaveStatusSense.LampREV <> FStatusSense.LampREV) or
               (SaveStatusSense.LampFWD <> FStatusSense.LampFWD) or
               (SaveStatusSense.LampStill <> FStatusSense.LampStill) or
            // Data 7
               (SaveStatusSense.InOutStatus <> FStatusSense.InOutStatus) or
               (SaveStatusSense.SyncActive <> FStatusSense.SyncActive) or
               (SaveStatusSense.AudioSplit <> FStatusSense.AudioSplit) or
               (SaveStatusSense.VarMemoryActive <> FStatusSense.VarMemoryActive) or
               (SaveStatusSense.VarMemoryMode <> FStatusSense.VarMemoryMode) or
            // Data 8
               (SaveStatusSense.RecInhibit <> FStatusSense.RecInhibit) or
               (SaveStatusSense.SystemAlarm <> FStatusSense.SystemAlarm) or
               (SaveStatusSense.ServoAlarm <> FStatusSense.ServoAlarm) or
               (SaveStatusSense.ColorFrameLock <> FStatusSense.ColorFrameLock) or
               (SaveStatusSense.EndOfTape <> FStatusSense.EndOfTape) or
               (SaveStatusSense.NearEndOfTape <> FStatusSense.NearEndOfTape) or
               (SaveStatusSense.LostLock <> FStatusSense.LostLock) or
               (SaveStatusSense.BuzzerOn <> FStatusSense.BuzzerOn) or
            // Data 9
               (SaveStatusSense.VideoLack <> FStatusSense.VideoLack) or
               (SaveStatusSense.FunctionAbort <> FStatusSense.FunctionAbort) or
            // Data A
               (SaveStatusSense.FeedMode <> FStatusSense.FeedMode) or
               (SaveStatusSense.FeedReady <> FStatusSense.FeedReady) or
               (SaveStatusSense.FeedExecute <> FStatusSense.FeedExecute) or
            // Data B
               (SaveStatusSense.DTTraceMode <> FStatusSense.DTTraceMode) or
            // Data C
               (SaveStatusSense.DA1 <> FStatusSense.DA1) or
               (SaveStatusSense.DA2 <> FStatusSense.DA2) or
               (SaveStatusSense.DA3 <> FStatusSense.DA3) or
               (SaveStatusSense.DA4 <> FStatusSense.DA4) or
               (SaveStatusSense.DA5 <> FStatusSense.DA5) or
               (SaveStatusSense.DA6 <> FStatusSense.DA6) or
               (SaveStatusSense.DA7 <> FStatusSense.DA7) or
               (SaveStatusSense.DA8 <> FStatusSense.DA8) or
            // Data D
               (SaveStatusSense.Thread <> FStatusSense.Thread) or
               (SaveStatusSense.TapeEnd <> FStatusSense.TapeEnd) or
               (SaveStatusSense.TapeTop <> FStatusSense.TapeTop) or
            // Data E
               (SaveStatusSense.DA9 <> FStatusSense.DA9) or
               (SaveStatusSense.DA10 <> FStatusSense.DA10) or
               (SaveStatusSense.DA11 <> FStatusSense.DA11) or
               (SaveStatusSense.DA12 <> FStatusSense.DA12) then
              FOnStatusChanged(Self, FStatusSense);
        end;
    end;
    exit;
  end;

  if ACmd1 <> $60 then exit;

  if (ACmd2 in [$00, $20, $40]) and not ((ACmd2 = $00) and (ACmd3 <> $11)) then
  begin
    FLastResult := Ord(ABuffer[1]);
    if Ord(ABuffer[1]) <> D_OK then FLastErrorCode := PAnsiCharToInt(@ABuffer[2])
    else FLastErrorCode := 0;
  end
  else
  begin
    FLastResult := D_OK;
    FLastErrorCode := 0;
  end;

  case ACmd2 of
    $12:
      case ACmd3 of
        $11: FDeviceType := PAnsiCharToWord(@ABuffer[1]);
      end;

    $74:
      case ACmd3 of
        $08, // TC Gen Data Sense
        $00, $04, $06, $14, $16, // Current Time Sense
        $10, // In Data Sense
        $11, // Out Data Sense
        $12, // AIn Data Sense
        $13: // AOut Data Sense
          FTC := PAnsiCharToTC(@ABuffer[1], FDropFrame);
        $31: FPrerollTC := PAnsiCharToTC(@ABuffer[1], FDropFrame); // Preroll Time Sense
        $3C: FPostrollTC := PAnsiCharToTC(@ABuffer[1], FDropFrame); // Postroll Time Sense
        $09,
        $05, $07: FUB := PAnsiCharToUB(@ABuffer[1]);
        $AE: FAudioMonitorChannelData := Copy(ABuffer, 1, 4);
      end;

    $78:
      case ACmd3 of
        $08, // TC Gen Data Sense
        $04, $06, $14, $16: // Current Time Sense
          begin
            FTC := PAnsiCharToTC(@ABuffer[1], FDropFrame);
            FUB := PAnsiCharToUB(@ABuffer[5]);
          end;  
      end;

    $7F:
      case ACmd3 of
        $20: FStatusSense := StatusSenseEvent(ABuffer);
      end;

    $76:
      case ACmd3 of
        $2B:
          begin
            FRemainTC := PAnsiCharToTC(@ABuffer[1], FDropFrame);
            FDT := PAnsiCharToWord(@ABuffer[5]);
          end;
      end;

    $71:
      case ACmd3 of
        $32: FTapeAutoData := Ord(ABuffer[1]);
        $33: FServoREFData := Ord(ABuffer[1]);
        $36: FTimerModeData := Ord(ABuffer[1]);
        $50: FDAInputStatus := Ord(ABuffer[1]);
        $51: FDASysEmphasisStatus := Ord(ABuffer[1]);
        $52: FDAInpEmphasisStatus := Ord(ABuffer[1]);
        $53: FDAPBEmphasisStatus := Ord(ABuffer[1]);
        $58: FDASamplingFreq := Ord(ABuffer[1]);
        $60: FVITCBypassData := Ord(ABuffer[1]);
        $61: FRecordLTCData := Ord(ABuffer[1]);
        $9E: FSuperImposeData := Ord(ABuffer[1]);

      end;

    $72:
      case ACmd3 of
        $32:
          begin
            FRecordInhibitData1 := Ord(ABuffer[1]);
            FRecordInhibitData2 := Ord(ABuffer[2]);
          end;
        $61:
          begin
            FLTCGeneratorModeData1 := Ord(ABuffer[1]);
            FLTCGeneratorModeData2 := Ord(ABuffer[2]);
          end;
        $62:
          begin
            FVITCGeneratorModeData1 := Ord(ABuffer[1]);
            FVITCGeneratorModeData2 := Ord(ABuffer[2]);
          end;
        $70:
          begin
            FVideoInputData1 := Ord(ABuffer[1]);
            FVideoInputData2 := Ord(ABuffer[2]);
          end;

      end;

    $73:
      case ACmd3 of
        $3F:
          begin
            FDeltaTPlayPresetStatus := Ord(ABuffer[1]);
            FDeltaTPlayPresetSpeed1 := Ord(ABuffer[2]);
            FDeltaTPlayPresetSpeed2 := Ord(ABuffer[3]);
          end;
      end;    
  end;

  if (ACmd2 and $70) = $70 then
  begin
    DataSize := ACmd2 and $0F;
    if (ACmd3 = $21) then FExtendedVTRStatusData := Copy(ABuffer, 2, DataSize)
    else if (ACmd3 = $23) then FSignalControlData := Copy(ABuffer, 3, DataSize)
    else if (ACmd3 = $24) then FSupportedSignalData := Copy(ABuffer, 1, DataSize)
    else if (ACmd3 = $24) then FSupportedSignalData := Copy(ABuffer, 1, DataSize)
    else if (ACmd3 = $25) then FVideoControlData := Copy(ABuffer, 1, DataSize)
    else if (ACmd3 = $26) then FAudioControlData := Copy(ABuffer, 1, DataSize)
    else if (ACmd3 = $2A) then FAudioControlData := Copy(ABuffer, 1, DataSize)
    else if (ACmd3 = $2E) then
    begin
      if (DataSize > 0) and (DataSize <= 2) then FCommandSpeedData1 := Ord(ABuffer[1]);
      if DataSize = 2 then FCommandSpeedData2 := Ord(ABuffer[2]);
    end
    else if (ACmd3 = $2F) then
    begin
      if (DataSize > 0) and (DataSize <= 2) then FVariableMemorySpeedData1 := Ord(ABuffer[1]);
      if DataSize = 2 then FVariableMemorySpeedData2 := Ord(ABuffer[2]);
    end
    else if (ACmd3 = $30) then FEditPresetData := Copy(ABuffer, 1, DataSize)
    else if (ACmd3 = $54) then FExtendedDAInputData := Copy(ABuffer, 1, DataSize)
  end;
end;

function TWMDCCSonyVCR.StatusSenseEvent(ABuffer: AnsiString): TStatusSense;
begin
  ZeroMemory(@Result, SizeOf(TStatusSense));
  // Data 0
  Result.Local           := (Ord(ABuffer[1]) and $01) > 0;
  Result.HeadError       := (Ord(ABuffer[1]) and $04) > 0;
  Result.TapeTrouble     := (Ord(ABuffer[1]) and $08) > 0;
  Result.RefVdMissing    := (Ord(ABuffer[1]) and $10) > 0;
  Result.CassetteOut     := (Ord(ABuffer[1]) and $20) > 0;
  // Data 1
  Result.Play            := (Ord(ABuffer[2]) and $01) > 0;
  Result.Rec             := (Ord(ABuffer[2]) and $02) > 0;
  Result.FastFoward      := (Ord(ABuffer[2]) and $04) > 0;
  Result.Rewind          := (Ord(ABuffer[2]) and $08) > 0;
  Result.Eject           := (Ord(ABuffer[2]) and $10) > 0;
  Result.Stop            := (Ord(ABuffer[2]) and $20) > 0;
  Result.TensionRelease  := (Ord(ABuffer[2]) and $40) > 0;
  Result.StandBy         := (Ord(ABuffer[2]) and $80) > 0;
  // Data 2
  Result.CueUpComplete   := (Ord(ABuffer[3]) and $01) > 0;
  Result.Still           := (Ord(ABuffer[3]) and $02) > 0;
  if (Ord(ABuffer[3]) and $04) > 0 then
    Result.TapeDirection := tdREV
  else Result.TapeDirection := tdFWD;
  Result.VarMode         := (Ord(ABuffer[3]) and $04) > 0;
  Result.Jog             := (Ord(ABuffer[3]) and $10) > 0;
  Result.Shuttle         := (Ord(ABuffer[3]) and $20) > 0;
  Result.TsoMode         := (Ord(ABuffer[3]) and $40) > 0;
  Result.ServoLock       := (Ord(ABuffer[3]) and $80) > 0;
  // Data 3
  Result.InMode          := (Ord(ABuffer[4]) and $01) > 0;
  Result.OutMode         := (Ord(ABuffer[4]) and $02) > 0;
  Result.AudioIn         := (Ord(ABuffer[4]) and $04) > 0;
  Result.AudioOut        := (Ord(ABuffer[4]) and $08) > 0;
  Result.CFMode          := (Ord(ABuffer[4]) and $10) > 0;
  Result.FreezeOn        := (Ord(ABuffer[4]) and $40) > 0;
  Result.AutoMode        := (Ord(ABuffer[4]) and $80) > 0;
  // Data 4
  Result.PrerollOrCueUp  := (Ord(ABuffer[5]) and $01) > 0;
  Result.Preview         := (Ord(ABuffer[5]) and $02) > 0;
  Result.AutoEdit        := (Ord(ABuffer[5]) and $04) > 0;
  Result.Review          := (Ord(ABuffer[5]) and $08) > 0;
  Result.Edit            := (Ord(ABuffer[5]) and $10) > 0;
  Result.FullEEOn        := (Ord(ABuffer[5]) and $40) > 0;
  Result.SelectEEOn      := (Ord(ABuffer[5]) and $80) > 0;
  // Data 5
  Result.A1Cue           := (Ord(ABuffer[6]) and $01) > 0;
  Result.A2Cue           := (Ord(ABuffer[6]) and $02) > 0;
  Result.TimeCodeLTC     := (Ord(ABuffer[6]) and $04) > 0;
  Result.Video           := (Ord(ABuffer[6]) and $10) > 0;
  Result.Assemble        := (Ord(ABuffer[6]) and $20) > 0;
  Result.Insert          := (Ord(ABuffer[6]) and $40) > 0;
  // Data 6
  Result.LampREV         := (Ord(ABuffer[7]) and $10) > 0;
  Result.LampFWD         := (Ord(ABuffer[7]) and $20) > 0;
  Result.LampStill       := (Ord(ABuffer[7]) and $40) > 0;
  // Data 7
  Result.InOutStatus     := (Ord(ABuffer[8]) and $01) > 0;
  Result.SyncActive      := (Ord(ABuffer[8]) and $10) > 0;
  Result.AudioSplit      := (Ord(ABuffer[8]) and $20) > 0;
  Result.VarMemoryActive := (Ord(ABuffer[8]) and $40) > 0;
  Result.VarMemoryMode   := (Ord(ABuffer[8]) and $80) > 0;
  // Data 8
  Result.RecInhibit      := (Ord(ABuffer[9]) and $01) > 0;
  Result.SystemAlarm     := (Ord(ABuffer[9]) and $02) > 0;
  Result.ServoAlarm      := (Ord(ABuffer[9]) and $04) > 0;
  Result.ColorFrameLock  := (Ord(ABuffer[9]) and $08) > 0;
  Result.EndOfTape       := (Ord(ABuffer[9]) and $10) > 0;
  Result.NearEndOfTape   := (Ord(ABuffer[9]) and $20) > 0;
  Result.LostLock        := (Ord(ABuffer[9]) and $40) > 0;
  Result.BuzzerOn        := (Ord(ABuffer[9]) and $80) > 0;
  // Data 9
  Result.VideoLack       := (Ord(ABuffer[10]) and $10) > 0;
  Result.FunctionAbort   := (Ord(ABuffer[10]) and $80) > 0;
  // Data A
  Result.FeedMode        := (Ord(ABuffer[11]) and $04) > 0;
  Result.FeedReady       := (Ord(ABuffer[11]) and $08) > 0;
  Result.FeedExecute     := (Ord(ABuffer[11]) and $20) > 0;
  // Data B
  if (Ord(ABuffer[12]) and $20) > 0 then
    Result.DTTraceMode := dtFrame
  else Result.DTTraceMode := dtField;
  // Data C
  Result.DA1             := (Ord(ABuffer[13]) and $01) > 0;
  Result.DA2             := (Ord(ABuffer[13]) and $02) > 0;
  Result.DA3             := (Ord(ABuffer[13]) and $04) > 0;
  Result.DA4             := (Ord(ABuffer[13]) and $08) > 0;
  Result.DA5             := (Ord(ABuffer[13]) and $10) > 0;
  Result.DA6             := (Ord(ABuffer[13]) and $20) > 0;
  Result.DA7             := (Ord(ABuffer[13]) and $40) > 0;
  Result.DA8             := (Ord(ABuffer[13]) and $80) > 0;
  // Data D
  Result.Thread          := (Ord(ABuffer[14]) and $20) > 0;
  Result.TapeEnd         := (Ord(ABuffer[14]) and $40) > 0;
  Result.TapeTop         := (Ord(ABuffer[14]) and $80) > 0;
  // Data E
  Result.DA9             := (Ord(ABuffer[15]) and $01) > 0;
  Result.DA10            := (Ord(ABuffer[15]) and $02) > 0;
  Result.DA11            := (Ord(ABuffer[15]) and $04) > 0;
  Result.DA12            := (Ord(ABuffer[15]) and $08) > 0;
end;

{ System Control }

function TWMDCCSonyVCR.LocalDisable: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($00, $0C, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.DeviceTypeRequest: Integer;
var
  Buffer: AnsiString;
begin
  FDeviceType := $00;

  Buffer := '';
  Result := TransmitCommand($00, $11, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.LocalEnable: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($00, $1D, Buffer, Length(Buffer));
end;

{ Transport Control }

function TWMDCCSonyVCR.Stop: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $00, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.Play: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $01, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.Rec: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $02, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.StandbyOFF: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $04, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.StandByON: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $05, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.DMCStart: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $0D, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.Eject: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $0F, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.FastFWD: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $10, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.Rewind: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $20, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.JogFWD(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $11, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $11, Buffer, Length(Buffer));
  end
end;

function TWMDCCSonyVCR.VarFWD(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $12, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $12, Buffer, Length(Buffer));
  end
end;

function TWMDCCSonyVCR.ShuttleFWD(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $13, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $13, Buffer, Length(Buffer));
  end
end;

function TWMDCCSonyVCR.JogREV(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $21, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $21, Buffer, Length(Buffer));
  end
end;

function TWMDCCSonyVCR.VarREV(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $22, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $22, Buffer, Length(Buffer));
  end
end;

function TWMDCCSonyVCR.ShuttleREV(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $23, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $23, Buffer, Length(Buffer));
  end
end;

function TWMDCCSonyVCR.Preroll: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $30, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.CueUpwithData(TC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);
  Buffer := AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));
  Result := TransmitCommand($24, $31, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.SyncPlay: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $34, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.ProgramPlayPlus(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($21, $38, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.ProgramPlayMinus(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($21, $39, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.DMCPreroll: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $3C, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.Preview: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $40, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.Review: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $41, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AutoEdit: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $42, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.DMCRun: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $4B, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.DMCPreview: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $4C, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.TensionRelease: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $52, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AntiCLogTimerDisable: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $54, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AntiCLogTimerEnable: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $55, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.DMCSetFWD(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $5C, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $5C, Buffer, Length(Buffer));
  end
end;

function TWMDCCSonyVCR.DMCSetREV(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $5D, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $5D, Buffer, Length(Buffer));
  end
end;

function TWMDCCSonyVCR.FullEEOff: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $60, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.FullEEOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $61, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.SelectEEOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $63, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.EditOff: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $64, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.EditOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $65, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.FreezeOff: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $6A, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.FreezeOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $6B, Buffer, Length(Buffer));
end;

{ Preset & Select Control }

function TWMDCCSonyVCR.Timer1Preset(TC: String; DropFrame: Boolean = False): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
  Data1: Byte;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);
  Data1 := Ord(IntToBCD(Frame));

  if DropFrame then Data1 := Data1 or $40;

  Buffer := AnsiChar(Data1) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($44, $00, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.TimeCodePreset(TC: String; ColorFraming: Boolean; DropFrame: Boolean = False): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
  Data1: Byte;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);
  Data1 := Ord(IntToBCD(Frame));

  if ColorFraming then Data1 := Data1 or $80;
  if DropFrame then Data1 := Data1 or $40;

  Buffer := AnsiChar(Data1) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($44, $04, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.UsersBitPreset(UB: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(UB, Hour, Minute, Second, Frame);

  Buffer := AnsiChar(Frame) +
            AnsiChar(Second) +
            AnsiChar(Minute) +
            AnsiChar(Hour);

  Result := TransmitCommand($44, $05, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.UsersBitWithFlagPreset(UB: String; Flag: Byte): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(UB, Hour, Minute, Second, Frame);

  Buffer := AnsiChar(Frame) +
            AnsiChar(Second) +
            AnsiChar(Minute) +
            AnsiChar(Hour) +
            AnsiChar(Flag);

  Result := TransmitCommand($45, $05, Buffer, Length(Buffer));
end;

{function TWMDCCSonyVCR.UsersBitPreset(Value: array of Char): Integer;
var
  Buffer: AnsiString;
  I, C: Integer;
begin
  C := 0;
  for I := Low(Value) to High(Value) do
  begin
    if C > 3 then break;
    Buffer := Buffer + Value[I];
    Inc(C);
  end;

  Result := TransmitCommand($44, $05, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.UsersBitWithFlagPreset(Value: array of Char; Flag: Byte): Integer;
var
  Buffer: AnsiString;
  I, C: Integer;
begin
  C := 0;
  for I := Low(Value) to High(Value) do
  begin
    if C > 3 then break;
    Buffer := Buffer + Value[I];
    Inc(C);
  end;
  Buffer := Buffer + AnsiChar(Flag);

  Result := TransmitCommand($45, $05, Buffer, Length(Buffer));
end; }

function TWMDCCSonyVCR.Timer1Reset: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $08, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.InEntry: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $10, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.OutEntry: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $11, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AInEntry: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $12, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AOutEntry: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $13, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.InDataPreset(TC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);

  Buffer := AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($44, $14, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.OutDataPreset(TC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);

  Buffer := AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($44, $15, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AInDataPreset(TC : String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);

  Buffer := AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($44, $16, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AOutDataPreset(TC : String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);

  Buffer := AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($44, $17, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.InShiftPlus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $18, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.InShiftMinus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $19, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.OutShiftPlus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $1A, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.OutShiftMinus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $1B, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AInShiftPlus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $1C, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AInShiftMinus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $1D, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AOutShiftPlus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $1E, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AOutShiftMinus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $1F, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.InReset: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $20, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.OutReset: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $21, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AInReset: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $22, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AOutReset: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $23, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.InRecall: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $24, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.OutRecall: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $25, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AInRecall: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $26, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AOutRecall: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $27, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.LostLockReset: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $2D, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.EditPreset(Data1, Data2: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data1) + AnsiChar(Data2);
  Result := TransmitCommand($42, $30, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.PrerollTimePreset(TC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);

  Buffer := AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($44, $31, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.TapeAutoSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $32, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.ServoReferenceSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $33, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.HeadSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $34, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.ColorFrameSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $35, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.TimerModeSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $36, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.InputCheck(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $37, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.PBFieldFrameSel(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $38, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.EditFieldSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $3A, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.FreezeModeSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $3B, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.PostRollTime(TC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);
  Buffer := AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));
  Result := TransmitCommand($44, $3C, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.PreReadModeSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $3D, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.RecINHPreset(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $3E, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.DeltaTPlayPreset(FeedPlay: Boolean; Data2: Byte; Data3: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if FeedPlay then Buffer := AnsiChar($04);

  if Data3 = 0 then
  begin
    Buffer := AnsiChar(Data2);
    Result := TransmitCommand($42, $3F, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data2) + AnsiChar(Data3);
    Result := TransmitCommand($43, $3F, Buffer, Length(Buffer));
  end
end;

function TWMDCCSonyVCR.AutoModeOff: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $40, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AutoModeOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $41, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AudioSplitOff: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $44, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AudioSplitOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $45, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.VarMemOff: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $46, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.VarMemOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $47, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.VideoReferenceDisableOff: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $48, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.VideoReferenceDisableOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $49, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.DAInputSelect(Data1, Data2: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data1) + AnsiChar(Data2);
  Result := TransmitCommand($42, $50, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.DASysEmphasisPreset(Data1, Data2: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data1) + AnsiChar(Data2);
  Result := TransmitCommand($42, $51, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.ExtendedDAInputSelect(Data1, Data2: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data1) + AnsiChar(Data2);
  Result := TransmitCommand($42, $54, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.VITCByPass(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $60, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.LTCGeneratorModeSelect(Data1, Data2: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data1) + AnsiChar(Data2);
  Result := TransmitCommand($42, $61, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.RecordLTCSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $63, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.VideoInputSelect(Data: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := WordToAnsiString(Data);
  Result := TransmitCommand($42, $70, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.OutputVideoLevel(Flag: Boolean; Data: Word): Integer;
var
  Buffer: AnsiString;
begin
  if not Flag then
  begin
    Buffer := '';
    Result := TransmitCommand($40, $91, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := WordToAnsiStringR(Data);
    Result := TransmitCommand($42, $91, Buffer, Length(Buffer));
  end
end;

function TWMDCCSonyVCR.OutputSetupLevel(Flag: Boolean; Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  if not Flag then
  begin
    Buffer := '';
    Result := TransmitCommand($40, $92, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data);
    Result := TransmitCommand($41, $92, Buffer, Length(Buffer));
  end
end;

function TWMDCCSonyVCR.OutputChromaLevel(Flag: Boolean; Data: Word = 0): Integer;
var
  Buffer: AnsiString;
begin
  if not Flag then
  begin
    Buffer := '';
    Result := TransmitCommand($40, $93, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := WordToAnsiStringR(Data);
    Result := TransmitCommand($42, $93, Buffer, Length(Buffer));
  end
end;

{예) (YPbPr, Y값, Pb 또는 Cb 값, Pr 또는 Cr 값)}
function TWMDCCSonyVCR.ExtendedOutputVideoLevelControl(DataType: Byte; Data23, Data45, Data67: Word): Integer;
var
  Buffer: AnsiString;
begin
  if Data23 <> 0 then DataType := DataType or $01;
  if Data45 <> 0 then DataType := DataType or $02;
  if Data67 <> 0 then DataType := DataType or $04;

  Buffer := AnsiChar(DataType) +
            WordToAnsiStringR(Data23) +
            WordToAnsiStringR(Data45) +
            WordToAnsiStringR(Data67);
  Result := TransmitCommand($47, $95, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.OutputHPhase(Flag: Boolean; Data: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if not Flag then
  begin
    Buffer := '';
    Result := TransmitCommand($40, $98, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data);
    Result := TransmitCommand($41, $98, Buffer, Length(Buffer));
  end
end;

function TWMDCCSonyVCR.OutputSCPhase(Flag: Boolean; Data: Word = 0): Integer;
var
  Buffer: AnsiString;
begin
  if not Flag then
  begin
    Buffer := '';
    Result := TransmitCommand($40, $99, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := WordToAnsiStringR(Data);
    Result := TransmitCommand($42, $99, Buffer, Length(Buffer));
  end
end;

function TWMDCCSonyVCR.OutputVideoHue(Flag: Boolean; Data: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if not Flag then
  begin
    Buffer := '';
    Result := TransmitCommand($40, $9A, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data);
    Result := TransmitCommand($41, $9A, Buffer, Length(Buffer));
  end
end;

function TWMDCCSonyVCR.OutputSystemPhase(Data: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := IntToAnsiString(Data);
  Result := TransmitCommand($44, $9C, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.SuperImpose(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $9E, Buffer, Length(Buffer));
end;


function TWMDCCSonyVCR.VideoControlDataSet: Integer;
begin
  //
end;

function TWMDCCSonyVCR.AudioInputLevel(DataType: Byte; DA1, DA2, DA3, DA4: Word): Integer;
var
  Buffer: AnsiString;
  Size: Integer;
begin
  Buffer := AnsiChar(DataType);
  Size := 0;
  if (DataType and $01) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA1);
  end;
  if (DataType and $02) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA2);
  end;
  if (DataType and $04) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA3);
  end;
  if (DataType and $08) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA4);
  end;

  Result := TransmitCommand($40 + Size, $A0, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AudioOutputLevel(DataType: Byte; DA1, DA2, DA3, DA4: Word): Integer;
var
  Buffer: AnsiString;
  Size: Integer;
begin
  Buffer := AnsiChar(DataType);
  Size := 0;
  if (DataType and $01) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA1);
  end;
  if (DataType and $02) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA2);
  end;
  if (DataType and $04) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA3);
  end;
  if (DataType and $08) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA4);
  end;

  Result := TransmitCommand($40 + Size, $A1, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.ExtendedAudioInputLevel(AuxAudioChannel, MainAudioChannel: Byte; Data: Integer): Integer;
var
  Buffer: AnsiString;
begin
  // SRW Series except
  Buffer := AnsiChar(AuxAudioChannel) + AnsiChar(MainAudioChannel) + IntToAnsiStringR3(Data);
  Result := TransmitCommand($45, $A3, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.ExtendedAudioOutputLevel(AuxAudioChannel, MainAudioChannel: Byte; Data: Integer): Integer;
var
  Buffer: AnsiString;
begin
  // SRW Series except
  Buffer := AnsiChar(AuxAudioChannel) + AnsiChar(MainAudioChannel) + IntToAnsiStringR3(Data);
  Result := TransmitCommand($45, $A4, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AudioOutputPhase(DataType, Data: Integer): Integer;
var
  Buffer: AnsiString;
begin
  case DataType of
    0:
      begin
        Buffer := '';
        Result := TransmitCommand($40, $A8, Buffer, Length(Buffer));
      end;
    1:
      begin
        Buffer := IntToAnsiStringR2(Data);
        Result := TransmitCommand($42, $A8, Buffer, Length(Buffer));
      end;
    2:
      begin
        Buffer := IntToAnsiStringR3(Data);
        Result := TransmitCommand($43, $A8, Buffer, Length(Buffer));
      end;
    else Result := D_FALSE;
  end;
end;

function TWMDCCSonyVCR.CrossFadeTimePreset(DataType: Byte; Data23, Data45, Data67, Data89: Word): Integer;
var
  Buffer: AnsiString;
  Size: Integer;
begin
  Buffer := AnsiChar(DataType);
  Size := 0;
  if (DataType and $01) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(Data23);
  end;
  if (DataType and $02) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(Data45);
  end;
  if (DataType and $04) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(Data67);
  end;
  if (DataType and $08) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(Data89);
  end;

  Result := TransmitCommand($40 + Size, $AA, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AudioMonitorChannelSelect(AuxAudioLeftChannel, AuxAudioRightChannel, MainAudioLeftChannel, MainAudioRightChannel: Byte): Integer;
var
  Buffer: AnsiString;
begin
  // SRW Series except
  Buffer := AnsiChar(AuxAudioLeftChannel) + AnsiChar(AuxAudioRightChannel) +
            AnsiChar(MainAudioLeftChannel) + AnsiChar(MainAudioRightChannel);
  Result := TransmitCommand($44, $AE, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.AudioControlDataSet: Integer;
begin
  //
end;

function TWMDCCSonyVCR.LocalKeyMapControl(TTP: Boolean; Data2, Data3: Byte): Integer;
var
  Buffer: AnsiString;
begin
  if not TTP then
  begin
    Buffer := AnsiChar($00);
    Result := TransmitCommand($41, $B8, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar($01) + AnsiChar(Data2) + AnsiChar(Data3);
    Result := TransmitCommand($43, $B8, Buffer, Length(Buffer));
  end
end;

function TWMDCCSonyVCR.StillOffTime(Minute, Second: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute));
  Result := TransmitCommand($42, $F8, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.StandByOffTime(Minute, Second: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute));
  Result := TransmitCommand($42, $FA, Buffer, Length(Buffer));
end;

{ Sense Request Control }

function TWMDCCSonyVCR.GetTCGenDataSense(DataType: Byte): Integer;
var
  Buffer: AnsiString;
begin
  if (DataType and $01) = $01 then FTC := IDLE_TIMECODE;
  if (DataType and $10) = $10 then FUB := IDLE_TIMECODE;

  Buffer := AnsiChar(DataType);
  Result := TransmitCommand($61, $0A, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetCurrentTimeSense(DataType: Byte): Integer;
var
  Buffer: AnsiString;
begin
  if (DataType and $07) > 0 then FTC := IDLE_TIMECODE;
  if (DataType and $30) > 0 then FUB := IDLE_TIMECODE;

  Buffer := AnsiChar(DataType);
  Result := TransmitCommand($61, $0C, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetInDataSense: Integer;
var
  Buffer: AnsiString;
begin
  FTC := IDLE_TIMECODE;

  Buffer := '';
  Result := TransmitCommand($60, $10, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetOutDataSense: Integer;
var
  Buffer: AnsiString;
begin
  FTC := IDLE_TIMECODE;

  Buffer := '';
  Result := TransmitCommand($60, $11, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetAInDataSense: Integer;
var
  Buffer: AnsiString;
begin
  FTC := IDLE_TIMECODE;

  Buffer := '';
  Result := TransmitCommand($60, $12, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetAOutDataSense: Integer;
var
  Buffer: AnsiString;
begin
  FTC := IDLE_TIMECODE;

  Buffer := '';
  Result := TransmitCommand($60, $13, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetStatusSense: Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FStatusSense, SizeOf(TStatusSense));

  Buffer := AnsiChar($0F);
  Result := TransmitCommand($61, $20, Buffer, Length(Buffer));
end;

{function TWMDCCSonyVCR.ExtendedServoStatus(var TapeSpeed: Integer; var TapeDirection: TTapeDirection): Integer;
var
  Buffer: AnsiString;
  SpeedData: String;
begin
  Buffer := AnsiChar($01);
  Result := TransmitCommand($61, $21, Buffer, Length(Buffer));

  TapeSpeed := 0;
  TapeDirection := tdFWD;
  if Result = D_OK then
  begin
    case Ord(FReceivedData[1]) of
      $74:
        case Ord(FReceivedData[2]) of
          $21:
            begin
              SpeedData := AnsiChar(Ord(FReceivedData[3]) and $7F) +
                           FReceivedData[4];
              TapeSpeed := PAnsiCharToSmallInt(@SpeedData);
              if (Ord(FReceivedData[3]) and $80) > 0 then
                TapeDirection := tdREV
              else TapeDirection := tdFWD;
        end;
    end;
  end;
end;

function ExtendedErrorStatus(var ErrorLevel: Byte; var DataErrorLevel: Byte): Integer;
var
  Buffer: AnsiString;
  SpeedData: String;
begin
  Buffer := AnsiChar($02);
  Result := TransmitCommand($61, $21, Buffer, Length(Buffer));

  TapeSpeed := 0;
  TapeDirection := tdFWD;
  if Result = D_OK then
  begin
    case Ord(FReceivedData[1]) of
      $74:
        case Ord(FReceivedData[2]) of
          $21:
            begin
              ErrorLevel := FReceivedData[5];
              DataErrorLevel := FReceivedData[6];
            end;
        end;
    end;
  end;
end;
}

function TWMDCCSonyVCR.GetExtendedVTRStatusSense(Block: Byte): Integer;
var
  Buffer: AnsiString;
  DataSize: Integer;
begin
  FExtendedVTRStatusData := '';

  Buffer := AnsiChar(Block);
  Result := TransmitCommand($61, $21, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetSignalControlDataSense(VideoSet: Byte; AudioSet: Byte): Integer;
var
  Buffer: AnsiString;
begin
  FSignalControlData := '';

  Buffer := AnsiChar(VideoSet) + AnsiChar(AudioSet);
  Result := TransmitCommand($62, $23, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetSupportedSignalSense(Block: Byte): Integer;
var
  Buffer: AnsiString;
begin
  FSupportedSignalData := '';

  Buffer := AnsiChar(Block);
  Result := TransmitCommand($61, $24, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetVideoControlDataSense(Block: Byte; DataNo: Byte): Integer;
var
  Buffer: AnsiString;
begin
  FVideoControlData := '';

  Buffer := AnsiChar(Block) + AnsiChar(DataNo);
  Result := TransmitCommand($62, $25, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetAudioControlDataSense(Block: Byte; DataNo: Byte): Integer;
var
  Buffer: AnsiString;
begin
  FAudioControlData := '';

  Buffer := AnsiChar(Block) + AnsiChar(DataNo);
  Result := TransmitCommand($62, $26, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetLocalKeyMapSense: Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
end;

function TWMDCCSonyVCR.GetHMDataSense(DataType: Byte): Integer;
var
  Buffer: AnsiString;
begin
  FHMData := '';
  
  Buffer := AnsiChar(DataType);
  Result := TransmitCommand($61, $2A, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetRemainTimeSense: Integer;
var
  Buffer: AnsiString;
begin
  FRemainTC := IDLE_TIMECODE;
  FDT := 0;

  Buffer := '';
  Result := TransmitCommand($60, $2B, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetCommandSpeedSense: Integer;
var
  Buffer: AnsiString;
begin
  FCommandSpeedData1 := $00;
  FCommandSpeedData2 := $00;

  Buffer := '';
  Result := TransmitCommand($60, $2E, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetVariableMemorySpeedSense: Integer;
var
  Buffer: AnsiString;
begin
  FVariableMemorySpeedData1 := $00;
  FVariableMemorySpeedData2 := $00;

  Buffer := '';
  Result := TransmitCommand($60, $2F, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetEditPresetSense(Block: Byte): Integer;
var
  Buffer: AnsiString;
begin
  FEditPresetData := '';

  Buffer := AnsiChar(Block);
  Result := TransmitCommand($61, $30, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetPrerollTimeSense: Integer;
var
  Buffer: AnsiString;
begin
  FPrerollTC := IDLE_TIMECODE;

  Buffer := '';
  Result := TransmitCommand($60, $31, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetTapeAutoSense: Integer;
var
  Buffer: AnsiString;
begin
  FTapeAutoData := $00;

  Buffer := '';
  Result := TransmitCommand($60, $32, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetServoREFSense: Integer;
var
  Buffer: AnsiString;
begin
  FServoREFData := $00;

  Buffer := '';
  Result := TransmitCommand($60, $33, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetTimerModeSense: Integer;
var
  Buffer: AnsiString;
begin
  FTimerModeData := $00;

  Buffer := '';
  Result := TransmitCommand($60, $36, Buffer, Length(Buffer));
end;


function TWMDCCSonyVCR.GetPostrollTimeSense: Integer;
var
  Buffer: AnsiString;
begin
  FPostrollTC := IDLE_TIMECODE;

  Buffer := '';
  Result := TransmitCommand($60, $3C, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetRecordInhibitSense: Integer;
var
  Buffer: AnsiString;
begin
  FRecordInhibitData1 := $00;
  FRecordInhibitData2 := $00;

  Buffer := '';
  Result := TransmitCommand($60, $3E, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetDeltaTPlayPresetSense: Integer;
var
  Buffer: AnsiString;
begin
  FDeltaTPlayPresetStatus := $00;
  FDeltaTPlayPresetSpeed1 := $00;
  FDeltaTPlayPresetSpeed2 := $00;

  Buffer := '';
  Result := TransmitCommand($60, $3F, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetDAInputSense: Integer;
var
  Buffer: AnsiString;
begin
  FDAInputStatus := $00;

  Buffer := '';
  Result := TransmitCommand($60, $50, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetDASysEmphasisSense: Integer;
var
  Buffer: AnsiString;
begin
  FDASysEmphasisStatus := $00;

  Buffer := '';
  Result := TransmitCommand($60, $51, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetDAInpEmphasisSense: Integer;
var
  Buffer: AnsiString;
begin
  FDAInpEmphasisStatus := $00;

  Buffer := '';
  Result := TransmitCommand($60, $52, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetDAPBEmphasisSense: Integer;
var
  Buffer: AnsiString;
begin
  FDAPBEmphasisStatus := $00;

  Buffer := '';
  Result := TransmitCommand($60, $53, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetExtendedDAInputSense(Channel: Byte): Integer;
var
  Buffer: AnsiString;
  DataSize: Integer;
begin
  FExtendedDAInputData :='';

  if Channel = $FF then
  begin
    Buffer := '';
    Result := TransmitCommand($60, $54, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Channel);
    Result := TransmitCommand($61, $54, Buffer, Length(Buffer));
  end;
end;

function TWMDCCSonyVCR.GetDASamplingFreqSense: Integer;
var
  Buffer: AnsiString;
begin
  FDASamplingFreq := $00;

  Buffer := '';
  Result := TransmitCommand($60, $58, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetVITCBypassSense: Integer;
var
  Buffer: AnsiString;
begin
  FVITCBypassData := $00;

  Buffer := '';
  Result := TransmitCommand($60, $60, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetLTCGeneratorModeSense: Integer;
var
  Buffer: AnsiString;
begin
  FLTCGeneratorModeData1 := $00;
  FLTCGeneratorModeData2 := $00;

  Buffer := '';
  Result := TransmitCommand($60, $61, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetVITCGeneratorModeSense: Integer;
var
  Buffer: AnsiString;
begin
  FVITCGeneratorModeData1 := $00;
  FVITCGeneratorModeData2 := $00;

  Buffer := '';
  Result := TransmitCommand($60, $62, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetRecordLTCSense: Integer;
var
  Buffer: AnsiString;
begin
  FRecordLTCData := $00;
  
  Buffer := '';
  Result := TransmitCommand($60, $63, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetVideoInputSense: Integer;
var
  Buffer: AnsiString;
begin
  FVideoInputData1 := $00;
  FVideoInputData2 := $00;

  Buffer := '';
  Result := TransmitCommand($60, $70, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetSuperImposeSense: Integer;
var
  Buffer: AnsiString;
begin
  FSuperImposeData := $00;
  
  Buffer := '';
  Result := TransmitCommand($60, $9E, Buffer, Length(Buffer));
end;

function TWMDCCSonyVCR.GetAudioMonitorChannelSense: Integer;
var
  Buffer: AnsiString;
begin
  FAudioMonitorChannelData := '';

  Buffer := '';
  Result := TransmitCommand($60, $AE, Buffer, Length(Buffer));
end;

end.
