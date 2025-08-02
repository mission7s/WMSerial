unit WMDCCPinnacle;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, SyncObjs,
  WMSerial, WMDCCTools, WMPinnacle;

type
  TOnTimeCodeChanged = procedure(Sender: TComponent; TC: String) of object;
  TOnStatusChanged = procedure(Sender: TComponent; PortStateStatus: TPortStateStatus) of object;

  TWMDCCPinnacle = class(TWMDCCClient)
  private
    { Private declarations }
    FDeviceTypeName: String;

    FPortNumber: Integer;
    FIDList: TStringList;
    FPortStateStatus: TPortStateStatus;
    FPortSystemStatus: TPortSystemStatus;
    FPortErrorStatus: TPortErrorStatus;
    FPortSettings: TPortSettings;
    FPortSupportedMediaFormats: TPortSupportedMediaFormats;
    FRemainTC, FCurrentTC: String;
    FIDActivate: Boolean; FActiveID: String;
    FStorageTimeTotal, FStorageTimeAvailable: String;
    FNumberOfIDsStored: Integer;
    FDiskStatus: TDiskStatus;
    FSubSystemStatus: TSubSystemStatus;
    FStandardTime: String;
    FMinimumFreeSpacePercentage: Word;
    FIDRemainCount: Word;
    FDurationTC: String;
    FIDRequest: TIDRequest;
    FAudioSampleRate: TAudioSampleRate;
    FAudioSampleMode: TAudioSampleMode;
    FSystemBitRate: Integer;
    FVideoBitRate: SmallInt;
    FAudioBitRate: SmallInt;
    FVideoStandard: TVideoStandard;
    FHorizontalResolution: SmallInt;
    FVerticalResolution: SmallInt;
    FClosedCaption: Boolean;
    FSoftwareRevision: String;
    FDecoderConfiguration: TDecoderConfiguration;
    FAudioFormat, FAudioValue: Integer;
    FUserInfoValue: String;
    FUserInfoRemainCount: Word;
    FUserInfoKeyWord: String;
    FEmbeddedAudio: Boolean;
    FVideoAttributes: TVideoAttributes;
    FEncodeRates: Integer;
    FStartTC: String;
    FIDAudioFormat1, FIDAudioFormat2, FIDAudioFormat3: Integer;
    FIDAudioValue1, FIDAudioValue2, FIDAudioValue3: Integer;
    FCurrentByteCount, FFinalByteCount: Integer;
    FParameter: Byte;
    FParameterLimit: String;
    FParameterSupported: Boolean;
    FEncoderAutoStop: Boolean;
    FDropFrame: Boolean;
    FAudioQueMode: TAudioQueMode; FAudioQueContinued: Boolean;
    FGenLockMode: Boolean;
    FBurstPhase, FHuePhase: SmallInt;
    FHorizontalSyncTiming: Integer;
    FVerticalLine, FVerticalField: Integer;
    FDiskTotal, FDiskAvailable: Integer;
    FPortProtocol: TPortProtocol;
    FAudioLevel: Integer;

    FOnTimeCodeChanged: TOnTimeCodeChanged;
    FOnStatusChanged: TOnStatusChanged;

    function TransmitCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;

    procedure DeviceTypeNameEvent(ABuffer: AnsiString);

    procedure OpenEvent(ABuffer: AnsiString);
    procedure NextEvent(ABuffer: AnsiString);
    procedure PortStatusEvent(ABuffer: AnsiString);
    procedure PositionRequestEvent(ABuffer: AnsiString);
    procedure ActiveIDEvent(ABuffer: AnsiString);
    procedure DeviceTypeEvent(ABuffer: AnsiString);
    procedure SystemStatusEvent(ABuffer: AnsiString);
    procedure ListEvent(ABuffer: AnsiString);
    procedure SizeEvent(ABuffer: AnsiString);
    procedure IDsAddedToMainArchiveEvent(ABuffer: AnsiString);
    procedure IDRequestEvent(ABuffer: AnsiString);
    procedure CompressSettingsEvent(ABuffer: AnsiString);
    procedure IDsAddedEvent(ABuffer: AnsiString);
    procedure IDsDeletedEvent(ABuffer: AnsiString);
    procedure DecoderSettingsEvent(ABuffer: AnsiString);
    procedure SoftwareRevisionQueryEvent(ABuffer: AnsiString);
    procedure DecoderConfigurationQueryEvent(ABuffer: AnsiString);
    procedure AudioFormatQueryEvent(ABuffer: AnsiString);
    procedure UserInfoQueryEvent(ABuffer: AnsiString);
    procedure UserInfoListEvent(ABuffer: AnsiString);
    procedure EmbeddedAudioQueryEvent(ABuffer: AnsiString);
    procedure IDQueryEvent(ABuffer: AnsiString);
    procedure IDInfoQueryEvent(ABuffer: AnsiString);
    procedure IDByteCountEvent(ABuffer: AnsiString);
    procedure MediaParametersQueryEvent(ABuffer: AnsiString);
    procedure ParameterLimitsEvent(ABuffer: AnsiString);
    procedure ParametersSupportedEvent(ABuffer: AnsiString);
    procedure EncoderAutoStopQueryEvent(ABuffer: AnsiString);
    procedure DropFrameQueryEvent(ABuffer: AnsiString);
    procedure AudioQueQueryEvent(ABuffer: AnsiString);
    procedure VideoStandardQueryEvent(ABuffer: AnsiString);
    procedure GenLockModeQueryEvent(ABuffer: AnsiString);
    procedure SubcarrierAdjustQueryEvent(ABuffer: AnsiString);
    procedure HorizontalSyncTimingQueryEvent(ABuffer: AnsiString);
    procedure VerticalLineInfoQueryEvent(ABuffer: AnsiString);
    procedure DiskStorageSizeEvent(ABuffer: AnsiString);
    procedure ProtocolQueryEvent(ABuffer: AnsiString);
    procedure AudioLevelEvent(ABuffer: AnsiString);
  protected
    procedure GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: AnsiString); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    function CmdWhileBusy: Integer;

    // Video Server Function & Procedure for Louth Command
    // System Control (0X30.00, 80)
    function SetProtocol(PortProtocol: TPortProtocol; Continue: Boolean): Integer; // 0X00.01
    function GetDeviceTypeName: Integer;           // 0X00.11
    function ArchiveDelete(ID: String): Integer; // 0X80.14
    function DeleteProtect(ID: String): Integer; // 0X80.15
    function DeleteUnProtect(ID: String): Integer; // 0X80.16

    // Immdiate Commands (0X30.10)
    function Stop: Integer;                     // 0X10.00
    function Play: Integer;                     // 0X10.01
    function Rec: Integer;               // 0X10.02
    function Pause: Integer;                    // 0X10.04
    function Step: Integer;                     // 0X10.05
    function Continue: Integer;                 // 0X10.06
    function Jog(Value: Integer): Integer;      // 0X10.07
    function Shuttle(Value: Integer): Integer;  // 0X10.08

    // Preset/Select Commands (0X20, 0XA0)
    function IDRename(SourceID, TargetID: String): Integer;               // 0XA0.1D
    function NewCopy(SourceID, TargetID: String): Integer;                // 0XA0.1F
    function ClosePort(PortNumber: Integer): Integer;                     // 0X20.21
    function SelectPort(PortNumber: Integer): Integer;                    // 0X20.22
    function RecordCue(ID: String; DurationTC: String): Integer;          // 0XA0.23
    function PlayCue(ID: String): Integer;                                // 0XA0.24
    function PlayCueWithData(ID, StartTC, DurationTC: String): Integer;   // 0XA0.25
    function IDDelete(ID: String): Integer;                               // 0XA0.26
    function MarkArchiveGet(ID: String): Integer;                         // 0XA0.27
    function DiskClear: Integer;                                          // 0X20.29
    function ArchivePut(ID: String): Integer;                             // 0XA0.2A
    function SetMinimumFreeSpace(Percent: Integer): Integer;              // 0X20.2B
    function RecordCueWithData(ID, StartTC, DurationTC: String): Integer; // 0XA0.2C
    function Preset: Integer;                                             // 0X20.30
    function SetSystemBitRate(BitRate: Integer): Integer;                    // 0X20.31
    function SetVideoStandard(Value: TVideoStandard): Integer;            // 0X20.3D
    function SetVerticalLineInfo(Nbr, Line, Field: Integer): Integer;        // 0X20.3F
    function SetGPI(Value: Boolean): Integer;                                // 0X20.40
    function SetSubcarrierAdjust(BurstPhase, HuePhase: SmallInt): Integer;   // 0X20.41
    function SetHorizontalSyncTiming(Value: Integer): Integer;               // 0X20.42
    function LouthCopy(SourceID: String; SourceNode, TargetNode: Byte): Integer;  // 0XA0.50
    function CopyTerminate(TargetNode: Byte; ID: String): Integer;        // 0XA0.52
    function Copy(SourceNode: Byte; SourceID: String; BitMask, TargetNode: Byte; TargetID: String): Integer; // 0XA0.53
    function UserInfoOpen(Mode: Byte; ID: String): Integer;               // 0XA0.60
    function UserInfoClose: Integer;                                      // 0XA0.61
    function UserInfoAdd(KeyWord, Value: String): Integer;                // 0XA0.62
    function UserInfoModify(KeyWord, Value: String): Integer;             // 0XA0.63
    function UserInfoDelete(KeyWord: String): Integer;                    // 0XA0.64
    function SetEmbeddedAudio(Value: Boolean): Integer;                   // 0X20.65
    function PlayCueWithFrame(ID: String; Position, Duration: Integer): Integer; // 0XA0.66
    function OutputProgramID(ProgramID: Word): Integer;                   // 0X20.67
    function SetGenLockMode(Value: Boolean): Integer;                     // 0X20.70
    function SetDecoderConfiguration(Value: Integer): Integer;               // 0X20.71
    function SetDropFrame(Value: Boolean): Integer;                       // 0X20.72
    function SetEncoderAutoStop(Value: Boolean): Integer;                 // 0X20.73
    function TimeDelayRecordCue(ID, DurationTC, MaxTimeTC: String): Integer; // 0XA0.74
    function TimeDelayRecordCueWithData(ID, StartTC, DurationTC, MaxTimeTC: String): Integer; // 0XA0.75
    function TimeDelay(ID: String; DecoderPort: Integer; TimeDelayTC, MarkInTC, DurationTC: String): Integer; // 0XA0.76
    function CancelTimeDelay(ID: String; DecoderPort: Integer): Integer;     // 0XA0.77
    function AudioCue(Value1, Value2: Byte): Integer;                     // 0X20.78
    function SetMediaParameters(Cmd, Parameter: Byte): Integer;              // 0X20.79
    function SetAudioFormat(PairID, Format, Value: Byte): Integer;           // 0X20.7A
    function SetStartOfClip(ID, StartTC: String): Integer;                // 0XA0.7F

    // Sense Queries (0X30, 0XB0)
    function Open(PortNumber: Integer; LockMode: Byte): Integer;          // 0X30.01
    function GetNext(Count: Integer): Integer;                               // 0XB0.02
