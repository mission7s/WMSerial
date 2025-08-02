unit WMDCCLouth;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, SyncObjs,
  WMSerial, WMDCCTools, WMLouth;

type
  TOnTimeCodeChanged = procedure(Sender: TComponent; TC: String) of object;
  TOnStatusChanged = procedure(Sender: TComponent; PortStateStatus: TPortStateStatus) of object;

  TWMDCCLouth = class(TWMDCCClient)
  private
    { Private declarations }
    FPortNumber: Integer;
    FIDList: TStringList;
    FLastResponse: Integer;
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
    FVideoStandard: TVideoStandard;
    FVideoBitRate: SmallInt;
    FAudioBitRate: SmallInt;
    FHorizontalResolution: SmallInt;
    FVerticalResolution: SmallInt;
    FClosedCaption: Boolean;
    FDecoderConfiguration: TDecoderConfiguration;
    FActiveMacroListCount: Word;

    FOnTimeCodeChanged: TOnTimeCodeChanged;
    FOnStatusChanged: TOnStatusChanged;

    function TransmitCommand(CMD1, CMD2: Byte; DataBuf: AnsiString; DataSize: Integer): Integer;

    procedure OpenEvent(ABuffer: AnsiString);
    procedure NextEvent(ABuffer: AnsiString);
    procedure LastResponseEvent(ABuffer: AnsiString);
    procedure PortStatusEvent(ABuffer: AnsiString);
    procedure PositionRequestEvent(ABuffer: AnsiString);
    procedure ActiveIDEvent(ABuffer: AnsiString);
    procedure SystemStatusEvent(ABuffer: AnsiString);
    procedure ListEvent(ABuffer: AnsiString);
    procedure SizeEvent(ABuffer: AnsiString);
    procedure IDsAddedToMainArchiveEvent(ABuffer: AnsiString);
    procedure IDRequestEvent(ABuffer: AnsiString);
    procedure CompressSettingsEvent(ABuffer: AnsiString);
    procedure IDsAddedEvent(ABuffer: AnsiString);
    procedure IDsDeletedEvent(ABuffer: AnsiString);
    procedure DecoderSettingsEvent(ABuffer: AnsiString);
    procedure DecoderConfigurationQueryEvent(ABuffer: AnsiString);
    procedure ActiveMacroListEvent(ABuffer: AnsiString);
  protected
    procedure GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: AnsiString); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    function CmdWhileBusy: Integer;

    // Video Server Function & Procedure for Louth Command
    // System Control (0X30.00, 80)
    function SetProtocol(PortProtocol: TPortProtocol; Continue: Boolean): Integer; // 0X00.01
    function ArchiveDelete(ID: String): Integer; // 0X80.14
    function DeleteProtect(ID: String): Integer; // 0X80.15
    function DeleteUnProtect(ID: String): Integer; // 0X80.16

    // Immdiate Commands (0X30.10)
    function Stop: Integer;                     // 0X10.00
    function Play: Integer;                     // 0X10.01
    function Rec: Integer;                      // 0X10.02
    function Freeze: Integer;                   // 0X10.03
    function Pause: Integer;                    // 0X10.04
    function Step: Integer;                     // 0X10.05
    function Continue: Integer;                 // 0X10.06
    function Jog(Value: Integer): Integer;      // 0X10.07
    function Shuttle(Value: Integer): Integer;  // 0X10.08
    function Unfreeze: Integer;                 // 0X10.09
    function EEMode(Value: Boolean): Integer;   // 0X10.0A

    // Preset/Select Commands (0X20, 0XA0)
    function IDRename(SourceID, TargetID: String): Integer;               // 0XA0.1D
    function PresetStandardTime(TCMode: Byte; TC: String): Integer;       // 0X20.1E
    function NewCopy(SourceID, TargetID, MarkInTC, DurationTC: String): Integer; // 0XA0.1F
    function SortMode(Value: Byte): Integer;                             // 0X20.20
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
    function SelectLogicalDrive(Value: Byte): Integer;                    // 0X20.2D
    function SystemDeleteID(ID: String): Integer;                         // 0XA0.2E
    function Preset: Integer;                                             // 0X20.30
    function SetVideoBitRate(BitRate: Integer): Integer;                      // 0X20.31
    function SetAudioSampleRate(SampleRate: Byte): Integer;                   // 0X20.32
    function SetAudioBitrate(BitRate: Byte): Integer;                         // 0X20.33
    function SetAudioInLevel(Level: Word): Integer;                           // 0X20.34
    function SetAudioOutLevel(Level: Word): Integer;                          // 0X20.35
    function SetVideoCompParameters(Param: Integer): Integer;                 // 0X20.37
    function SelectOutput(Output: Byte): Integer;                             // 0X20.38
    function SelectInput(Input: Byte): Integer;                               // 0X20.39
    function RecordMode(Mode: Word): Integer;                                 // 0X20.3A
    function SetSubcarrierAdjust(BurstPhase, HuePhase: SmallInt): Integer;    // 0X20.41
    function SetHorizentalSyncTiming(Value: Word): Integer;                   // 0X20.42
    function SetDiskPreroll(Frame, Second: Byte): Integer;                    // 0X20.43
    function LouthCopy(SourceID: String; SourceNode, TargetNode: Byte): Integer;  // 0XA0.50
    function LouthDelete(ID: String; Node: Byte): Integer;                    // 0XA0.51
    function CopyTerminate(TargetNode: Byte; ID: String): Integer;            // 0XA0.52

    // Sense Queries (0X30, 0XB0)
    function Open(PortNumber: Integer; LockMode: Byte): Integer;             // 0X30.01
    function GetNext(Count: Integer): Integer;                               // 0XB0.02
    function GetLastResponse: Integer;                                       // 0X30.03

    function GetPortStateStatus: Integer;                                    // 0X30.05 - Status1
    function GetPortSystemStatus(Extended: Boolean = True): Integer;         // 0x30.05 - Status2, 7
    function GetPortErrorStatus: Integer;                                    // 0X30.05 - Status3
    function GetPortSettings: Integer;                                       // 0X30.05 - Status4
    function GetPortSupportedMediaFormats: Integer;                          // 0X30.05 - Status5
    function GetPositionRequest(PositionType: TPositionType): Integer;       // 0X30.06
    function GetActiveID: Integer;                                           // 0XB0.07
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
//    function GetMultiplePortStatus;                                                          // 0X30.25

    // Macro Commands
    function AbortMacro(Value: Word): Integer;                               // 0X50.60
    function ActiveMacroList: Integer;                                       // 0X50.61