//    function GetLastStatus(var PortStateStatus: TPortStateStatusValue; var PortSystemStatus: TPortSystemStatus): Integer; // 0X30.03
    function GetPortStateStatus: Integer;                                    // 0X30.05 - Status1
    function GetPortSystemStatus(Extended: Boolean = True): Integer;         // 0x30.05 - Status2, 7
    function GetPortErrorStatus: Integer;                                    // 0X30.05 - Status3
    function GetPortSettings: Integer;                                       // 0X30.05 - Status4
    function GetPortSupportedMediaFormats: Integer;                          // 0X30.05 - Status5
    function GetPositionRequest(PositionType: TPositionType): Integer;       // 0X30.06
    function GetActiveID: Integer;                                           // 0XB0.07
    function GetDeviceType: Integer;                                         // 0X30.08
    function GetStorageTimeRemaining(Extended: Boolean = False): Integer;    // 0X30.10 - Status1, 7
    function GetNumberOfIDsStored(Extended: Boolean = False): Integer;       // 0X30.10 - Status2, 7
    function GetDiskStatus: Integer;                                         // 0X30.10 - Status3
    function GetSubSystemStatus: Integer;                                    // 0X30.10 - Status4
    function GetStandardTime: Integer;                                       // 0X30.10 - Status5
    function GetMinimumFreeSpacePercentage: Integer;                         // 0X30.10 - Status6
    function GetList(ListType: TListType): Integer;                          // 0XB0.11
    function GetSize(ID: String): Integer;                                   // 0XB0.14
    function GetIDsAddedToMainArchive(ListType: TListType): Integer;         // 0XB0.15
    function GetIDRequest(ID: String): Integer;                              // 0XB0.16
    function GetAudioSampleRateAndMode: Integer;                             // 0X30.17 - Setting 2
    function GetCompressSystemBitRate: Integer;                              // 0X30.17 - Setting 3
    function GetCompressVideoBitRate: Integer;                               // 0X30.17 - Setting 4
    function GetCompressAudioBitRate: Integer;                               // 0X30.17 - Setting 5
    function GetVideoStandardAndResolution: Integer;                         // 0X30.17 - Setting 6
    function GetClosedCaption: Integer;                                      // 0X30.17 - Setting 7
    function GetIDsAdded: Integer;                                           // 0XB0.18
    function GetIDsDeleted: Integer;                                         // 0XB0.19
    function GetDecoderVideoStandard: Integer;                               // 0X30.23
    function GetSoftwareRevisionQuery: Integer;                              // 0X30.60
    function GetDecoderConfigurationQuery: Integer;                          // 0X30.61
    function GetAudioFormatQuery(PairID: Byte): Integer;                     // 0X30.62
    function GetUserInfoQuery(Keyword: String): Integer;                     // 0X30.63
    function GetUserInfoList(Keyword: String): Integer;                      // 0X30.64
    function GetEmbededdAudoioQuery: Integer;                                // 0X30.65
    function GetIDQuery(ID: String): Integer;                                // 0XB0.6F
    function GetIDInfoVideoAttributes(ID: String): Integer;                  // 0XB0.70
    function GetIDInfoEncodeRates(ID: String): Integer;                      // 0XB0.70
    function GetIDInfoTimeCode(ID: String): Integer;                         // 0XB0.70
    function GetIDInfoAudio(ID: String): Integer;                            // 0XB0.70
    function GetIDByteCount(ID: String): Integer;                            // 0XB0.71
    function GetMediaParametersQuery(Cmd: Byte): Integer;                    // 0X30.72
    function GetParameterLimits(Cmd, Parameter: Byte): Integer;              // 0X30.73
    function GetParametersSupported(Cmd, Parameter, OptParam: Byte): Integer; // 0X30.74
    function GetEncoderAutoStopQuery: Integer;                               // 0X30.75
    function GetDropFrameQuery: Integer;                                     // 0X30.76
    function GetAudioQueQuery: Integer;                                      // 0X30.77
    function GetVideoStandardQuery: Integer;                                 // 0X30.78
    function GetGenLockModeQuery: Integer;                                   // 0X30.79
    function GetSubcarrierAdjustQuery: Integer;                              // 0X30.7A
    function GetHorizontalSyncTimingQuery: Integer;                          // 0X30.7B
    function GetVerticalLineInfoQuery(Nbr: Integer): Integer;                // 0X30.7C
    function GetDiskStorageSize: Integer;                                    // 0X30.7D
    function GetProtocolQuery: Integer;                                      // 0X30.7E
    function GetAudioLevel(Level: Integer): Integer;                         // 0X30.7F

    property DeviceTypeName: String read FDeviceTypeName;

    property PortNumber: Integer read FPortNumber default 0;
    property IDList: TStringList read FIDList;
    property PortStateStatus: TPortStateStatus read FPortStateStatus;
    property PortSystemStatus: TPortSystemStatus read FPortSystemStatus;
    property PortErrorStatus: TPortErrorStatus read FPortErrorStatus;
    property PortSettings: TPortSettings read FPortSettings;
    property PortSupportedMediaFormats: TPortSupportedMediaFormats read FPortSupportedMediaFormats;
    property RemainTC: String read FRemainTC;
    property CurrentTC: String read FCurrentTC;
    property IDActivate: Boolean read FIDActivate;
    property ActiveID: String read FActiveID;
    property StorageTimeTotal: String read FStorageTimeTotal;
    property StorageTimeAvailable: String read FStorageTimeAvailable;
    property NumberOfIDsStored: Integer read FNumberOfIDsStored;
    property DiskStatus: TDiskStatus read FDiskStatus;
    property SubSystemStatus: TSubSystemStatus read FSubSystemStatus;
    property StandardTime: String read FStandardTime;
    property MinimumFreeSpacePercentage: Word read FMinimumFreeSpacePercentage;
    property IDRemainCount: Word read FIDRemainCount;
    property DurationTC: String read FDurationTC;
    property IDRequest: TIDRequest read FIDRequest;
    property AudioSampleRate: TAudioSampleRate read FAudioSampleRate;
    property AudioSampleMode: TAudioSampleMode read FAudioSampleMode;
    property SystemBitRate: Integer read FSystemBitRate;
    property VideoBitRate: SmallInt read FVideoBitRate;
    property AudioBitRate: SmallInt read FAudioBitRate;
    property VideoStandard: TVideoStandard read FVideoStandard;
    property HorizontalResolution: SmallInt read FHorizontalResolution;
    property VerticalResolution: SmallInt read FVerticalResolution;
    property ClosedCaption: Boolean read FClosedCaption default False;
    property SoftwareRevision: String read FSoftwareRevision;
    property DecoderConfiguration: TDecoderConfiguration read FDecoderConfiguration;
    property AudioFormat: Integer read FAudioFormat;
    property AudioValue: Integer read FAudioValue;
    property UserInfoValue: String read FUserInfoValue;
    property UserInfoRemainCount: Word read FUserInfoRemainCount;
    property UserInfoKeyWord: String read FUserInfoKeyWord;
    property EmbeddedAudio: Boolean read FEmbeddedAudio;
    property VideoAttributes: TVideoAttributes read FVideoAttributes;
    property EncodeRates: Integer read FEncodeRates;
    property StartTC: String read FStartTC;
    property IDAudioFormat1: Integer read FIDAudioFormat1;
    property IDAudioFormat2: Integer read FIDAudioFormat2;
    property IDAudioFormat3: Integer read FIDAudioFormat3;
    property IDAudioValue1: Integer read FIDAudioValue1;
    property IDAudioValue2: Integer read FIDAudioValue2;
    property IDAudioValue3: Integer read FIDAudioValue3;
    property CurrentByteCount: Integer read FCurrentByteCount;
    property FinalByteCount: Integer read FFinalByteCount;
    property Parameter: Byte read FParameter;
    property ParameterLimit: String read FParameterLimit;
    property ParameterSupported: Boolean read FParameterSupported default False;
    property EncoderAutoStop: Boolean read FEncoderAutoStop default False;
    property DropFrame: Boolean read FDropFrame;
    property AudioQueMode: TAudioQueMode read FAudioQueMode;
    property AudioQueContinued: Boolean read FAudioQueContinued;
    property GenLockMode: Boolean read FGenLockMode;
    property BurstPhase: SmallInt read FBurstPhase;
    property HuePhase: SmallInt read FHuePhase;
    property HorizontalSyncTiming: Integer read FHorizontalSyncTiming;
    property VerticalLine: Integer read FVerticalLine;
    property VerticalField: Integer read FVerticalField;
    property DiskTotal: Integer read FDiskTotal;
    property DiskAvailable: Integer read FDiskAvailable;
    property PortProtocol: TPortProtocol read FPortProtocol;
    property AudioLevel: Integer read FAudioLevel;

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

uses Math;

{ TWMDCCPinnacle }

{ TWMDCCPinnacle }

constructor TWMDCCPinnacle.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FIDList := TStringList.Create;
end;

destructor TWMDCCPinnacle.Destroy;
begin
  if FIDList <> nil then FreeAndNil(FIDList);

  inherited Destroy;
end;

function TWMDCCPinnacle.CmdWhileBusy: Integer;
begin
  Result := D_FALSE;

  if DCCSerial <> nil then
  begin
    repeat
      GetPortStateStatus;
      dccSerial.SyncCommand;
//      Application.ProcessMessages;
//      Sleep(30);
    until not PortStateStatus.PortBusy;
    Result := D_OK;
  end;
end;

function TWMDCCPinnacle.TransmitCommand(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;

  if DCCSerial <> nil then
  begin
    Buffer := AnsiChar(FDeviceID) + DataBuf;
    Result := DCCSerial.TransmitCommand($30, Cmd1, Cmd2, Buffer, Length(Buffer));
  end;
  FLastResult := Result;
end;

procedure TWMDCCPinnacle.GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: AnsiString);
var
  TC: String;
  SaveCurrentTC: String;
  SaveStateStatus: TPortStateStatus;

  function GetTC(ABuffer: AnsiString): String;
  var
    Hour, Minute, Second, Frame: Word;
  begin
    Frame   := BCDToInt(Ord(ABuffer[2]));
    Second  := BCDToInt(Ord(ABuffer[3]));
    Minute  := BCDToInt(Ord(ABuffer[4]));
    Hour    := BCDToInt(Ord(ABuffer[5]));

    Result := EncodeTimeCode(Hour, Minute, Second, Frame);
  end;

  function GetPortStatus(ABuffer: AnsiString): TPortStateStatus;
  begin
    ZeroMemory(@Result, SizeOf(TPortStateStatus));
    case Ord(ABuffer[1]) of
      $01:
        begin
          Result.Idle        := (Ord(ABuffer[2]) and $01) > 0;
          Result.Cue         := (Ord(ABuffer[2]) and $02) > 0;
          Result.PlayRecord  := (Ord(ABuffer[2]) and $04) > 0;
          Result.Still       := (Ord(ABuffer[2]) and $08) > 0;
          Result.Jog         := (Ord(ABuffer[2]) and $10) > 0;
          Result.Shuttle     := (Ord(ABuffer[2]) and $20) > 0;
          Result.PortBusy    := (Ord(ABuffer[2]) and $40) > 0;
          Result.CueDone     := (Ord(ABuffer[2]) and $80) > 0;
        end;
    end;
  end;
begin
  inherited;

  if ABuffer = '' then exit;

  // Pinnacle Event
  if (ACmd1 = $00) and (ACmd2 = $60) then
  begin
    case ACmd3 of
      $01:  // Time Code Changed
        begin
//          TC := GetTC(ABuffer);
          SaveCurrentTC := FCurrentTC;
          FCurrentTC := GetTC(ABuffer);

          if Assigned(FOnTimeCodeChanged) then
          begin
            if SaveCurrentTC <> FCurrentTC then
            begin
              FOnTimeCodeChanged(Self, FCurrentTC);
            end;
          end;
        end;
      $02:  // Status Sense Changed
        begin
//          PortStateStatus := GetPortStatus(ABuffer);

          SaveStateStatus := FPortStateStatus;
          FPortStateStatus := GetPortStatus(ABuffer);

          if Assigned(FOnStatusChanged) then
            if (SaveStateStatus.Idle <> FPortStateStatus.Idle) or
               (SaveStateStatus.Cue <> FPortStateStatus.Cue) or
               (SaveStateStatus.PlayRecord <> FPortStateStatus.PlayRecord) or
               (SaveStateStatus.Still <> FPortStateStatus.Still) or
               (SaveStateStatus.Jog <> FPortStateStatus.Jog) or
               (SaveStateStatus.Shuttle <> FPortStateStatus.Shuttle) or
               (SaveStateStatus.PortBusy <> FPortStateStatus.PortBusy) or
               (SaveStateStatus.CueDone <> FPortStateStatus.CueDone) then
              FOnStatusChanged(Self, FPortStateStatus);
        end;
    end;
    exit;
  end;

  if ACmd1 <> $30 then exit;

  if (ACmd2 in [$10, $20, $A0]) and not ((ACmd2 = $00) and (ACmd3 <> $11)) then
  begin
    FLastResult := Ord(ABuffer[1]);
    if Ord(ABuffer[1]) <> 0 then FLastErrorCode := PAnsiCharToInt(@ABuffer[2])
    else FLastErrorCode := 0;
  end
  else
  begin
    FLastResult := 0;
    FLastErrorCode := 0;
  end;

  case ACmd2 of
    $00:
      case ACmd3 of
        $01: ;
        $11: DeviceTypeNameEvent(ABuffer);
      end;
      
    $80:
      case ACmd3 of
        $14: ;
        $15: ;
        $16: ;
      end;

    $10:
      case ACmd3 of
        $00: ;
        $01: ;
        $02: ;
        $04: ;
        $05: ;
        $06: ;
        $07: ;
        $08: ;
      end;

    $20:
      case ACmd3 of
        $21: ;
        $22: ;
        $29: ;
        $2B: ;
        $30: ;
        $31: ;
        $3B: ;
        $3D: ;
        $3F: ;
        $40: ;
        $41: ;
        $42: ;
        $65: ;
        $70: ;
        $71: ;
        $72: ;
        $73: ;
        $78: ;
        $79: ;
        $7A: ;
      end;

    $A0:
      case ACmd3 of
        $1D: ;
        $1F: ;
        $23: ;
        $24: ;
        $25: ;
        $26: ;
        $27: ;
        $2A: ;
        $2C: ;
        $50: ;
        $52: ;
        $53: ;
        $60: ;
        $61: ;
        $62: ;
        $63: ;
        $64: ;
        $74: ;
        $75: ;
        $76: ;
        $77: ;
        $7F: ;
      end;

    $30:
      case ACmd3 of
        $81: OpenEvent(ABuffer);
        $82: NextEvent(ABuffer);
        $85: PortStatusEvent(ABuffer);
        $86: PositionRequestEvent(ABuffer);
        $88: DeviceTypeEvent(ABuffer);
        $90: SystemStatusEvent(ABuffer);
        $17: CompressSettingsEvent(ABuffer);
        $A3: DecoderSettingsEvent(ABuffer);
        $E0: SoftwareRevisionQueryEvent(ABuffer);
        $E1: DecoderConfigurationQueryEvent(ABuffer);
        $E2: AudioFormatQueryEvent(ABuffer);
        $E3: UserInfoQueryEvent(ABuffer);
        $E4: UserInfoListEvent(ABuffer);
        $E5: EmbeddedAudioQueryEvent(ABuffer);
        $F2: MediaParametersQueryEvent(ABuffer);
        $F3: ParameterLimitsEvent(ABuffer);
        $F4: ParametersSupportedEvent(ABuffer);
        $F5: EncoderAutoStopQueryEvent(ABuffer);
        $76: DropFrameQueryEvent(ABuffer);
        $F7: AudioQueQueryEvent(ABuffer);
        $F8: VideoStandardQueryEvent(ABuffer);
        $F9: GenLockModeQueryEvent(ABuffer);
        $EA: SubcarrierAdjustQueryEvent(ABuffer);
        $8B: HorizontalSyncTimingQueryEvent(ABuffer);
        $FC: VerticalLineInfoQueryEvent(ABuffer);
        $FD: DiskStorageSizeEvent(ABuffer);
        $FE: ProtocolQueryEvent(ABuffer);
        $FF: AudioLevelEvent(ABuffer);
      end;

    $B0:
      case ACmd3 of
        $87: ActiveIDEvent(ABuffer);
        $91: ListEvent(ABuffer);
        $94: SizeEvent(ABuffer);
        $95: IDsAddedToMainArchiveEvent(ABuffer);
        $96: IDRequestEvent(ABuffer);
        $98: IDsAddedEvent(ABuffer);
        $99: IDsDeletedEvent(ABuffer);
        $EF: IDQueryEvent(ABuffer);
        $F0: IDInfoQueryEvent(ABuffer);
        $F1: IDByteCountEvent(ABuffer);
      end;
  end;
end;

procedure TWMDCCPinnacle.DeviceTypeNameEvent(ABuffer: AnsiString);
begin
  FDeviceTypeName := ABuffer;
end;

procedure TWMDCCPinnacle.OpenEvent(ABuffer: AnsiString);
begin
  if Ord(ABuffer[1]) <> 1 then FPortNumber := 0;
end;

procedure TWMDCCPinnacle.NextEvent(ABuffer: AnsiString);
var
  IDs, ID: String;
  IDLen: Integer;
begin
  FIDList.Clear;
  IDs := ABuffer;
  while Length(IDs) > 0 do
  begin
    IDLen := Ord(IDs[1]);
    ID := System.Copy(IDs, 2, IDLen);
    FIDList.Add(ID);

    IDs := System.Copy(IDs, IDLen + 2, Length(IDs));
  end;
end;