//    function MacroStatus;                                                    // 0X50.62
    function CopyFileMacro(MacroNum: Word; Source, Destination: Byte): Integer; // 0X50.63
    function GetFromArchiveMacro(MacroNum: Word): Integer;                   // 0X50.64
    function SendArchiveMacro(MacroNum: Word): Integer;                      // 0X50.65
    function PrepareIDToPlay(MacroNum: Word; PrepareFH: Byte; ID, StartTC, EndTC: String): Integer; // 0X50.66
    function CloseIDFromPlay(MacroNum: Word; ID: String): Integer;           // 0X50.67

    property PortNumber: Integer read FPortNumber default 0;
    property IDList: TStringList read FIDList;
    property LastResponse: Integer read FLastResponse;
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
    property DecoderConfiguration: TDecoderConfiguration read FDecoderConfiguration;
    property ActiveMacroListCount: Word read FActiveMacroListCount;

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

{ TWMDCCLouth }

{ TWMDCCLouth }

constructor TWMDCCLouth.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FIDList := TStringList.Create;
end;

destructor TWMDCCLouth.Destroy;
begin
  if FIDList <> nil then FreeAndNil(FIDList);

  inherited Destroy;
end;

function TWMDCCLouth.CmdWhileBusy: Integer;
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

function TWMDCCLouth.TransmitCommand(Cmd1, Cmd2: Byte; DataBuf: AnsiString; DataSize: Integer): Integer;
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