procedure TWMDCCPinnacle.PortStatusEvent(ABuffer: AnsiString);
begin
  case Ord(ABuffer[1]) of
    $01:
      begin
        ZeroMemory(@FPortStateStatus, SizeOf(TPortStateStatus));
        FPortStateStatus.Idle        := (Ord(ABuffer[2]) and $01) > 0;
        FPortStateStatus.Cue         := (Ord(ABuffer[2]) and $02) > 0;
        FPortStateStatus.PlayRecord  := (Ord(ABuffer[2]) and $04) > 0;
        FPortStateStatus.Still       := (Ord(ABuffer[2]) and $08) > 0;
        FPortStateStatus.Jog         := (Ord(ABuffer[2]) and $10) > 0;
        FPortStateStatus.Shuttle     := (Ord(ABuffer[2]) and $20) > 0;
        FPortStateStatus.PortBusy    := (Ord(ABuffer[2]) and $40) > 0;
        FPortStateStatus.CueDone     := (Ord(ABuffer[2]) and $80) > 0;
      end;
    $02, $42:
      begin
        ZeroMemory(@PortStateStatus, SizeOf(TPortStateStatus));
        FPortSystemStatus.IDsAdded           := (Ord(ABuffer[2]) and $02) > 0;
        FPortSystemStatus.IDsDeleted         := (Ord(ABuffer[2]) and $04) > 0;
        FPortSystemStatus.IDsAddedToPeerArch := (Ord(ABuffer[2]) and $08) > 0;

        if Ord(ABuffer[1]) = $42 then FPortSystemStatus.NoTimeCode := (Ord(ABuffer[3]) and $01) > 0
        else FPortSystemStatus.NoTimeCode := False;
      end;
    $04:
      begin
        ZeroMemory(@FPortErrorStatus, SizeOf(TPortErrorStatus));
        FPortErrorStatus.SystemError         := (Ord(ABuffer[2]) and $01) > 0;
        FPortErrorStatus.IllegalValue        := (Ord(ABuffer[2]) and $02) > 0;
        FPortErrorStatus.InvalidPort         := (Ord(ABuffer[2]) and $04) > 0;
        FPortErrorStatus.WrongPortType       := (Ord(ABuffer[2]) and $08) > 0;
        FPortErrorStatus.PortLocked          := (Ord(ABuffer[2]) and $10) > 0;
        FPortErrorStatus.NotEnoughDiskSpace  := (Ord(ABuffer[2]) and $20) > 0;
        FPortErrorStatus.CmdWhileBusy        := (Ord(ABuffer[2]) and $40) > 0;
        FPortErrorStatus.NotSupported        := (Ord(ABuffer[2]) and $80) > 0;

        FPortErrorStatus.InvalidID           := (Ord(ABuffer[3]) and $01) > 0;
        FPortErrorStatus.IDNotFound          := (Ord(ABuffer[3]) and $02) > 0;
        FPortErrorStatus.IDAleadyExists      := (Ord(ABuffer[3]) and $04) > 0;
        FPortErrorStatus.IDStillRecording    := (Ord(ABuffer[3]) and $08) > 0;
        FPortErrorStatus.IDCuedOrPlaying     := (Ord(ABuffer[3]) and $10) > 0;
        FPortErrorStatus.XFerFailed          := (Ord(ABuffer[3]) and $20) > 0;
        FPortErrorStatus.XFerComplete        := (Ord(ABuffer[3]) and $40) > 0;
        FPortErrorStatus.IDDeleteProtected   := (Ord(ABuffer[3]) and $80) > 0;

        FPortErrorStatus.NotInCueState       := (Ord(ABuffer[4]) and $01) > 0;
        FPortErrorStatus.CueNotDone          := (Ord(ABuffer[4]) and $02) > 0;
        FPortErrorStatus.PortNotIdle         := (Ord(ABuffer[4]) and $04) > 0;
        FPortErrorStatus.PortActive          := (Ord(ABuffer[4]) and $08) > 0;
        FPortErrorStatus.PortIdle            := (Ord(ABuffer[4]) and $10) > 0;
        FPortErrorStatus.OperationFailed     := (Ord(ABuffer[4]) and $20) > 0;

        FPortErrorStatus.SystemReboot        := (Ord(ABuffer[4]) and $80) > 0;
      end;
    $08:
      begin
        ZeroMemory(@FPortSettings, SizeOf(TPortSettings));
        FPortSettings.Off        := (Ord(ABuffer[2]) and $01) > 0;
        FPortSettings.Composite  := (Ord(ABuffer[2]) and $02) > 0;
        FPortSettings.SVideo     := (Ord(ABuffer[2]) and $04) > 0;
        FPortSettings.YUV        := (Ord(ABuffer[2]) and $08) > 0;
        FPortSettings.D1         := (Ord(ABuffer[2]) and $10) > 0;
        FPortSettings.GPIEnabled := (Ord(ABuffer[2]) and $80) > 0;
      end;
    $10:
      begin
        ZeroMemory(@FPortSupportedMediaFormats, SizeOf(TPortSupportedMediaFormats));
        FPortSupportedMediaFormats.JPEG    := (Ord(ABuffer[2]) and $01) > 0;
        FPortSupportedMediaFormats.MPEG420 := (Ord(ABuffer[3]) and $01) > 0;
        FPortSupportedMediaFormats.MPEG422 := (Ord(ABuffer[4]) and $01) > 0;
      end;
  end;
end;

procedure TWMDCCPinnacle.PositionRequestEvent(ABuffer: AnsiString);
var
  Hour, Minute, Second, Frame: Word;
begin
  Frame   := BCDToInt(Ord(ABuffer[2]));
  Second  := BCDToInt(Ord(ABuffer[3]));
  Minute  := BCDToInt(Ord(ABuffer[4]));
  Hour    := BCDToInt(Ord(ABuffer[5]));

  case Ord(ABuffer[1]) of
    0: FRemainTC := EncodeTimeCode(Hour, Minute, Second, Frame);
    1: FCurrentTC := EncodeTimeCode(Hour, Minute, Second, Frame);
  end;
end;

procedure TWMDCCPinnacle.ActiveIDEvent(ABuffer: AnsiString);
var
  ActiveIDLen: Integer;
begin
  FIDActivate := Ord(ABuffer[1]) = 1;
  if FIDActivate then
  begin
    ActiveIDLen := Ord(ABuffer[2]);
    FActiveID   := System.Copy(ABuffer, 3, ActiveIDLen);
  end
  else FActiveID := '';
end;

procedure TWMDCCPinnacle.DeviceTypeEvent(ABuffer: AnsiString);
begin
  FDeviceTypeName := ABuffer;
end;

procedure TWMDCCPinnacle.SystemStatusEvent(ABuffer: AnsiString);
var
  Extended: Boolean;
  Hour1, Hour2, Hour, Minute, Second, Frame: Word;
begin
  case Ord(ABuffer[1]) of
    $01, $41:  // Storage Time Remaining
      begin
        Extended := (Ord(ABuffer[1]) = $41);
        if Extended then
        begin
          Frame   := BCDToInt(Ord(ABuffer[2]));
          Second  := BCDToInt(Ord(ABuffer[3]));
          Minute  := BCDToInt(Ord(ABuffer[4]));
          Hour    := BCDToInt(Ord(ABuffer[5])) +
                     BCDToInt(Ord(ABuffer[6])) * 100 +
                     BCDToInt(Ord(ABuffer[7])) * 10000;
          FStorageTimeTotal := EncodeTimeCode(Hour, Minute, Second, Frame, True);

          Frame   := BCDToInt(Ord(ABuffer[8]));
          Second  := BCDToInt(Ord(ABuffer[9]));
          Minute  := BCDToInt(Ord(ABuffer[10]));
          Hour    := BCDToInt(Ord(ABuffer[11])) +
                     BCDToInt(Ord(ABuffer[12])) * 100 +
                     BCDToInt(Ord(ABuffer[13])) * 10000;
          FStorageTimeAvailable := EncodeTimeCode(Hour, Minute, Second, Frame, True);
        end
        else
        begin
          Frame   := BCDToInt(Ord(ABuffer[2]));
          Second  := BCDToInt(Ord(ABuffer[3]));
          Minute  := BCDToInt(Ord(ABuffer[4]));
          Hour    := BCDToInt(Ord(ABuffer[5]));
          FStorageTimeTotal := EncodeTimeCode(Hour, Minute, Second, Frame);

          Frame   := BCDToInt(Ord(ABuffer[6]));
          Second  := BCDToInt(Ord(ABuffer[7]));
          Minute  := BCDToInt(Ord(ABuffer[8]));
          Hour    := BCDToInt(Ord(ABuffer[9]));
          FStorageTimeAvailable := EncodeTimeCode(Hour, Minute, Second, Frame);
        end;
      end;
    $02, $42:  // Number of IDs Stored
      begin
        Extended := (Ord(ABuffer[1]) = $42);
        if Extended then FNumberOfIDsStored := PAnsiCharToIntR(@ABuffer[2])
        else FNumberOfIDsStored := PAnsiCharToWordR(@ABuffer[2]);
      end;
    $04:  // Disk Status
      begin
        ZeroMemory(@FDiskStatus, SizeOf(TDiskStatus));
        FDiskStatus.DiskNearFull := (Ord(ABuffer[2]) and $01) > 0;
      end;
    $08:  // Sub System Status
      begin
        ZeroMemory(@FSubSystemStatus, SizeOf(TSubSystemStatus));
        FSubSystemStatus.PeerAvailable := (Ord(ABuffer[2]) and $01) > 0;

        FSubSystemStatus.LocalArchiveAvailable   := (Ord(ABuffer[3]) and $01) > 0;
        FSubSystemStatus.SystemArchiveAvailable  := (Ord(ABuffer[3]) and $02) > 0;
        FSubSystemStatus.LocalArchiveFull        := (Ord(ABuffer[3]) and $04) > 0;
        FSubSystemStatus.SystemArchiveFull       := (Ord(ABuffer[3]) and $08) > 0;
      end;
    $10:  // Standard Time
      begin
        Frame   := BCDToInt(Ord(ABuffer[2]));
        Second  := BCDToInt(Ord(ABuffer[3]));
        Minute  := BCDToInt(Ord(ABuffer[4]));
        Hour    := BCDToInt(Ord(ABuffer[5]));
        FStandardTime := EncodeTimeCode(Hour, Minute, Second, Frame);
      end;
    $20:  // Minimum Free Space Percentage
      begin
        FMinimumFreeSpacePercentage := Ord(ABuffer[2]);
      end;
  end;
end;

procedure TWMDCCPinnacle.ListEvent(ABuffer: AnsiString);
var
  IDs, ID: String;
  IDLen: Integer;
begin
  FIDRemainCount := PAnsiCharToWordR(@ABuffer[1]);

  FIDList.Clear;
  IDs := TrimRight(System.Copy(ABuffer, 3, Length(ABuffer)));
  while Length(IDs) > 0 do
  begin
    IDLen := Ord(IDs[1]);
    ID := System.Copy(IDs, 2, IDLen);
    FIDList.Add(ID);

    IDs := System.Copy(IDs, IDLen + 2, Length(IDs));
  end;
end;

procedure TWMDCCPinnacle.SizeEvent(ABuffer: AnsiString);
var
  Hour, Minute, Second, Frame: Word;
begin
  Frame   := BCDToInt(Ord(ABuffer[1]));
  Second  := BCDToInt(Ord(ABuffer[2]));
  Minute  := BCDToInt(Ord(ABuffer[3]));
  Hour    := BCDToInt(Ord(ABuffer[4]));
  FDurationTC := EncodeTimeCode(Hour, Minute, Second, Frame);
end;

procedure TWMDCCPinnacle.IDsAddedToMainArchiveEvent(ABuffer: AnsiString);
var
  IDs, ID: String;
  IDLen: Integer;
begin
  FIDRemainCount := PAnsiCharToWordR(@ABuffer[1]);

  FIDList.Clear;
  IDs := System.Copy(ABuffer, 3, Length(ABuffer));
  while Length(IDs) > 0 do
  begin
    IDLen := Ord(IDs[1]);
    ID := System.Copy(IDs, 2, IDLen);
    FIDList.Add(ID);

    IDs := System.Copy(IDs, IDLen + 2, Length(IDs));
  end;
end;

procedure TWMDCCPinnacle.IDRequestEvent(ABuffer: AnsiString);
begin
  ZeroMemory(@FIDRequest, SizeOf(TIDRequest));
  FIDRequest.InDisk            := (Ord(ABuffer[1]) and $01) > 0;
  FIDRequest.InMarkedForXFer   := (Ord(ABuffer[1]) and $02) > 0;
  FIDRequest.InRemoteSystem    := (Ord(ABuffer[1]) and $04) > 0;
  FIDRequest.DeleteProtected   := (Ord(ABuffer[1]) and $08) > 0;
  FIDRequest.InArchive         := (Ord(ABuffer[1]) and $10) > 0;
  FIDRequest.ArchivePending    := (Ord(ABuffer[1]) and $20) > 0;
  FIDRequest.InXFer            := (Ord(ABuffer[1]) and $40) > 0;
  FIDRequest.OperationPending  := (Ord(ABuffer[1]) and $80) > 0;
end;

procedure TWMDCCPinnacle.CompressSettingsEvent(ABuffer: AnsiString);
begin
  case Ord(ABuffer[1]) of
    $02:  // Audio Sample Rate & Mode
      begin
        case Ord(ABuffer[2]) of
          $01: FAudioSampleRate := sr32000;
          $02: FAudioSampleRate := sr44100;
          $04: FAudioSampleRate := sr48000;
          else FAudioSampleRate := srUnKnown;
        end;

        case Ord(ABuffer[3]) of
          $01: FAudioSampleMode := smStereo;
          $02: FAudioSampleMode := smDual;
          $04: FAudioSampleMode := smJoint;
          $08: FAudioSampleMode := smMono;
          else FAudioSampleMode := smUnKnown;
        end;
      end;
    $04:  // System Bit Rate
      begin
        FSystemBitRate := PAnsiCharToIntR(@ABuffer[2]);
      end;
    $08:  // Video Bit Rate
      begin
        FVideoBitRate := PAnsiCharToWordR(@ABuffer[2]);
      end;
    $10:  // Audio Bit Rate
      begin
        FAudioBitRate := PAnsiCharToWordR(@ABuffer[2]);
      end;
    $20:  // Video Standard & Resolution
      begin
        case Ord(ABuffer[2]) of
          $00: FVideoStandard := vsNTSC;
          $01: FVideoStandard := vsPAL;
          else FVideoStandard := vsNTSC;
        end;

        FHorizontalResolution := PAnsiCharToWordR(@ABuffer[3]);
        FVerticalResolution   := PAnsiCharToWordR(@ABuffer[5]);
      end;
    $40:  // Closed Caption
      begin
        FClosedCaption := Ord(ABuffer[2]) = $01;
      end;
  end;
end;

procedure TWMDCCPinnacle.IDsAddedEvent(ABuffer: AnsiString);
var
  IDs, ID: String;
  IDLen: Integer;
begin
  FIDRemainCount := PAnsiCharToWordR(@ABuffer[1]);

  FIDList.Clear;
  IDs := System.Copy(ABuffer, 3, Length(ABuffer));
  while Length(IDs) > 0 do
  begin
    IDLen := Ord(IDs[1]);
    ID := System.Copy(IDs, 2, IDLen);
    FIDList.Add(ID);

    IDs := System.Copy(IDs, IDLen + 2, Length(IDs));
  end;
end;

procedure TWMDCCPinnacle.IDsDeletedEvent(ABuffer: AnsiString);
var
  IDs, ID: String;
  IDLen: Integer;
begin
  FIDRemainCount := PAnsiCharToWordR(@ABuffer[1]);

  FIDList.Clear;
  IDs := System.Copy(ABuffer, 3, Length(ABuffer));
  while Length(IDs) > 0 do
  begin
    IDLen := Ord(IDs[1]);
    ID := System.Copy(IDs, 2, IDLen);
    FIDList.Add(ID);

    IDs := System.Copy(IDs, IDLen + 2, Length(IDs));
  end;
end;

procedure TWMDCCPinnacle.DecoderSettingsEvent(ABuffer: AnsiString);
begin
  case Ord(ABuffer[1]) of
    $20:  // Video Standard
      begin
        case Ord(ABuffer[2]) of
          $00: FVideoStandard := vsNTSC;
          $01: FVideoStandard := vsPAL;
          else FVideoStandard := vsNTSC;
        end;
      end;
  end;
end;

procedure TWMDCCPinnacle.SoftwareRevisionQueryEvent(ABuffer: AnsiString);
begin
  FSoftwareRevision := ABuffer;
end;

procedure TWMDCCPinnacle.DecoderConfigurationQueryEvent(ABuffer: AnsiString);
begin
  ZeroMemory(@FDecoderConfiguration, SizeOf(TDecoderConfiguration));
  FDecoderConfiguration.LastFrame  := (Ord(ABuffer[4]) and $01) > 0;
  FDecoderConfiguration.EOF        := (Ord(ABuffer[4]) and $02) > 0;
  FDecoderConfiguration.IreSetup   := (Ord(ABuffer[4]) and $04) > 0;
end;

procedure TWMDCCPinnacle.AudioFormatQueryEvent(ABuffer: AnsiString);
begin
  FAudioFormat := Ord(ABuffer[1]);
  FAudioValue  := Ord(ABuffer[2]);
end;

procedure TWMDCCPinnacle.UserInfoQueryEvent(ABuffer: AnsiString);
begin
  FUserInfoValue := ABuffer;
end;

procedure TWMDCCPinnacle.UserInfoListEvent(ABuffer: AnsiString);
begin
  FUserInfoRemainCount := PAnsiCharToWordR(@ABuffer[1]);
  FUserInfoKeyWord     := System.Copy(ABuffer, 3, Length(ABuffer));
end;

procedure TWMDCCPinnacle.EmbeddedAudioQueryEvent(ABuffer: AnsiString);
begin
  FEmbeddedAudio := Ord(ABuffer[1]) = $01;
end;

procedure TWMDCCPinnacle.IDQueryEvent(ABuffer: AnsiString);
begin
  ZeroMemory(@FIDRequest, SizeOf(TIDRequest));
  FIDRequest.InDisk            := (Ord(ABuffer[1]) and $01) > 0;
  FIDRequest.InMarkedForXFer   := (Ord(ABuffer[1]) and $02) > 0;
  FIDRequest.InRemoteSystem    := (Ord(ABuffer[1]) and $04) > 0;
  FIDRequest.DeleteProtected   := (Ord(ABuffer[1]) and $08) > 0;
  FIDRequest.InArchive         := (Ord(ABuffer[1]) and $10) > 0;
  FIDRequest.ArchivePending    := (Ord(ABuffer[1]) and $20) > 0;
  FIDRequest.InXFer            := (Ord(ABuffer[1]) and $40) > 0;
  FIDRequest.OperationPending  := (Ord(ABuffer[1]) and $80) > 0;
end;

procedure TWMDCCPinnacle.IDInfoQueryEvent(ABuffer: AnsiString);
var
  Hour, Minute, Second, Frame: Word;
begin
  case Ord(ABuffer[1]) of
    $01:  // Video Attributes
      begin
        ZeroMemory(@FVideoAttributes, SizeOf(TVideoAttributes));
        // Media Standard
        case Ord(ABuffer[2]) of
          $00: FVideoAttributes.MediaStandard := vsNTSC;
          $01: FVideoAttributes.MediaStandard := vsPAL;
          else FVideoAttributes.MediaStandard := vsNTSC;
        end;
        // Media Format
        case Ord(ABuffer[3]) of
          $02: FVideoAttributes.MediaFormat := vfMpeg420;
          $03: FVideoAttributes.MediaFormat := vfMpeg422;
          else FVideoAttributes.MediaFormat := vfMpeg420;
        end;
        // Media Sub Format
        case Ord(ABuffer[4]) of
          $00: FVideoAttributes.MediaSubFormat := vfsGopIBP;
          $01: FVideoAttributes.MediaSubFormat := vfsGopIB;
          $02: FVideoAttributes.MediaSubFormat := vsfGopIOnly;
          else FVideoAttributes.MediaSubFormat := vfsGopIBP;
        end;
      end;
    $02:  // Encode System Bit Rate
      begin
        FEncodeRates := Ord(ABuffer[2]);
      end;
    $04:  // TimeCode Info
      begin
        Frame   := BCDToInt(Ord(ABuffer[2]));
        Second  := BCDToInt(Ord(ABuffer[3]));
        Minute  := BCDToInt(Ord(ABuffer[4]));
        Hour    := BCDToInt(Ord(ABuffer[5]));
        FStartTC := EncodeTimeCode(Hour, Minute, Second, Frame, True);

        Frame   := BCDToInt(Ord(ABuffer[6]));
        Second  := BCDToInt(Ord(ABuffer[7]));
        Minute  := BCDToInt(Ord(ABuffer[8]));
        Hour    := BCDToInt(Ord(ABuffer[9]));
        FDurationTC := EncodeTimeCode(Hour, Minute, Second, Frame, True);
      end;
    $08:  // Audio Info
      begin
        FIDAudioFormat1 := Ord(ABuffer[2]);
        FIDAudioValue1  := Ord(ABuffer[3]);
        FIDAudioFormat2 := Ord(ABuffer[4]);
        FIDAudioValue2  := Ord(ABuffer[5]);
        FIDAudioFormat3 := Ord(ABuffer[6]);
        FIDAudioValue3  := Ord(ABuffer[7]);
      end;
  end;