procedure TWMDCCLouth.GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: AnsiString);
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

  // Louth Event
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
        $11: ;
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
        $83: LastResponseEvent(ABuffer);
        $85: PortStatusEvent(ABuffer);
        $86: PositionRequestEvent(ABuffer);
        $88: ;
        $90: SystemStatusEvent(ABuffer);
        $17: CompressSettingsEvent(ABuffer);
        $A3: DecoderSettingsEvent(ABuffer);
        $E0: ;
        $E1: DecoderConfigurationQueryEvent(ABuffer);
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
      end;

    $50:
      case ACmd3 of
        $61: ActiveMacroListEvent(ABuffer);
      end;
  end;
end;

procedure TWMDCCLouth.OpenEvent(ABuffer: AnsiString);
begin
  if Ord(ABuffer[1]) <> 1 then FPortNumber := 0;
end;

procedure TWMDCCLouth.NextEvent(ABuffer: AnsiString);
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

procedure TWMDCCLouth.LastResponseEvent(ABuffer: AnsiString);
begin
  FLastResponse := Ord(ABuffer[1]);
end;

procedure TWMDCCLouth.PortStatusEvent(ABuffer: AnsiString);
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

procedure TWMDCCLouth.PositionRequestEvent(ABuffer: AnsiString);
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

procedure TWMDCCLouth.ActiveIDEvent(ABuffer: AnsiString);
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

procedure TWMDCCLouth.SystemStatusEvent(ABuffer: AnsiString);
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

procedure TWMDCCLouth.ListEvent(ABuffer: AnsiString);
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

procedure TWMDCCLouth.SizeEvent(ABuffer: AnsiString);
var
  Hour, Minute, Second, Frame: Word;
begin
  Frame   := BCDToInt(Ord(ABuffer[1]));
  Second  := BCDToInt(Ord(ABuffer[2]));
  Minute  := BCDToInt(Ord(ABuffer[3]));
  Hour    := BCDToInt(Ord(ABuffer[4]));
  FDurationTC := EncodeTimeCode(Hour, Minute, Second, Frame);
end;

procedure TWMDCCLouth.IDsAddedToMainArchiveEvent(ABuffer: AnsiString);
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

procedure TWMDCCLouth.IDRequestEvent(ABuffer: AnsiString);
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

procedure TWMDCCLouth.CompressSettingsEvent(ABuffer: AnsiString);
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
    $20:  // Video Resolution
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

procedure TWMDCCLouth.IDsAddedEvent(ABuffer: AnsiString);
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

procedure TWMDCCLouth.IDsDeletedEvent(ABuffer: AnsiString);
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

procedure TWMDCCLouth.DecoderSettingsEvent(ABuffer: AnsiString);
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

procedure TWMDCCLouth.DecoderConfigurationQueryEvent(ABuffer: AnsiString);
begin
  ZeroMemory(@FDecoderConfiguration, SizeOf(TDecoderConfiguration));
  FDecoderConfiguration.LastFrame  := (Ord(ABuffer[4]) and $01) > 0;
  FDecoderConfiguration.EOF        := (Ord(ABuffer[4]) and $02) > 0;
  FDecoderConfiguration.IreSetup   := (Ord(ABuffer[4]) and $04) > 0;
end;

procedure TWMDCCLouth.ActiveMacroListEvent(ABuffer: AnsiString);
begin
  FActiveMacroListCount := PAnsiCharToWord(@ABuffer[1]);
end;

{ System Control 0X.XX }

function TWMDCCLouth.SetProtocol(PortProtocol: TPortProtocol; Continue: Boolean): Integer;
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

function TWMDCCLouth.ArchiveDelete(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($80, $14, Buffer, Length(Buffer));
end;

function TWMDCCLouth.DeleteProtect(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($80, $15, Buffer, Length(Buffer));
end;

function TWMDCCLouth.DeleteUnProtect(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($80, $16, Buffer, Length(Buffer));
end;

{ Immediate Command 1X.XX }

function TWMDCCLouth.Stop: Integer;
begin
  Result := TransmitCommand($10, $00, '', 0);
end;

function TWMDCCLouth.Play: Integer;
begin
  Result := TransmitCommand($10, $01, '', 0);
end;

function TWMDCCLouth.Rec: Integer;
begin
  Result := TransmitCommand($10, $02, '', 0);
end;

function TWMDCCLouth.Freeze: Integer;
begin
  Result := TransmitCommand($10, $03, '', 0);
end;

function TWMDCCLouth.Pause: Integer;
begin
  Result := TransmitCommand($10, $04, '', 0);
end;

function TWMDCCLouth.Step: Integer;
begin
  Result := TransmitCommand($10, $05, '', 0);
end;

function TWMDCCLouth.Continue: Integer;
begin
  Result := TransmitCommand($10, $06, '', 0);
end;

function TWMDCCLouth.Jog(Value: Integer): Integer;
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

function TWMDCCLouth.Shuttle(Value: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := IntToAnsiStringR3(Value);
  Result := TransmitCommand($10, $08, Buffer, Length(Buffer));
end;

function TWMDCCLouth.Unfreeze: Integer;
begin
  Result := TransmitCommand($10, $09, '', 0);
end;

function TWMDCCLouth.EEMode(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  case Value of
    True: Buffer := AnsiChar($01);
    False : Buffer := AnsiChar($00);
  end;

  Result := TransmitCommand($10, $0A, Buffer, Length(Buffer));
end;

{ Preset/Select Commands }

function TWMDCCLouth.IDRename(SourceID, TargetID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(SourceID)) + SourceID +
            AnsiChar(Length(TargetID)) + TargetID;
  Result := TransmitCommand($A0, $1D, Buffer, Length(Buffer));
end;

function TWMDCCLouth.PresetStandardTime(TCMode: Byte; TC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := AnsiChar(TCMode);

  DecodeTimeCode(TC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));
  Result := TransmitCommand($20, $1E, Buffer, Length(Buffer));
end;

function TWMDCCLouth.NewCopy(SourceID, TargetID, MarkInTC, DurationTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := AnsiChar(Length(SourceID)) + SourceID +
            AnsiChar(Length(TargetID)) + TargetID;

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
  Result := TransmitCommand($A0, $1F, Buffer, Length(Buffer));
end;

function TWMDCCLouth.SortMode(Value: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Value);
  Result := TransmitCommand($20, $20, Buffer, 1);
end;

function TWMDCCLouth.ClosePort(PortNumber: Integer): Integer;
var
  Port: Integer;
  Buffer: AnsiString;
begin
  if PortNumber < 0 then Port := 128 + Abs(PortNumber)
  else Port := PortNumber;

  Buffer := AnsiChar(Port);
  Result := TransmitCommand($20, $21, Buffer, 1);
end;

function TWMDCCLouth.SelectPort(PortNumber: Integer): Integer;
var
  Port: Integer;
  Buffer: AnsiString;
begin
  if PortNumber < 0 then Port := 128 + Abs(PortNumber)
  else Port := PortNumber;

  Buffer := AnsiChar(Port);
  Result := TransmitCommand($21, $22, Buffer, 1);
end;

function TWMDCCLouth.RecordCue(ID: String; DurationTC: String): Integer;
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

function TWMDCCLouth.PlayCue(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $24, Buffer, Length(Buffer));
end;

function TWMDCCLouth.PlayCueWithData(ID, StartTC, DurationTC: String): Integer;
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

function TWMDCCLouth.IDDelete(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $26, Buffer, Length(Buffer));
end;

function TWMDCCLouth.MarkArchiveGet(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $27, Buffer, Length(Buffer));
end;

function TWMDCCLouth.DiskClear: Integer;
begin
  Result := TransmitCommand($20, $29, '', 0);
end;

function TWMDCCLouth.ArchivePut(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $2A, Buffer, Length(Buffer));
end;

function TWMDCCLouth.SetMinimumFreeSpace(Percent: Integer): Integer;
var
  Buffer: AnsiString;
begin
  // Free Space Percent 1 Byte
  Buffer := AnsiChar(Percent);
  Result := TransmitCommand($20, $2B, Buffer, Length(Buffer));
end;

function TWMDCCLouth.RecordCueWithData(ID, StartTC, DurationTC: String): Integer; 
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

function TWMDCCLouth.SelectLogicalDrive(Value: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Value);
  Result := TransmitCommand($20, $2D, Buffer, Length(Buffer));
end;

function TWMDCCLouth.SystemDeleteID(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $2E, Buffer, Length(Buffer));
end;

function TWMDCCLouth.Preset: Integer;
begin
  Result := TransmitCommand($20, $30, '', 0);
end;

function TWMDCCLouth.SetVideoBitRate(BitRate: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := IntToAnsiString(BitRate);
  Result := TransmitCommand($20, $31, Buffer, Length(Buffer));
end;

function TWMDCCLouth.SetAudioSampleRate(SampleRate: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(SampleRate);
  Result := TransmitCommand($20, $32, Buffer, Length(Buffer));
end;

function TWMDCCLouth.SetAudioBitrate(BitRate: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(BitRate);
  Result := TransmitCommand($20, $33, Buffer, Length(Buffer));
end;

function TWMDCCLouth.SetAudioInLevel(Level: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := WordToAnsiString(Level);
  Result := TransmitCommand($20, $34, Buffer, Length(Buffer));
end;

function TWMDCCLouth.SetAudioOutLevel(Level: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := WordToAnsiString(Level);
  Result := TransmitCommand($20, $35, Buffer, Length(Buffer));
end;

function TWMDCCLouth.SetVideoCompParameters(Param: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := IntToAnsiString(Param);
  Result := TransmitCommand($20, $37, Buffer, Length(Buffer));
end;

function TWMDCCLouth.SelectOutput(Output: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Output);
  Result := TransmitCommand($20, $38, Buffer, Length(Buffer));
end;

function TWMDCCLouth.SelectInput(Input: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Input);
  Result := TransmitCommand($20, $39, Buffer, Length(Buffer));
end;

function TWMDCCLouth.RecordMode(Mode: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := WordToAnsiString(Mode);
  Result := TransmitCommand($20, $3A, Buffer, Length(Buffer));
end;

function TWMDCCLouth.SetSubcarrierAdjust(BurstPhase, HuePhase: SmallInt): Integer;
var
  Buffer: AnsiString;
begin
  // BURST PHASE = -1800~1800
  // HUE PHASE = -1800~1800
  Buffer := SmallIntToAnsiStringR(BurstPhase * 10) + SmallIntToAnsiStringR(HuePhase * 10);
  Result := TransmitCommand($20, $41, Buffer, Length(Buffer));
end;

function TWMDCCLouth.SetHorizentalSyncTiming(Value: Word): Integer;
var
  Buffer: AnsiString;
begin
  // Horizental Sync Offset = 0~8191
  Buffer := WordToAnsiString(Value);
  Result := TransmitCommand($20, $42, Buffer, Length(Buffer));
end;

function TWMDCCLouth.SetDiskPreroll(Frame, Second: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Frame) + AnsiChar(Second);
  Result := TransmitCommand($20, $43, Buffer, Length(Buffer));
end;

function TWMDCCLouth.LouthCopy(SourceID: String; SourceNode, TargetNode: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(SourceID)) + SourceID + AnsiChar(SourceNode) + AnsiChar(TargetNode);
  Result := TransmitCommand($A0, $50, Buffer, Length(Buffer));
end;

function TWMDCCLouth.LouthDelete(ID: String; Node: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID + AnsiChar(Node);
  Result := TransmitCommand($A0, $51, Buffer, Length(Buffer));
end;

function TWMDCCLouth.CopyTerminate(TargetNode: Byte; ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(TargetNode) + AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $52, Buffer, Length(Buffer));
end;

{ Sense Queries }

function TWMDCCLouth.Open(PortNumber: Integer; LockMode: Byte): Integer;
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

function TWMDCCLouth.GetNext(Count: Integer): Integer;
begin
  if FIDList = nil then exit;
  FIDList.Clear;

  Result := TransmitCommand($B0, $02, '', 0);
end;

function TWMDCCLouth.GetLastResponse: Integer;
var
  Buffer: AnsiString;
begin
  FLastResponse := 0;

  Result := TransmitCommand($30, $03, '', 0);
end;

// PortStatus 1
function TWMDCCLouth.GetPortStateStatus: Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FPortStateStatus, SizeOf(TPortStateStatus));

  Buffer := AnsiChar($01);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));
end;

// PortStatus 2, 7
function TWMDCCLouth.GetPortSystemStatus(Extended: Boolean = True): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FPortSystemStatus, SizeOf(TPortSystemStatus));

  if Extended then Buffer := AnsiChar($42)
  else Buffer := AnsiChar($02);

  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));
end;

function TWMDCCLouth.GetPortErrorStatus: Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FPortErrorStatus, SizeOf(TPortErrorStatus));

  Buffer := AnsiChar($04);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));
end;

// PortStatus 4
function TWMDCCLouth.GetPortSettings: Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FPortSettings, SizeOf(TPortSettings));

  Buffer := AnsiChar($08);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));
end;

// PortStatus 5
function TWMDCCLouth.GetPortSupportedMediaFormats: Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FPortSupportedMediaFormats, SizeOf(TPortSupportedMediaFormats));

  Buffer := AnsiChar($10);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));