end;

procedure TWMDCCPinnacle.IDByteCountEvent(ABuffer: AnsiString);
begin
  FCurrentByteCount := PAnsiCharToIntR(@ABuffer[1]);
  FFinalByteCount   := PAnsiCharToIntR(@ABuffer[5]);
end;

procedure TWMDCCPinnacle.MediaParametersQueryEvent(ABuffer: AnsiString);
begin
  FParameter := Byte(ABuffer[1]);
end;

procedure TWMDCCPinnacle.ParameterLimitsEvent(ABuffer: AnsiString);
begin
  FParameterLimit := ABuffer;
end;

procedure TWMDCCPinnacle.ParametersSupportedEvent(ABuffer: AnsiString);
begin
  FParameterSupported := Ord(ABuffer[1]) = 1;
end;

procedure TWMDCCPinnacle.EncoderAutoStopQueryEvent(ABuffer: AnsiString);
begin
  FEncoderAutoStop := Ord(ABuffer[1]) = 1;
end;

procedure TWMDCCPinnacle.DropFrameQueryEvent(ABuffer: AnsiString);
begin
  FDropFrame := Ord(ABuffer[1]) = 1;
end;

procedure TWMDCCPinnacle.AudioQueQueryEvent(ABuffer: AnsiString);
begin
  case Ord(ABuffer[1]) of
    $00: FAudioQueMode := aqOFF;
    $0C: FAudioQueMode := aqPausedFrameAfter30;
    $1C: FAudioQueMode := aqPausedFrameBefore30;
    $22: FAudioQueMode := aqPausedFrameAfter100;
    $A2: FAudioQueMode := aqPausedFrameBefore100;
    else FAudioQueMode := aqOFF;
  end;
  FAudioQueContinued := (Ord(ABuffer[2]) = 1);
end;

procedure TWMDCCPinnacle.VideoStandardQueryEvent(ABuffer: AnsiString);
begin
  case Ord(ABuffer[1]) of
    $00: FVideoStandard := vsNTSC;
    $01: FVideoStandard := vsPAL;
    else FVideoStandard := vsNTSC;
  end;
end;

procedure TWMDCCPinnacle.GenLockModeQueryEvent(ABuffer: AnsiString);
begin
  FGenLockMode := Ord(ABuffer[1]) = 1;
end;

procedure TWMDCCPinnacle.SubcarrierAdjustQueryEvent(ABuffer: AnsiString);
begin
  FBurstPhase := PAnsiCharToSmallIntR(@ABuffer[1]) div 10;
  FHuePhase   := PAnsiCharToSmallIntR(@ABuffer[3]) div 10;
end;

procedure TWMDCCPinnacle.HorizontalSyncTimingQueryEvent(ABuffer: AnsiString);
begin
  FHorizontalSyncTiming := Ord(ABuffer[1]);
end;

procedure TWMDCCPinnacle.VerticalLineInfoQueryEvent(ABuffer: AnsiString);
begin
  FVerticalLine  := Ord(ABuffer[1]);
  FVerticalField := Ord(ABuffer[2]);
end;

procedure TWMDCCPinnacle.DiskStorageSizeEvent(ABuffer: AnsiString);
begin
  FDiskTotal     := PAnsiCharToIntR(@ABuffer[1]);
  FDiskAvailable := PAnsiCharToIntR(@ABuffer[5]);
end;

procedure TWMDCCPinnacle.ProtocolQueryEvent(ABuffer: AnsiString);
begin
  case Ord(ABuffer[1]) of
    $00: FPortProtocol := ppNotSelectedPort;
    $01: FPortProtocol := ppLouth;
    $02: FPortProtocol := ppOdetics;
    else FPortProtocol := ppNotSelectedPort;
  end;
end;

procedure TWMDCCPinnacle.AudioLevelEvent(ABuffer: AnsiString);
begin
  FAudioLevel := Ord(ABuffer[1]);
end;

{ System Control 0X.XX }