end;

function TWMDCCLouth.GetPositionRequest(PositionType: TPositionType): Integer;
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

function TWMDCCLouth.GetActiveID: Integer;
begin
  FIDActivate := False;
  FActiveID := '';
  
  Result := TransmitCommand($B0, $07, '', 0);
end;

// System Status 1, 7
function TWMDCCLouth.GetStorageTimeRemaining(Extended: Boolean = False): Integer;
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
function TWMDCCLouth.GetNumberOfIDsStored(Extended: Boolean = False): Integer;
var
  Buffer: AnsiString;
begin
  FNumberOfIDsStored := 0;
  
  if Extended then Buffer := AnsiChar($42)
  else Buffer := AnsiChar($02);

  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
end;

// System Status 3
function TWMDCCLouth.GetDiskStatus: Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FDiskStatus, SizeOf(TDiskStatus));

  Buffer := AnsiChar($04);
  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
end;

// System Status 4
function TWMDCCLouth.GetSubSystemStatus: Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FSubSystemStatus, SizeOf(TSubSystemStatus));

  Buffer := AnsiChar($08);
  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
end;

// System Status 5
function TWMDCCLouth.GetStandardTime: Integer;
var
  Buffer: AnsiString;
begin
  FStandardTime := IDLE_TIMECODE;

  Buffer := AnsiChar($10);
  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
end;

// System Status 6
function TWMDCCLouth.GetMinimumFreeSpacePercentage: Integer;
var
  Buffer: AnsiString;
begin
  FMinimumFreeSpacePercentage := 0;

  Buffer := AnsiChar($20);
  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
end;

function TWMDCCLouth.GetList(ListType: TListType): Integer;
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

function TWMDCCLouth.GetSize(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  FDurationTC := IDLE_TIMECODE;

  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $14, Buffer, Length(Buffer));
end;

function TWMDCCLouth.GetIDsAddedToMainArchive(ListType: TListType): Integer;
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

function TWMDCCLouth.GetIDRequest(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FIDRequest, SizeOf(TIDRequest));

  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $16, Buffer, Length(Buffer));
end;

function TWMDCCLouth.GetAudioSampleRateAndMode: Integer;
var
  Buffer: AnsiString;
begin
  FAudioSampleRate := srUnKnown;
  FAudioSampleMode := smUnKnown;

  Buffer := AnsiChar($02);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
end;

function TWMDCCLouth.GetCompressSystemBitRate: Integer;
var
  Buffer: AnsiString;
begin
  FSystemBitRate := 0;

  Buffer := AnsiChar($04);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
end;

function TWMDCCLouth.GetCompressVideoBitRate: Integer;
var
  Buffer: AnsiString;