function TWMDCCPinnacle.SetProtocol(PortProtocol: TPortProtocol; Continue: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  case PortProtocol of
    ppLouth: Buffer := AnsiChar(1);
    ppOdetics: Buffer := AnsiChar(2);
    else MessageDlg('Value must be Louth or Odetics.', mtError, [mbOk], 0);
  end;

  case Continue of
    True: Buffer := Buffer + AnsiChar(1);
    False: Buffer := Buffer + AnsiChar(0);
  end;

  Result := TransmitCommand($00, $01, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetDeviceTypeName: Integer;
begin
  FDeviceTypeName := '';
  Result := TransmitCommand($00, $11, '', 0);
end;

function TWMDCCPinnacle.ArchiveDelete(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($80, $14, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.DeleteProtect(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($80, $15, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.DeleteUnProtect(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($80, $16, Buffer, Length(Buffer));
end;

{ Immediate Command 1X.XX }

function TWMDCCPinnacle.Stop: Integer;
begin
  Result := TransmitCommand($10, $00, '', 0);
end;

function TWMDCCPinnacle.Play: Integer;
begin
  Result := TransmitCommand($10, $01, '', 0);
end;

function TWMDCCPinnacle.Rec: Integer;
begin
  Result := TransmitCommand($10, $02, '', 0);
end;

function TWMDCCPinnacle.Pause: Integer;
begin
  Result := TransmitCommand($10, $04, '', 0);
end;

function TWMDCCPinnacle.Step: Integer;
begin
  Result := TransmitCommand($10, $05, '', 0);
end;

function TWMDCCPinnacle.Continue: Integer;
begin
  Result := TransmitCommand($10, $06, '', 0);
end;

function TWMDCCPinnacle.Jog(Value: Integer): Integer;
var
  Buffer: AnsiString;
begin
  case Value of
    -128..127: Buffer := AnsiChar(Value);
    -32768..-129, 128..32767: Buffer := IntToAnsiStringR2(Value);
    -8388608..-32769, 32768..8388607: Buffer := IntToAnsiStringR3(Value);
    else Buffer := IntToAnsiStringR(Value);
  end;
  Result := TransmitCommand($10, $07, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.Shuttle(Value: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := IntToAnsiStringR3(Value);
  Result := TransmitCommand($10, $08, Buffer, Length(Buffer));
end;

{ Preset/Select Commands }

function TWMDCCPinnacle.IDRename(SourceID, TargetID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(SourceID)) + SourceID +
            AnsiChar(Length(TargetID)) + TargetID;
  Result := TransmitCommand($A0, $1D, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.NewCopy(SourceID, TargetID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(SourceID)) + SourceID +
            AnsiChar(Length(TargetID)) + TargetID;
  Result := TransmitCommand($A0, $1F, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.ClosePort(PortNumber: Integer): Integer;
var
  Port: Integer;
  Buffer: AnsiString;
begin
  if PortNumber < 0 then Port := 128 + Abs(PortNumber)
  else Port := PortNumber;

  Buffer := AnsiChar(Port);
  Result := TransmitCommand($20, $21, Buffer, 1);
end;

function TWMDCCPinnacle.SelectPort(PortNumber: Integer): Integer;
var
  Port: Integer;
  Buffer: AnsiString;
begin
  if PortNumber < 0 then Port := 128 + Abs(PortNumber)
  else Port := PortNumber;

  Buffer := AnsiChar(Port);
  Result := TransmitCommand($21, $22, Buffer, 1);
end;

function TWMDCCPinnacle.RecordCue(ID: String; DurationTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := AnsiChar(Length(ID)) + ID;

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($A0, $23, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.PlayCue(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $24, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.PlayCueWithData(ID, StartTC, DurationTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := AnsiChar(Length(ID)) + ID;

  DecodeTimeCode(StartTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($A0, $25, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.IDDelete(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $26, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.MarkArchiveGet(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $27, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.DiskClear: Integer;
begin
  Result := TransmitCommand($20, $29, '', 0);
end;

function TWMDCCPinnacle.ArchivePut(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $2A, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.SetMinimumFreeSpace(Percent: Integer): Integer;
var
  Buffer: AnsiString;
begin
  // Free Space Percent 1 Byte
  Buffer := AnsiChar(Percent);
  Result := TransmitCommand($20, $2B, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.RecordCueWithData(ID, StartTC, DurationTC: String): Integer; 
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := AnsiChar(Length(ID)) + ID;

  DecodeTimeCode(StartTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($A0, $2C, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.Preset: Integer;
begin
  Result := TransmitCommand($20, $30, '', 0);
end;

function TWMDCCPinnacle.SetSystemBitRate(BitRate: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := IntToAnsiStringR(BitRate);
  Result := TransmitCommand($20, $31, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.SetVideoStandard(Value: TVideoStandard): Integer;
var
  Buffer: AnsiString;
begin
  // NTSC = 0, PAL = 1
  if Value = vsNTSC then Buffer := AnsiChar($00)
  else Buffer := AnsiChar($01);
  Result := TransmitCommand($20, $3D, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.SetVerticalLineInfo(Nbr, Line, Field: Integer): Integer;
var
  Buffer: AnsiString;
begin
  // NBR = 1~6
  // LINE = 0, 7~22
  // FIELD = 1, 2
  Buffer := AnsiChar(Nbr) + AnsiChar(Line) + AnsiChar(Field);
  Result := TransmitCommand($20, $3F, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.SetGPI(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  // GPI Disable = 0, GPI Enable = 1
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);
  Result := TransmitCommand($20, $40, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.SetSubcarrierAdjust(BurstPhase, HuePhase: SmallInt): Integer;
var
  Buffer: AnsiString;
begin
  // BURST PHASE = -1800~1800
  // HUE PHASE = -1800~1800
  Buffer := SmallIntToAnsiStringR(BurstPhase * 10) + SmallIntToAnsiStringR(HuePhase * 10);
  Result := TransmitCommand($20, $41, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.SetHorizontalSyncTiming(Value: Integer): Integer;
var
  Buffer: AnsiString;
begin
  // Horizontal Sync Offset = 0~8191
  Buffer := AnsiChar(Value);
  Result := TransmitCommand($20, $42, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.LouthCopy(SourceID: String; SourceNode, TargetNode: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(SourceID)) + SourceID + AnsiChar(SourceNode) + AnsiChar(TargetNode);
  Result := TransmitCommand($A0, $50, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.CopyTerminate(TargetNode: Byte; ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(TargetNode) + AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $52, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.Copy(SourceNode: Byte; SourceID: String; BitMask, TargetNode: Byte; TargetID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(SourceNode) + AnsiChar(Length(SourceID)) + SourceID +
            AnsiChar(BitMask) +
            AnsiChar(TargetNode) + AnsiChar(Length(TargetID)) + TargetID;
  Result := TransmitCommand($A0, $53, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.UserInfoOpen(Mode: Byte; ID: String): Integer;
var
  Buffer: AnsiString;
begin
  // Mode Read = 1, Write = 2, Read/Write = 3
  Buffer := AnsiChar(Mode) + AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $60, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.UserInfoClose: Integer;
begin
  Result := TransmitCommand($A0, $61, '', 0);
end;

function TWMDCCPinnacle.UserInfoAdd(KeyWord, Value: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(KeyWord)) + KeyWord +
            AnsiChar(Length(Value)) + Value;
  Result := TransmitCommand($A0, $62, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.UserInfoModify(KeyWord, Value: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(KeyWord)) + KeyWord +
            AnsiChar(Length(Value)) + Value;
  Result := TransmitCommand($A0, $63, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.UserInfoDelete(KeyWord: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(KeyWord)) + KeyWord;
  Result := TransmitCommand($A0, $64, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.SetEmbeddedAudio(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  // Disable = 0, Enable = 1
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);
  Result := TransmitCommand($20, $65, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.PlayCueWithFrame(ID: String; Position, Duration: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID +
            IntToAnsiString(Position) +
            IntToAnsiString(Duration);

  Result := TransmitCommand($A0, $66, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.OutputProgramID(ProgramID: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := IntToAnsiString2(ProgramID);

  Result := TransmitCommand($20, $67, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.SetGenLockMode(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  // OFF = 0, ON = 1
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);
  Result := TransmitCommand($20, $70, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.SetDecoderConfiguration(Value: Integer): Integer;
var
  Buffer: AnsiString;
begin
  // Last frame fades to black = 0, Last frame freezes unless stopped off = 1
  Buffer := IntToAnsiString(Value);
  Result := TransmitCommand($20, $71, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.SetDropFrame(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  // None Drop Frame = 0, Drop Frame = 1
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);
  Result := TransmitCommand($20, $72, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.SetEncoderAutoStop(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  // Auto Stop Disable = 0, Enable = 1
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);
  Result := TransmitCommand($20, $73, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.TimeDelayRecordCue(ID, DurationTC, MaxTimeTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := AnsiChar(Length(ID)) + ID;

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  DecodeTimeCode(MaxTimeTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($A0, $74, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.TimeDelayRecordCueWithData(ID, StartTC, DurationTC, MaxTimeTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := AnsiChar(Length(ID)) + ID;

  DecodeTimeCode(StartTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  DecodeTimeCode(MaxTimeTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($A0, $75, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.TimeDelay(ID: String; DecoderPort: Integer; TimeDelayTC, MarkInTC, DurationTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := AnsiChar(Length(ID)) + ID + AnsiChar(DecoderPort);

  DecodeTimeCode(TimeDelayTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  DecodeTimeCode(MarkInTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($A0, $76, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.CancelTimeDelay(ID: String; DecoderPort: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID + AnsiChar(DecoderPort);
  Result := TransmitCommand($A0, $77, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.AudioCue(Value1, Value2: Byte): Integer; 
var
  Buffer: AnsiString;
begin
  // Value1
  // 0 = audio cueing off.
  // 12 = play the 1/3 sec. of audio after the paused frame
  // -12 = play the 1/3 sec. of audio before the paused frame
  // 34 = play the 1 sec. of audio after the paused frame
  // -34 = play the 1 sec. of audio before the paus ed frame

  // Value2
  // Audio Cue Continuously = 1, only play it once = 0
  Buffer := AnsiChar(Value1) + AnsiChar(Value2);
  Result := TransmitCommand($20, $78, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.SetMediaParameters(Cmd, Parameter: Byte): Integer;
var
  Buffer: AnsiString;
begin
  // CMD	PARAMETER	    OPT PARAM	  DESCRIPTION
  // 0	  0		                      Clear all intermediate settings since the last set
  //                                (MPRM 255.0) command.
  // 1	  Media Format		          Media Formats: 2 = Mpeg420.3 = Mpeg 422
  // 2	  Media Subformat           For Mpeg formats: Subformat 0=IBP.1 =IB.2=1 only
  // 255	0		                      Check and set the intermediate parameters entered.
  Buffer := AnsiChar(Cmd) + AnsiChar(Parameter);
  Result := TransmitCommand($20, $79, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.SetAudioFormat(PairID, Format, Value: Byte): Integer;
var
  Buffer: AnsiString;
begin
  // FORMAT	  VALUE	  DESCRIPTION
  // 0	      0	      Audio OFF.
  // 1	      1	      MPEG L2(Musicam): 256,000bps (default)
  // 1	      2	      MPEG L2(Musicam): 384,000bps
  // 2	      0	      AC3 640Kb/s
  // 3	      1	      Uncompressed audio: 16 bit @ 48kHz
  // 3	      2	      Uncompressed audio: 20 bit @ 48kHz
  // 4	      1	      Data:  16 bit @ 48kHz.
  // 4	      2	      Data:  20 bit @ 48kHz.
  Buffer := AnsiChar(PairID) + AnsiChar(Format) + AnsiChar(Value);
  Result := TransmitCommand($20, $7A, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.SetStartOfClip(ID, StartTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := AnsiChar(Length(ID)) + ID;

  DecodeTimeCode(StartTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($A0, $7F, Buffer, Length(Buffer));
end;

{ Sense Queries }

function TWMDCCPinnacle.Open(PortNumber: Integer; LockMode: Byte): Integer;
var
  Port: Integer;
  Buffer: AnsiString;
begin
  FPortNumber := PortNumber;
  
  if PortNumber < 0 then Port := 128 + Abs(PortNumber)
  else Port := PortNumber;

  Buffer := AnsiChar(Port) + AnsiChar(LockMode);
  Result := TransmitCommand($30, $01, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetNext(Count: Integer): Integer;
begin
  if FIDList = nil then exit;
  FIDList.Clear;

  Result := TransmitCommand($B0, $02, '', 0);
end;

// PortStatus 1
{function TWMDCCPinnacle.GetLastStatus(var PortStateStatus: TPortStateStatusValue; var PortSystemStatus: TPortSystemStatus): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
end; }

function TWMDCCPinnacle.GetPortStateStatus: Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FPortStateStatus, SizeOf(TPortStateStatus));

  Buffer := AnsiChar($01);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));
end;

// PortStatus 2, 7
function TWMDCCPinnacle.GetPortSystemStatus(Extended: Boolean = True): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FPortSystemStatus, SizeOf(TPortSystemStatus));

  if Extended then Buffer := AnsiChar($42)
  else Buffer := AnsiChar($02);

  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetPortErrorStatus: Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FPortErrorStatus, SizeOf(TPortErrorStatus));

  Buffer := AnsiChar($04);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));
end;

// PortStatus 4
function TWMDCCPinnacle.GetPortSettings: Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FPortSettings, SizeOf(TPortSettings));

  Buffer := AnsiChar($08);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));
end;

// PortStatus 5
function TWMDCCPinnacle.GetPortSupportedMediaFormats: Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FPortSupportedMediaFormats, SizeOf(TPortSupportedMediaFormats));

  Buffer := AnsiChar($10);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetPositionRequest(PositionType: TPositionType): Integer;
var
  Buffer: AnsiString;
begin
  case PositionType of
    ptRemain: FRemainTC := IDLE_TIMECODE;
    ptCurrent: FCurrentTC := IDLE_TIMECODE;
  end;


  case PositionType of
    ptRemain: Buffer := AnsiChar($00);
    ptCurrent: Buffer := AnsiChar($01);
    else Buffer := AnsiChar($00);
  end;

  Result := TransmitCommand($30, $06, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetActiveID: Integer;
begin
  FIDActivate := False;
  FActiveID := '';
  
  Result := TransmitCommand($B0, $07, '', 0);
end;

function TWMDCCPinnacle.GetDeviceType: Integer;
begin
  FDeviceTypeName := '';

  Result := TransmitCommand($30, $08, '', 0);
end;

// System Status 1, 7
function TWMDCCPinnacle.GetStorageTimeRemaining(Extended: Boolean = False): Integer;
var
  Buffer: AnsiString;
begin
  FStorageTimeTotal     := IDLE_TIMECODE;
  FStorageTimeAvailable := IDLE_TIMECODE;

  if Extended then Buffer := AnsiChar($41)
  else Buffer := AnsiChar($01);

  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
end;

// System Status 2, 7
function TWMDCCPinnacle.GetNumberOfIDsStored(Extended: Boolean = False): Integer;
var
  Buffer: AnsiString;
begin
  FNumberOfIDsStored := 0;
  
  if Extended then Buffer := AnsiChar($42)
  else Buffer := AnsiChar($02);

  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
end;

// System Status 3
function TWMDCCPinnacle.GetDiskStatus: Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FDiskStatus, SizeOf(TDiskStatus));

  Buffer := AnsiChar($04);
  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
end;

// System Status 4
function TWMDCCPinnacle.GetSubSystemStatus: Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FSubSystemStatus, SizeOf(TSubSystemStatus));

  Buffer := AnsiChar($08);
  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
end;

// System Status 5
function TWMDCCPinnacle.GetStandardTime: Integer;
var
  Buffer: AnsiString;
begin
  FStandardTime := IDLE_TIMECODE;

  Buffer := AnsiChar($10);
  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
end;

// System Status 6
function TWMDCCPinnacle.GetMinimumFreeSpacePercentage: Integer;
var
  Buffer: AnsiString;
begin
  FMinimumFreeSpacePercentage := 0;

  Buffer := AnsiChar($20);
  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetList(ListType: TListType): Integer;
var
  Buffer: AnsiString;
begin
  FIDRemainCount := 0;

  if FIDList = nil then exit;
  FIDList.Clear;

  case ListType of
    ltAlphaNumeric: Buffer := AnsiChar($00);
    ltFIFO: Buffer := Char($01);
    else Buffer := AnsiChar($00);
  end;

  Result := TransmitCommand($B0, $11, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetSize(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  FDurationTC := IDLE_TIMECODE;

  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $14, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetIDsAddedToMainArchive(ListType: TListType): Integer;
var
  Buffer: AnsiString;
begin
  FIDRemainCount := 0;

  if FIDList = nil then exit;
  FIDList.Clear;

  case ListType of
    ltAlphaNumeric: Buffer := AnsiChar($00);
    ltFIFO: Buffer := Char($01);
    else Buffer := AnsiChar($00);
  end;

  Result := TransmitCommand($B0, $15, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetIDRequest(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FIDRequest, SizeOf(TIDRequest));

  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $16, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetAudioSampleRateAndMode: Integer;
var
  Buffer: AnsiString;
begin
  FAudioSampleRate := srUnKnown;
  FAudioSampleMode := smUnKnown;

  Buffer := AnsiChar($02);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetCompressSystemBitRate: Integer;
var
  Buffer: AnsiString;
begin
  FSystemBitRate := 0;

  Buffer := AnsiChar($04);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetCompressVideoBitRate: Integer;
var
  Buffer: AnsiString;
begin
  FVideoBitRate := 0;

  Buffer := AnsiChar($08);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetCompressAudioBitRate: Integer;
var
  Buffer: AnsiString;
begin
  FAudioBitRate := 0;

  Buffer := AnsiChar($10);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetVideoStandardAndResolution: Integer;
var
  Buffer: AnsiString;
begin
  FVideoStandard         := vsNTSC;
  FHorizontalResolution  := 0;
  FVerticalResolution    := 0;

  Buffer := AnsiChar($20);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetClosedCaption: Integer;
var
  Buffer: AnsiString;
begin
  FClosedCaption := False;

  Buffer := AnsiChar($40);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetIDsAdded: Integer;
begin
  FIDRemainCount := 0;

  if FIDList = nil then exit;
  FIDList.Clear;

  Result := TransmitCommand($B0, $18, '', 0);
end;

function TWMDCCPinnacle.GetIDsDeleted: Integer;
begin
  FIDRemainCount := 0;

  if FIDList = nil then exit;
  FIDList.Clear;

  Result := TransmitCommand($B0, $19, '', 0);
end;

function TWMDCCPinnacle.GetDecoderVideoStandard: Integer;
var
  Buffer: AnsiString;
begin
  FVideoStandard := vsNTSC;

  Buffer := AnsiChar($20);
  Result := TransmitCommand($30, $23, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetSoftwareRevisionQuery: Integer;
begin
  FSoftwareRevision := '';

  Result := TransmitCommand($30, $60, '', 0);
end;

function TWMDCCPinnacle.GetDecoderConfigurationQuery: Integer;
begin
  ZeroMemory(@FDecoderConfiguration, SizeOf(TDecoderConfiguration));

  Result := TransmitCommand($30, $61, '', 0);
end;

function TWMDCCPinnacle.GetAudioFormatQuery(PairID: Byte): Integer;
var
  Buffer: AnsiString;
begin
  FAudioFormat := 0;
  FAudioValue  := 0;

  Buffer := AnsiChar(PairID);
  Result := TransmitCommand($30, $62, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetUserInfoQuery(Keyword: String): Integer;
begin
  FUserInfoValue := '';

  Result := TransmitCommand($30, $63, Keyword, Length(Keyword));
end;

function TWMDCCPinnacle.GetUserInfoList(Keyword: String): Integer;
begin
  FUserInfoRemainCount := 0;
  FUserInfoKeyWord     := '';

  Result := TransmitCommand($30, $64, Keyword, Length(Keyword));
end;

function TWMDCCPinnacle.GetEmbededdAudoioQuery: Integer;
begin
  FEmbeddedAudio := False;;

  Result := TransmitCommand($30, $65, '', 0);
end;

function TWMDCCPinnacle.GetIDQuery(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FIDRequest, SizeOf(TIDRequest));

  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $6F, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetIDInfoVideoAttributes(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FVideoAttributes, SizeOf(TVideoAttributes));

  Buffer := AnsiChar($01) + AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $70, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetIDInfoEncodeRates(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  FEncodeRates := 0;

  Buffer := AnsiChar($02) + AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $70, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetIDInfoTimeCode(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  FStartTC     := IDLE_TIMECODE;
  FDurationTC  := IDLE_TIMECODE;

  Buffer := AnsiChar($04) + AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $70, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetIDInfoAudio(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  FIDAudioFormat1 := 0;
  FIDAudioValue1  := 0;
  FIDAudioFormat2 := 0;
  FIDAudioValue2  := 0;
  FIDAudioFormat3 := 0;
  FIDAudioValue3  := 0;

  Buffer := AnsiChar($08) + AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $70, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetIDByteCount(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  FCurrentByteCount := 0;
  FFinalByteCount   := 0;

  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $71, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetMediaParametersQuery(Cmd: Byte): Integer;
var
  Buffer: AnsiString;
begin
  FParameter := Byte(#0);

  Buffer := AnsiChar(Cmd);
  Result := TransmitCommand($30, $72, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetParameterLimits(Cmd, Parameter: Byte): Integer;
var
  Buffer: AnsiString;
begin
  FParameterLimit := '';

  Buffer := AnsiChar(Cmd) + AnsiChar(Parameter);
  Result := TransmitCommand($30, $73, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetParametersSupported(Cmd, Parameter, OptParam: Byte): Integer;
var
  Buffer: AnsiString;
begin
  FParameterSupported := False;

  Buffer := AnsiChar(Cmd) + AnsiChar(Parameter) + AnsiChar(OptParam);
  Result := TransmitCommand($30, $74, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetEncoderAutoStopQuery: Integer;
begin
  FEncoderAutoStop := False;

  Result := TransmitCommand($30, $75, '', 0);
end;

function TWMDCCPinnacle.GetDropFrameQuery: Integer;
begin
  FDropFrame := False;

  Result := TransmitCommand($30, $76, '', 0);
end;

function TWMDCCPinnacle.GetAudioQueQuery: Integer;
begin
  FAudioQueMode      := aqOFF;
  FAudioQueContinued := False;

  Result := TransmitCommand($30, $77, '', 0);
end;

function TWMDCCPinnacle.GetVideoStandardQuery: Integer;
begin
  FVideoStandard := vsNTSC;

  Result := TransmitCommand($30, $78, '', 0);
end;

function TWMDCCPinnacle.GetGenLockModeQuery: Integer;
begin
  FGenLockMode := False;

  Result := TransmitCommand($30, $79, '', 0);
end;

function TWMDCCPinnacle.GetSubcarrierAdjustQuery: Integer;
begin
  FBurstPhase  := 0;
  FHuePhase    := 0;

  Result := TransmitCommand($30, $7A, '', 0);
end;

function TWMDCCPinnacle.GetHorizontalSyncTimingQuery: Integer;
begin
  FHorizontalSyncTiming := 0;

  Result := TransmitCommand($30, $7B, '', 0);
end;

function TWMDCCPinnacle.GetVerticalLineInfoQuery(Nbr: Integer): Integer;
var
  Buffer: AnsiString;
begin
  FVerticalLine  := 0;
  FVerticalField := 0;

  Buffer := AnsiChar(Nbr);
  Result := TransmitCommand($30, $7C, Buffer, Length(Buffer));
end;

function TWMDCCPinnacle.GetDiskStorageSize: Integer;
begin
  FDiskTotal     := 0;
  FDiskAvailable := 0;

  Result := TransmitCommand($30, $7D, '', 0);
end;

function TWMDCCPinnacle.GetProtocolQuery: Integer;
begin
  FPortProtocol := ppNotSelectedPort;

  Result := TransmitCommand($30, $7E, '', 0);
end;

function TWMDCCPinnacle.GetAudioLevel(Level: Integer): Integer;
var
  Buffer: AnsiString;
begin
  FAudioLevel := 0;

  Buffer := AnsiChar(Level);
  Result := TransmitCommand($30, $7F, Buffer, Length(Buffer));
end;

end.