begin
  FVideoBitRate := 0;

  Buffer := AnsiChar($08);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
end;

function TWMDCCLouth.GetCompressAudioBitRate: Integer;
var
  Buffer: AnsiString;
begin
  FAudioBitRate := 0;

  Buffer := AnsiChar($10);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
end;

function TWMDCCLouth.GetVideoStandardAndResolution: Integer;
var
  Buffer: AnsiString;
begin
  FVideoStandard         := vsNTSC;
  FHorizontalResolution  := 0;
  FVerticalResolution    := 0;

  Buffer := AnsiChar($20);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
end;

function TWMDCCLouth.GetClosedCaption: Integer;
var
  Buffer: AnsiString;
begin
  FClosedCaption := False;

  Buffer := AnsiChar($40);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
end;

function TWMDCCLouth.GetIDsAdded: Integer;
begin
  FIDRemainCount := 0;

  if FIDList = nil then exit;
  FIDList.Clear;

  Result := TransmitCommand($B0, $18, '', 0);
end;

function TWMDCCLouth.GetIDsDeleted: Integer;
begin
  FIDRemainCount := 0;

  if FIDList = nil then exit;
  FIDList.Clear;

  Result := TransmitCommand($B0, $19, '', 0);
end;

// Macro Commands
function TWMDCCLouth.AbortMacro(Value: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Value);
  Result := TransmitCommand($50, $60, Buffer, Length(Buffer));
end;

function TWMDCCLouth.ActiveMacroList: Integer;
begin
  FActiveMacroListCount := 0;
  Result := TransmitCommand($50, $61, '', 0);
end;

function TWMDCCLouth.CopyFileMacro(MacroNum: Word; Source, Destination: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := WordToAnsiString(MacroNum) + AnsiChar(Source) + AnsiChar(Destination);
  Result := TransmitCommand($50, $63, Buffer, Length(Buffer));
end;

function TWMDCCLouth.GetFromArchiveMacro(MacroNum: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := WordToAnsiString(MacroNum);
  Result := TransmitCommand($50, $64, Buffer, Length(Buffer));
end;

function TWMDCCLouth.SendArchiveMacro(MacroNum: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := WordToAnsiString(MacroNum);
  Result := TransmitCommand($50, $65, Buffer, Length(Buffer));
end;

function TWMDCCLouth.PrepareIDToPlay(MacroNum: Word; PrepareFH: Byte; ID, StartTC, EndTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := WordToAnsiString(MacroNum) + AnsiChar(PrepareFH) +
            AnsiChar(Length(ID)) + ID;

  DecodeTimeCode(StartTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  DecodeTimeCode(EndTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($50, $66, Buffer, Length(Buffer));
end;

function TWMDCCLouth.CloseIDFromPlay(MacroNum: Word; ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := WordToAnsiString(MacroNum) +
            AnsiChar(Length(ID)) + ID;

  Result := TransmitCommand($50, $67, Buffer, Length(Buffer));
end;

end.
