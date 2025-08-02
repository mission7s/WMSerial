unit WMPinnacle;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, SyncObjs,
  WMSerial;

const
  // Nak Received, Error Bit
  PINNACLE_NAK_UNDEFINED = $01;
  PINNACLE_NAK_SYNTAX    = $02;
  PINNACLE_NAK_CHECKSUM  = $04;
  PINNACLE_NAK_PARITY    = $10;
  PINNACLE_NAK_OVERRUN   = $20;
  PINNACLE_NAK_FRAMING   = $40;
  PINNACLE_NAK_TIMEOUT   = $80;

type
  TAudioSampleRate = (srUnKnown, sr32000, sr44100, sr48000);
  TAudioSampleMode = (smUnKnown, smStereo, smDual, smJoint, smMono);

  TVideoStandard = (vsNTSC, vsPAL);
  TVideoFormat = (vfMpeg420, vfMpeg422);
  TVideoSubFormat = (vfsGopIBP, vfsGopIB, vsfGopIOnly);

  TAudioQueMode = (aqOFF, aqPausedFrameAfter30, aqPausedFrameBefore30, aqPausedFrameAfter100, aqPausedFrameBefore100);

  TPortProtocol = (ppNotSelectedPort, ppLouth, ppOdetics);

  TPortStateStatus = record
    Idle: Boolean;
    Cue: Boolean;
    PlayRecord: Boolean;
    Still: Boolean;
    Jog: Boolean;
    Shuttle: Boolean;
    PortBusy: Boolean;
    CueDone: Boolean;
  end;

  TPortSystemStatus = record
    IDsAdded: Boolean;
    IDsDeleted: Boolean;
    IDsAddedToPeerArch: Boolean;
    NoTimeCode: Boolean;
  end;

  TPortErrorStatus = record
    SystemError: Boolean;
    IllegalValue: Boolean;
    InvalidPort: Boolean;
    WrongPortType: Boolean;
    PortLocked: Boolean;
    NotEnoughDiskSpace: Boolean;
    CmdWhileBusy: Boolean;
    NotSupported: Boolean;
    InvalidID: Boolean;
    IDNotFound: Boolean;
    IDAleadyExists: Boolean;
    IDStillRecording: Boolean;
    IDCuedOrPlaying: Boolean;
    XFerFailed: Boolean;
    XFerComplete: Boolean;
    IDDeleteProtected: Boolean;
    NotInCueState: Boolean;
    CueNotDone: Boolean;
    PortNotIdle: Boolean;
    PortActive: Boolean;
    PortIdle: Boolean;
    OperationFailed: Boolean;
    SystemReboot: Boolean;
  end;

  TPortSettings = record
    Off: Boolean;
    Composite: Boolean;
    SVideo: Boolean;
    YUV: Boolean;
    D1: Boolean;
    GPIEnabled: Boolean;
  end;

  TPortSupportedMediaFormats = record
    JPEG: Boolean;
    MPEG420: Boolean;
    MPEG422: Boolean;
  end;

  TPositionType = (ptCurrent, ptRemain);

  TDiskStatus = record
    DiskNearFull: Boolean;
  end;

  TSubSystemStatus = record
    PeerAvailable: Boolean;
    LocalArchiveAvailable: Boolean;
    SystemArchiveAvailable: Boolean;
    LocalArchiveFull: Boolean;
    SystemArchiveFull: Boolean;
  end;

  TListType = (ltAlphanumeric, ltFIFO);

  TIDRequest = record
    InDisk: Boolean;
    InMarkedForXFer: Boolean;
    InRemoteSystem: Boolean;
    DeleteProtected: Boolean;
    InArchive: Boolean;
    ArchivePending: Boolean;
    InXFer: Boolean;
    OperationPending: Boolean;
  end;

  TDecoderConfiguration = record
    LastFrame: Boolean;
    EOF: Boolean;
    IreSetup: Boolean;
  end;

  TVideoAttributes = record
    MediaStandard: TVideoStandard;
    MediaFormat: TVideoFormat;
    MediaSubFormat: TVideoSubFormat;
  end;

  TOnConnectChanged = procedure(Sender: TComponent; AConnected: Boolean) of object;
  TOnTimeCodeChanged = procedure(Sender: TComponent; ATC: String) of object;
  TOnStateStatusChanged = procedure(Sender: TComponent; APortStateStatus: TPortStateStatus) of object;
//  TOnSystemStatusChanged = procedure(Sender: TComponent; APortSystemStatus: TPortSystemStatus) of object;

  TStatusThread = class;

  TWMPinnacle = class(TWMSerial)
  private
    { Private declarations }
    FStatusThread: TStatusThread;

    FCaption: String;
    FDeviceID: Word;
    FCriticalSection: TCriticalSection;
    FPortNumber: Integer;

    FPortStateStatus: TPortStateStatus;
//    FPortSystemStatus: TPortSystemStatus;
    FCurrentTC: String;
    FConnected: Boolean;
    FAutoStatus: Boolean;

    FOnConnectChanged: TOnConnectChanged;
    FOnTimeCodeChanged: TOnTimeCodeChanged;
    FOnStateStatusChanged: TOnStateStatusChanged;
//    FOnSystemStatusChanged: TOnSystemStatusChanged;  }

//    procedure SetPortNumber(AValue: Integer);

    procedure SetCaption(AValue: String);
    procedure SetDeviceID(AValue: Word);
    procedure SetPortNumber(AValue: Integer);
    procedure SetAutoStatus(AValue: Boolean);

    function SendCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;
  protected
    { Protected declarations }
    procedure DataEvent; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    function CheckSum(AValue: AnsiString): Boolean;
    function TransmitStatus(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
    function TransmitCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;

    function CmdWhileBusy: Integer;

    // Video Server Function & Procedure for Louth Command
    // System Control (0X30.00, 80)
    function SetProtocol(PortProtocol: TPortProtocol; Continue: Boolean): Integer; // 0X00.01
    function GetDeviceTypeName(var DeviceTypeName: String): Integer; // 0X00.11
    function ArchiveDelete(ID: String): Integer; // 0X80.14
    function DeleteProtect(ID: String): Integer; // 0X80.15
    function DeleteUnProtect(ID: String): Integer; // 0X80.16

    // Immdiate Commands (0X10)
    function Stop: Integer;                     // 0X10.00
    function Play: Integer;                     // 0X10.01
    function Rec: Integer;                      // 0X10.02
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
    function SetMinimumFreeSpace(Percent: Integer): Integer;                 // 0X20.2B
    function RecordCueWithData(ID, StartTC, DurationTC: String): Integer; // 0XA0.2C
    function Preset: Integer;                                             // 0X20.30
    function SetSystemBitRate(BitRate: Integer): Integer;                    // 0X20.31
    function SetVideoStandard(Value: TVideoStandard): Integer;               // 0X20.3D
    function SetVertLineInfo(Nbr, Line, Field: Byte): Integer;               // 0X20.3F
    function SetGPI(Value: Boolean): Integer;                             // 0X20.40
    function SetSubcarrierAdjust(BurstPhase, HuePhase: SmallInt): Integer;   // 0X20.41
    function SetHorizentalSyncTiming(Value: Byte): Integer;                  // 0X20.42
    function LouthCopy(SourceID: String; SourceNode, TargetNode: Byte): Integer;  // 0XA0.50
    function CopyTerminate(TargetNode: Byte; ID: String): Integer;        // 0XA0.52
    function Copy(SourceNode: Byte; SourceID: String; BitMask, TargetNode: Byte; TargetID: String): Integer; // 0XA0.53
    function UserInfoOpen(Mode: Byte; ID: String): Integer;               // 0XA0.60
    function UserInfoClose: Integer;                                      // 0XA0.61
    function UserInfoAdd(KeyWord, Value: String): Integer;                // 0X20.62
    function UserInfoModify(KeyWord, Value: String): Integer;             // 0X20.63
    function UserInfoDelete(KeyWord: String): Integer;                    // 0X20.64
    function SetEmbeddedAudio(Value: Boolean): Integer;                      // 0X20.65
    function PlayCueWithFrame(ID: String; Position, Duration: Integer): Integer; // 0XA0.66
    function OutputProgramID(ProgramID: Word): Integer;                       // 0X20.67
    function SetGenLockMode(Value: Boolean): Integer;                        // 0X20.70
    function SetDecoderConfiguration(Value: Integer): Integer;               // 0X20.71
    function SetDropFrame(Value: Boolean): Integer;                          // 0X20.72
    function SetEncoderAutoStop(Value: Boolean): Integer;                    // 0X20.73
    function TimeDelayRecordCue(ID, DurationTC, MaxTimeTC: String): Integer; // 0XA0.74
    function TimeDelayRecordCueWithData(ID, StartTC, DurationTC, MaxTimeTC: String): Integer; // 0XA0.75
    function TimeDelay(ID: String; DecoderPort: Integer; TimeDelayTC, MarkInTC, DurationTC: String): Integer; // 0XA0.76
    function CancelTimeDelay(ID: String; DecoderPort: Integer): Integer;     // 0XA0.77
    function AudioCue(Value1, Value2: Byte): Integer;                     // 0X20.78
    function SetMediaParameters(Cmd, Parameter: Byte): Integer;              // 0X20.79
    function SetAudioFormat(PairID, Format, Value: Byte): Integer;           // 0X20.7A
    function SetStartOfClip(ID, StartTC: String): Integer;                // 0XA0.7F

    // Sense Queries (0X30, 0XB0)
    function Open(PortNumber: Integer; LockMode: Byte): Integer;                      // 0X30.01
    function GetNext(var RemainIDCount: Integer; var IDList: TStringList): Integer;   // 0XB0.02
//    function GetLastStatus(var PortStateStatus: TPortStateStatusValue; var PortSystemStatus: TPortSystemStatus): Integer; // 0X30.03

    function GetPortStateStatus(var PortStateStatus: TPortStateStatus): Integer; // 0X30.05 - Status1
    function GetPortSystemStatus(var PortSystemStatus: TPortSystemStatus; Extend: Boolean = True): Integer; // 0X30.05 - Status2, 7
    function GetPortErrorStatus(var PortErrorStatus: TPortErrorStatus): Integer; // 0X30.05 - Status3
    function GetPortSettings(var PortSettings: TPortSettings): Integer; // 0X30.05 - Status4
    function GetPortSupportedMediaFormats(var PortSupportedMediaFormats: TPortSupportedMediaFormats): Integer; // 0X30.05 - Status5
    function GetPositionRequest(PositionType: TPositionType; var TC: String): Integer; // 0X30.06
    function GetActiveID(var Activate: Boolean; var ActiveID: String): Integer;      // 0XB0.07
    function GetDeviceType(var DeviceTypeName: String): Integer;             // 0X30.08
    function GetStorageTimeRemaining(var TotalTC, AvailableTC: String; Extended: Boolean = False): Integer;    // 0X30.10 - Status1, 7
    function GetNumberOfIDsStored(var IDCount: Integer; Extended: Boolean = False): Integer; // 0X30.10 - Status2, 7
    function GetDiskStatus(var DiskStatus: TDiskStatus): Integer;            // 0X30.10 - Status3
    function GetSubSystemStatus(var SubSystemStatus: TSubSystemStatus): Integer; // 0X30.10 - Status4
    function GetStandardTime(var StandardTime: String): Integer;             // 0X30.10 - Status5
    function GetMinimumFreeSpacePercentage(var Percent: Integer): Integer;   // 0X30.10 - Status6
    function GetList(ListType: TListType; var RemainIDCount: Integer; var IDList: TStringList): Integer; // 0XB0.11
    function GetSize(ID: String; var DurationTC: String): Integer;           // 0XB0.14
    function GetIDsAddedToMainArchive(ListType: TListType; var RemainIDCount: Integer; var IDList: TStringList): Integer;         // 0XB0.15
    function GetIDRequest(ID: String; var IDRequest: TIDRequest): Integer;                              // 0XB0.16
    function GetAudioSampleRateAndMode(var AudioSampleRate: TAudioSampleRate; var AudioSampleMode: TAudioSampleMode): Integer; // 0X30.17 - Setting 2
    function GetCompressSystemBitRate(var SystemBitRate: Integer): Integer;  // 0X30.17 - Setting 3
    function GetCompressVideoBitRate(var VideoBitRate: Integer): Integer;    // 0X30.17 - Setting 4
    function GetCompressAudioBitRate(var AudioBitRate: Integer): Integer;    // 0X30.17 - Setting 5
    function GetVideoStandardAndResolution(var VideoStandard: TVideoStandard; var HorizontalResolution, VerticalResolution: Integer): Integer; // 0X30.17 - Setting 6
    function GetClosedCaption(var ClosedCaption: Boolean): Integer;          // 0X30.17 - Setting 7
    function GetIDsAdded(var RemainIDCount: Integer; var IDList: TStringList): Integer; // 0XB0.18
    function GetIDsDeleted(var RemainIDCount: Integer; var IDList: TStringList): Integer; // 0XB0.19
    function GetDecoderVideoStandard(var VideoStandard: TVideoStandard): Integer; // 0X30.23
    function GetSoftwareRevisionQuery(var Revision: String): Integer;        // 0X30.60
    function GetDecoderConfigurationQuery(var DecoderConfiguration: TDecoderConfiguration): Integer; // 0X30.61
    function GetAudioFormatQuery(PairID: Byte; var Format, Value: Integer): Integer; // 0X30.62
    function GetUserInfoQuery(Keyword: String; var Value: String): Integer;  // 0X30.63
    function GetUserInfoList(Keyword: String; var RemainCount: Integer; var Value: String): Integer; // 0X30.64
    function GetEmbededdAudoioQuery(var EmbeddedAudio: Boolean): Integer;    // 0X30.65
    function GetIDQuery(ID: String; var IDRequest: TIDRequest): Integer;     // 0XB0.6F
    function GetIDInfoVideoAttributes(ID: String; var VideoAttributes: TVideoAttributes): Integer; // 0XB0.70
    function GetIDInfoEncodeRates(ID: String; var EncodeRates: Integer): Integer; // 0XB0.70
    function GetIDInfoTimeCode(ID: String; var StartTC, DurationTC: String): Integer; // 0XB0.70
    function GetIDInfoAudio(ID: String; var Format1, Format2, Format3, Value1, Value2, Value3: Integer): Integer; // 0XB0.70
    function GetIDByteCount(ID: String; var Current, Final: Integer): Integer; // 0XB0.71
    function GetMediaParametersQuery(Cmd: Byte; var Parameter: Byte): Integer; // 0X30.72
    function GetParameterLimits(Cmd, Parameter: Byte; var Value: String): Integer; // 0X30.73
    function GetParametersSupported(Cmd, Parameter, OptParam: Byte; var Supported: Boolean): Integer; // 0X30.74
    function GetEncoderAutoStopQuery(var AutoStop: Boolean): Integer;        // 0X30.75
    function GetDropFrameQuery(var DropFrame: Boolean): Integer;             // 0X30.76
    function GetAudioQueQuery(var AudioQueMode: TAudioQueMode; var Continued: Boolean): Integer; // 0X30.77
    function GetVideoStandardQuery(var VideoStandard: TVideoStandard): Integer; // 0X30.78
    function GetGenLockModeQuery(var GenLockMode: Boolean): Integer;         // 0X30.79
    function GetSubcarrierAdjustQuery(var BurstPhase, HuePhase: Integer): Integer; // 0X30.7A
    function GetHorizontalSyncTimingQuery(var Value: Integer): Integer;      // 0X30.7B
    function GetVerticalLineInfoQuery(Nbr: Integer; var Line, Field: Integer): Integer; // 0X30.7C
    function GetDiskStorageSize(var Total, Available: Integer): Integer;     // 0X30.7D
    function GetProtocolQuery(var PortProtocol: TPortProtocol): Integer;     // 0X30.7E
    function GetAudioLevel(Level: Integer; var Value: Integer): Integer;     // 0X30.7F

    property PortStateStatus: TPortStateStatus read FPortStateStatus;
//    property PortSystemStatus: TPortSystemStatus read FPortSystemStatus;
    property CurrentTC: String read FCurrentTC;
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property DeviceID: Word read FDeviceID write SetDeviceID;
    property PortNumber: Integer read FPortNumber write SetPortNumber;

    property AutoStatus: Boolean read FAutoStatus write SetAutoStatus;

    property OnConnectChanged: TOnConnectChanged read FOnConnectChanged write FOnConnectChanged;
    property OnTimeCodeChanged: TOnTimeCodeChanged read FOnTimeCodeChanged write FOnTimeCodeChanged;
    property OnStateStatusChanged: TOnStateStatusChanged read FOnStateStatusChanged write FOnStateStatusChanged;
//    property OnSystemStatusChanged: TOnSystemStatusChanged read FOnSystemStatusChanged write FOnSystemStatusChanged; }
  end;

  TStatusThread = class(TThread)
  private
    FPinnacle: TWMPinnacle;
    FExecuteEvent: THandle;
    FCompleteEvent: THandle;
    FSaveConnected: Boolean;
    FSaveStateStatus: TPortStateStatus;
    FSaveTC: String;

    procedure DoStatus;
    procedure DoControl;
  protected
    procedure Execute; override;
  public
    constructor Create(APinnacle: TWMPinnacle);
    destructor Destroy; override;
  end;

implementation

{ TWMPinnacle }

constructor TWMPinnacle.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;
//  if SyncMode then OnDataEvent := DataEvent;

  ZeroMemory(@FPortStateStatus, SizeOf(TPortStateStatus));
//  ZeroMemory(@FPortSystemStatus, SizeOf(TPortSystemStatus)); 
  FCurrentTC := IDLE_TIMECODE;

  FConnected  := False;
  FAutoStatus := False;
end;

destructor TWMPinnacle.Destroy;
begin
  if Assigned(FStatusThread) then
  begin
    FStatusThread.Terminate;
    FreeAndNil(FStatusThread);
  end;

  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

{procedure TWMPinnacle.SetPortNumber(AValue: Integer);
begin
  if not (Abs(AValue) in [0..127]) then
  begin
    MessageDlg('Device ID must between 0 and 127 or between -127 and -1', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FPortNumber then FPortNumber := AValue;
end; }

procedure TWMPinnacle.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMPinnacle.SetDeviceID(AValue: Word);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

procedure TWMPinnacle.SetPortNumber(AValue: Integer);
begin
  if (csDesigning in ComponentState) or
     (csReading in ComponentState) then
  begin
    if AValue <> FPortNumber then FPortNumber := AValue;
  end;  
end;

procedure TWMPinnacle.SetAutoStatus(AValue: Boolean);
begin
  if FAutoStatus <> AValue then
  begin
    FAutoStatus := AValue;
    if FAutoStatus then
    begin
      FStatusThread := TStatusThread.Create(Self);
      FStatusThread.Resume;
    end
    else if Assigned(FStatusThread) then
    begin
      FStatusThread.Terminate;
      FreeAndNil(FStatusThread);
    end;
  end;
end;

function TWMPinnacle.CheckSum(AValue: AnsiString): Boolean;
var
  I, Len: Integer;
  CRC: Byte;
begin
  Result := False;

  Len := Length(AValue);
  CRC := 0;
  for I := 3 to Len - 1 do
    CRC := CRC + Ord(AValue[I]);
  CRC := not (CRC) + 1;

  Result := (CRC = Ord(AValue[Len]));
end;

function TWMPinnacle.SendCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: AnsiString;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  Buffer := AnsiChar($02)+ AnsiChar($02 + DataSize) + AnsiChar(CMD1) + AnsiChar(CMD2) + AnsiString(DataBuf);
  CheckSum := CMD1 + CMD2;
  for I := 1 to DataSize do
    CheckSum := CheckSum + Ord(DataBuf[I]);

  CheckSum := 0 - CheckSum;
  Buffer := Buffer + AnsiChar(CheckSum);

  ErrCnt := 0;
  while ErrCnt < MAX_RETRY do
  begin
    if SendData(Pointer(Buffer), DataSize + 5) = D_FALSE then
    begin
      Inc(ErrCnt);
      Continue;
    end
    else
    begin
      Result := D_OK;
      break;
    end;
  end;
end;

function TWMPinnacle.TransmitStatus(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

    ResetEvent(FSyncMsgEvent);
    FReceivedBuffer := '';
    FReceivedData := '';

    FCriticalSection.Enter;
    try
      if SendCommand(CMD1, CMD2, DataBuf, DataSize) = D_OK then
      begin
        R := WaitForSingleObject(FSyncMsgEvent, FTimeOut);
        case R of
          WAIT_OBJECT_0:
            begin
              Result := FLastResult;
            end;
          else Result := E_TIMEOUT;
         end;
      end;
    finally
      FCriticalSection.Leave;
    end;
end;

function TWMPinnacle.TransmitCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  if Assigned(FStatusThread) then ResetEvent(FStatusThread.FExecuteEvent);
  try
    if Assigned(FStatusThread) then R := WaitForSingleObject(FStatusThread.FCompleteEvent, INFINITE);

    ResetEvent(FSyncMsgEvent);
    FReceivedBuffer := '';
    FReceivedData := '';

    FCriticalSection.Enter;
    try
      if SendCommand(CMD1, CMD2, DataBuf, DataSize) = D_OK then
      begin
        R := WaitForSingleObject(FSyncMsgEvent, FTimeOut);
        case R of
          WAIT_OBJECT_0:
            begin
              Result := FLastResult;
            end;
          else Result := E_TIMEOUT;
         end;
      end;
    finally
      FCriticalSection.Leave;
    end;
  finally
    if Assigned(FStatusThread) then SetEvent(FStatusThread.FExecuteEvent);
  end;
end;

function TWMPinnacle.CmdWhileBusy: Integer;
var
  PortStateStatus: TPortStateStatus;
begin
  repeat
    GetPortStateStatus(PortStateStatus);
//    Application.ProcessMessages;
//    Sleep(30);
  until not PortStateStatus.PortBusy;
end;

procedure TWMPinnacle.DataEvent;
var
  ByteCount: Integer;
begin
  inherited;
  if Length(FReceivedBuffer) < 1 then exit;
  case FReceivedBuffer[1] of
    #5: // NAK
      begin
        if Length(FReceivedBuffer) < 2 then exit;
        if (Ord(FReceivedBuffer[2]) and PINNACLE_NAK_UNDEFINED) > 0 then FLastResult := E_NAK_UNDEFINED
        else if (Ord(FReceivedBuffer[2]) and PINNACLE_NAK_SYNTAX) > 0 then FLastResult := E_NAK_SYNTAX
        else if (Ord(FReceivedBuffer[2]) and PINNACLE_NAK_CHECKSUM) > 0 then FLastResult := E_NAK_CHECKSUM
        else if (Ord(FReceivedBuffer[2]) and PINNACLE_NAK_PARITY) > 0 then FLastResult := E_NAK_PARITY
        else if (Ord(FReceivedBuffer[2]) and PINNACLE_NAK_OVERRUN) > 0 then FLastResult := E_NAK_OVERRUN
        else if (Ord(FReceivedBuffer[2]) and PINNACLE_NAK_FRAMING) > 0 then FLastResult := E_NAK_FRAMING
        else if (Ord(FReceivedBuffer[2]) and PINNACLE_NAK_TIMEOUT) > 0 then FLastResult := E_NAK_TIMEOUT
        else FLastResult := E_NAK_IGNORED;
        SetEvent(FSyncMsgEvent);
        FReceivedBuffer := '';
      end;
    #4: // ACK
      begin
        FLastResult := D_OK;
        SetEvent(FSyncMsgEvent);
        FReceivedBuffer := '';
      end;
    #2:
      begin
        if Length(FReceivedBuffer) < 2 then exit;
        ByteCount := Ord(FReceivedBuffer[2]);
        if Length(FReceivedBuffer) = ByteCount + 3 then
        begin
          if CheckSum(FReceivedBuffer) then
          begin
  //          ByteCount := Ord(FReceivedBuffer[2]);

//            SetLength(FReceivedData, ByteCount);
//            CopyMemory(PChar(FReceivedData), @FReceivedBuffer[3], ByteCount);

            FReceivedData := System.Copy(FReceivedBuffer, 3, ByteCount);
            FLastResult := D_OK;
          end
          else FLastResult := E_NAK_CHECKSUM;
          SetEvent(FSyncMsgEvent);
          FReceivedBuffer := '';
        end
        else if (ByteCount <= 0) or (Length(FReceivedBuffer) > ByteCount + 3) then
        begin
          FLastResult := D_FALSE;
          SetEvent(FSyncMsgEvent);
          FReceivedBuffer := '';
        end;
      end;
    else
    begin
      FLastResult := D_FALSE;
      SetEvent(FSyncMsgEvent);
      FReceivedBuffer := '';
    end;
  end;
end;

{ System Control 0X.XX }

function TWMPinnacle.SetProtocol(PortProtocol: TPortProtocol; Continue: Boolean): Integer;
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

function TWMPinnacle.GetDeviceTypeName(var DeviceTypeName: String): Integer;
begin
  DeviceTypeName := '';

  Result := TransmitCommand($00, $11, '', 0);
  if Result = D_OK then
  begin
    DeviceTypeName := FReceivedData;
  end;
end;

function TWMPinnacle.ArchiveDelete(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($80, $14, Buffer, Length(Buffer));
end;

function TWMPinnacle.DeleteProtect(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($80, $15, Buffer, Length(Buffer));
end;

function TWMPinnacle.DeleteUnProtect(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($80, $16, Buffer, Length(Buffer));
end;

{ Immediate Command 1X.XX }

function TWMPinnacle.Stop: Integer;
begin
  Result := TransmitCommand($10, $00, '', 0);
end;

function TWMPinnacle.Play: Integer;
begin
  Result := TransmitCommand($10, $01, '', 0);
end;

function TWMPinnacle.Rec: Integer;
begin
  Result := TransmitCommand($10, $02, '', 0);
end;

function TWMPinnacle.Pause: Integer;
begin
  Result := TransmitCommand($10, $04, '', 0);
end;

function TWMPinnacle.Step: Integer;
begin
  Result := TransmitCommand($10, $05, '', 0);
end;

function TWMPinnacle.Continue: Integer;
begin
  Result := TransmitCommand($10, $06, '', 0);
end;

function TWMPinnacle.Jog(Value: Integer): Integer;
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

function TWMPinnacle.Shuttle(Value: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := IntToAnsiStringR3(Value);
  Result := TransmitCommand($10, $08, Buffer, Length(Buffer));
end;

{ Preset/Select Commands }

function TWMPinnacle.IDRename(SourceID, TargetID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(SourceID)) + SourceID +
            AnsiChar(Length(TargetID)) + TargetID;
  Result := TransmitCommand($A0, $1D, Buffer, Length(Buffer));
end;

function TWMPinnacle.NewCopy(SourceID, TargetID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(SourceID)) + SourceID +
            AnsiChar(Length(TargetID)) + TargetID;
  Result := TransmitCommand($A0, $1F, Buffer, Length(Buffer));
end;

function TWMPinnacle.ClosePort(PortNumber: Integer): Integer;
var
  Port: Integer;
  Buffer: AnsiString;
begin
  if PortNumber < 0 then Port := 128 + Abs(PortNumber)
  else Port := PortNumber;

  Buffer := AnsiChar(Port);
  Result := TransmitCommand($20, $21, Buffer, 1);
end;

function TWMPinnacle.SelectPort(PortNumber: Integer): Integer;
var
  Port: Integer;
  Buffer: AnsiString;
begin
  Result := D_FALSE;

  if PortNumber < 0 then Port := 128 + Abs(PortNumber)
  else Port := PortNumber;

  Buffer := AnsiChar(Port);
  Result := TransmitCommand($20, $22, Buffer, 1);
end;

function TWMPinnacle.RecordCue(ID: String; DurationTC: String): Integer;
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

function TWMPinnacle.PlayCue(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $24, Buffer, Length(Buffer));
end;

function TWMPinnacle.PlayCueWithData(ID, StartTC, DurationTC: String): Integer;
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

function TWMPinnacle.IDDelete(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $26, Buffer, Length(Buffer));
end;

function TWMPinnacle.MarkArchiveGet(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $27, Buffer, Length(Buffer));
end;

function TWMPinnacle.DiskClear: Integer;
begin
  Result := TransmitCommand($20, $29, '', 0);
end;

function TWMPinnacle.ArchivePut(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $2A, Buffer, Length(Buffer));
end;

function TWMPinnacle.SetMinimumFreeSpace(Percent: Integer): Integer;
var
  Buffer: AnsiString;
begin
  // Free Space Percent 1 Byte
  Buffer := AnsiChar(Percent);
  Result := TransmitCommand($20, $2B, Buffer, Length(Buffer));
end;

function TWMPinnacle.RecordCueWithData(ID, StartTC, DurationTC: String): Integer; 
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

function TWMPinnacle.Preset: Integer;
begin
  Result := TransmitCommand($20, $30, '', 0);
end;

function TWMPinnacle.SetSystemBitRate(BitRate: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := IntToAnsiStringR(BitRate);
  Result := TransmitCommand($20, $31, Buffer, Length(Buffer));
end;

function TWMPinnacle.SetVideoStandard(Value: TVideoStandard): Integer;
var
  Buffer: AnsiString;
begin
  // NTSC = 0, PAL = 1
  if Value = vsNTSC then Buffer := AnsiChar($00)
  else Buffer := AnsiChar($01);
  Result := TransmitCommand($20, $3D, Buffer, Length(Buffer));
end;

function TWMPinnacle.SetVertLineInfo(Nbr, Line, Field: Byte): Integer;
var
  Buffer: AnsiString;
begin
  // NBR = 1~6
  // LINE = 0, 7~22
  // FIELD = 1, 2
  Buffer := AnsiChar(Nbr) + AnsiChar(Line) + AnsiChar(Field);
  Result := TransmitCommand($20, $3F, Buffer, Length(Buffer));
end;

function TWMPinnacle.SetGPI(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  // GPI Disable = 0, GPI Enable = 1
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);
  Result := TransmitCommand($20, $40, Buffer, Length(Buffer));
end;

function TWMPinnacle.SetSubcarrierAdjust(BurstPhase, HuePhase: SmallInt): Integer;
var
  Buffer: AnsiString;
begin
  // BURST PHASE = -1800~1800
  // HUE PHASE = -1800~1800
  Buffer := SmallIntToAnsiStringR(BurstPhase * 10) + SmallIntToAnsiStringR(HuePhase * 10);
  Result := TransmitCommand($20, $41, Buffer, Length(Buffer));
end;

function TWMPinnacle.SetHorizentalSyncTiming(Value: Byte): Integer;
var
  Buffer: AnsiString;
begin
  // Horizental Sync Offset = 0~8191
  Buffer := AnsiChar(Value);
  Result := TransmitCommand($20, $42, Buffer, Length(Buffer));
end;

function TWMPinnacle.LouthCopy(SourceID: String; SourceNode, TargetNode: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(SourceID)) + SourceID + AnsiChar(SourceNode) + AnsiChar(TargetNode);
  Result := TransmitCommand($A0, $50, Buffer, Length(Buffer));
end;

function TWMPinnacle.CopyTerminate(TargetNode: Byte; ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(TargetNode) + AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $52, Buffer, Length(Buffer));
end;

function TWMPinnacle.Copy(SourceNode: Byte; SourceID: String; BitMask, TargetNode: Byte; TargetID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(SourceNode) + AnsiChar(Length(SourceID)) + SourceID +
            AnsiChar(BitMask) +
            AnsiChar(TargetNode) + AnsiChar(Length(TargetID)) + TargetID;
  Result := TransmitCommand($A0, $53, Buffer, Length(Buffer));
end;

function TWMPinnacle.UserInfoOpen(Mode: Byte; ID: String): Integer;
var
  Buffer: AnsiString;
begin
  // Mode Read = 1, Write = 2, Read/Write = 3
  Buffer := AnsiChar(Mode) + AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($A0, $60, Buffer, Length(Buffer));
end;

function TWMPinnacle.UserInfoClose: Integer;
begin
  Result := TransmitCommand($A0, $61, '', 0);
end;

function TWMPinnacle.UserInfoAdd(KeyWord, Value: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(KeyWord)) + KeyWord +
            AnsiChar(Length(Value)) + Value;
  Result := TransmitCommand($20, $62, Buffer, Length(Buffer));
end;

function TWMPinnacle.UserInfoModify(KeyWord, Value: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(KeyWord)) + KeyWord +
            AnsiChar(Length(Value)) + Value;
  Result := TransmitCommand($20, $63, Buffer, Length(Buffer));
end;

function TWMPinnacle.UserInfoDelete(KeyWord: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(KeyWord)) + KeyWord;
  Result := TransmitCommand($20, $64, Buffer, Length(Buffer));
end;

function TWMPinnacle.SetEmbeddedAudio(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  // Disable = 0, Enable = 1
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);
  Result := TransmitCommand($20, $65, Buffer, Length(Buffer));
end;

function TWMPinnacle.PlayCueWithFrame(ID: String; Position, Duration: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID +
            IntToAnsiString(Position) +
            IntToAnsiString(Duration);

  Result := TransmitCommand($A0, $66, Buffer, Length(Buffer));
end;

function TWMPinnacle.OutputProgramID(ProgramID: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := IntToAnsiString2(ProgramID);

  Result := TransmitCommand($20, $67, Buffer, Length(Buffer));
end;

function TWMPinnacle.SetGenLockMode(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  // OFF = 0, ON = 1
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);
  Result := TransmitCommand($20, $70, Buffer, Length(Buffer));
end;

function TWMPinnacle.SetDecoderConfiguration(Value: Integer): Integer;
var
  Buffer: AnsiString;
begin
  // Last frame fades to black = 0, Last frame freezes unless stopped off = 1
  Buffer := IntToAnsiString(Value);
  Result := TransmitCommand($20, $71, Buffer, Length(Buffer));
end;

function TWMPinnacle.SetDropFrame(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  // None Drop Frame = 0, Drop Frame = 1
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);
  Result := TransmitCommand($20, $72, Buffer, Length(Buffer));
end;

function TWMPinnacle.SetEncoderAutoStop(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  // Auto Stop Disable = 0, Enable = 1
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);
  Result := TransmitCommand($20, $73, Buffer, Length(Buffer));
end;

function TWMPinnacle.TimeDelayRecordCue(ID, DurationTC, MaxTimeTC: String): Integer;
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

function TWMPinnacle.TimeDelayRecordCueWithData(ID, StartTC, DurationTC, MaxTimeTC: String): Integer;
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

function TWMPinnacle.TimeDelay(ID: String; DecoderPort: Integer; TimeDelayTC, MarkInTC, DurationTC: String): Integer;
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

function TWMPinnacle.CancelTimeDelay(ID: String; DecoderPort: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID + AnsiChar(DecoderPort);
  Result := TransmitCommand($A0, $77, Buffer, Length(Buffer));
end;

function TWMPinnacle.AudioCue(Value1, Value2: Byte): Integer;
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

function TWMPinnacle.SetMediaParameters(Cmd, Parameter: Byte): Integer;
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

function TWMPinnacle.SetAudioFormat(PairID, Format, Value: Byte): Integer;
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

function TWMPinnacle.SetStartOfClip(ID, StartTC: String): Integer;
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

function TWMPinnacle.Open(PortNumber: Integer; LockMode: Byte): Integer;
var
  Port: Integer;
  Buffer: AnsiString;
begin
  Result := D_FALSE;

  if PortNumber < 0 then Port := 128 + Abs(PortNumber)
  else Port := PortNumber;

  Buffer := AnsiChar(Port) + AnsiChar(LockMode);
  if TransmitCommand($30, $01, Buffer, Length(Buffer)) = D_OK then
  begin
    case Ord(FReceivedData[3]) of
      0: Result := D_FALSE;
      1: Result := D_OK;
      else Result := D_FALSE;
    end;

    if Result = D_OK then FPortNumber := PortNumber
    else FPortNumber := 0;
  end;
end;

function TWMPinnacle.GetNext(var RemainIDCount: Integer; var IDList: TStringList): Integer;
var
  IDs: String;
  IDLen: Integer;
  ID: String;
begin
  Result := D_FALSE;
  RemainIDCount := 0;

  if IDList = nil then exit;
  IDList.Clear;

  Result := TransmitCommand($B0, $02, '', 0);

  if Result = D_OK then
  begin
    RemainIDCount := PAnsiCharToSmallIntR(@FReceivedData[3]);

    IDs := System.Copy(FReceivedData, 3, Length(FReceivedData));
    while Length(IDs) > 0 do
    begin
      IDLen := Ord(IDs[1]);
      ID := System.Copy(IDs, 2, IDLen);
      IDList.Add(ID);

      IDs := System.Copy(IDs, IDLen + 2, Length(IDs));
    end;
  end;
end;

{function TWMPinnacle.GetLastStatus(var PortStateStatus: TPortStateStatusValue; var PortSystemStatus: TPortSystemStatus): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
end; }

// PortStatus 1
function TWMPinnacle.GetPortStateStatus(var PortStateStatus: TPortStateStatus): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ZeroMemory(@PortStateStatus, SizeOf(TPortStateStatus));

  Buffer := AnsiChar($01);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
//    ShowMessage(PAnsiCharToHexCode(PChar(FReceivedData), Length(FReceivedData)));
    PortStateStatus.Idle        := (Ord(FReceivedData[4]) and $01) > 0;
    PortStateStatus.Cue         := (Ord(FReceivedData[4]) and $02) > 0;
    PortStateStatus.PlayRecord  := (Ord(FReceivedData[4]) and $04) > 0;
    PortStateStatus.Still       := (Ord(FReceivedData[4]) and $08) > 0;
    PortStateStatus.Jog         := (Ord(FReceivedData[4]) and $10) > 0;
    PortStateStatus.Shuttle     := (Ord(FReceivedData[4]) and $20) > 0;
    PortStateStatus.PortBusy    := (Ord(FReceivedData[4]) and $40) > 0;
    PortStateStatus.CueDone     := (Ord(FReceivedData[4]) and $80) > 0;
  end;
end;

// PortStatus 2, 7
function TWMPinnacle.GetPortSystemStatus(var PortSystemStatus: TPortSystemStatus; Extend: Boolean = True): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ZeroMemory(@PortSystemStatus, SizeOf(TPortSystemStatus));

  if Extend then Buffer := AnsiChar($42)
  else Buffer := AnsiChar($02);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    PortSystemStatus.IDsAdded           := (Ord(FReceivedData[4]) and $02) > 0;
    PortSystemStatus.IDsDeleted         := (Ord(FReceivedData[4]) and $04) > 0;
    PortSystemStatus.IDsAddedToPeerArch := (Ord(FReceivedData[4]) and $08) > 0;

    if Extend then
      PortSystemStatus.NoTimeCode := (Ord(FReceivedData[5]) and $01) > 0
    else PortSystemStatus.NoTimeCode := False;
  end;
end;

// PortStatus 3
function TWMPinnacle.GetPortErrorStatus(var PortErrorStatus: TPortErrorStatus): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ZeroMemory(@PortErrorStatus, SizeOf(TPortErrorStatus));

  Buffer := AnsiChar($04);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
//    ShowMessage(PAnsiCharToHexCode(PChar(FReceivedData), Length(FReceivedData)));
    PortErrorStatus.SystemError         := (Ord(FReceivedData[4]) and $01) > 0;
    PortErrorStatus.IllegalValue        := (Ord(FReceivedData[4]) and $02) > 0;
    PortErrorStatus.InvalidPort         := (Ord(FReceivedData[4]) and $04) > 0;
    PortErrorStatus.WrongPortType       := (Ord(FReceivedData[4]) and $08) > 0;
    PortErrorStatus.PortLocked          := (Ord(FReceivedData[4]) and $10) > 0;
    PortErrorStatus.NotEnoughDiskSpace  := (Ord(FReceivedData[4]) and $20) > 0;
    PortErrorStatus.CmdWhileBusy        := (Ord(FReceivedData[4]) and $40) > 0;
    PortErrorStatus.NotSupported        := (Ord(FReceivedData[4]) and $80) > 0;

    PortErrorStatus.InvalidID           := (Ord(FReceivedData[5]) and $01) > 0;
    PortErrorStatus.IDNotFound          := (Ord(FReceivedData[5]) and $02) > 0;
    PortErrorStatus.IDAleadyExists      := (Ord(FReceivedData[5]) and $04) > 0;
    PortErrorStatus.IDStillRecording    := (Ord(FReceivedData[5]) and $08) > 0;
    PortErrorStatus.IDCuedOrPlaying     := (Ord(FReceivedData[5]) and $10) > 0;
    PortErrorStatus.XFerFailed          := (Ord(FReceivedData[5]) and $20) > 0;
    PortErrorStatus.XFerComplete        := (Ord(FReceivedData[5]) and $40) > 0;
    PortErrorStatus.IDDeleteProtected   := (Ord(FReceivedData[5]) and $80) > 0;

    PortErrorStatus.NotInCueState       := (Ord(FReceivedData[6]) and $01) > 0;
    PortErrorStatus.CueNotDone          := (Ord(FReceivedData[6]) and $02) > 0;
    PortErrorStatus.PortNotIdle         := (Ord(FReceivedData[6]) and $04) > 0;
    PortErrorStatus.PortActive          := (Ord(FReceivedData[6]) and $08) > 0;
    PortErrorStatus.PortIdle            := (Ord(FReceivedData[6]) and $10) > 0;
    PortErrorStatus.OperationFailed     := (Ord(FReceivedData[6]) and $20) > 0;

    PortErrorStatus.SystemReboot        := (Ord(FReceivedData[6]) and $80) > 0;
  end;
end;

// PortStatus 4
function TWMPinnacle.GetPortSettings(var PortSettings: TPortSettings): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ZeroMemory(@PortSettings, SizeOf(TPortSettings));

  Buffer := AnsiChar($10);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    PortSettings.Off        := (Ord(FReceivedData[4]) and $01) > 0;
    PortSettings.Composite  := (Ord(FReceivedData[4]) and $02) > 0;
    PortSettings.SVideo     := (Ord(FReceivedData[4]) and $04) > 0;
    PortSettings.YUV        := (Ord(FReceivedData[4]) and $08) > 0;
    PortSettings.D1         := (Ord(FReceivedData[4]) and $10) > 0;
    PortSettings.GPIEnabled := (Ord(FReceivedData[4]) and $80) > 0;
  end;
end;

// PortStatus 5
function TWMPinnacle.GetPortSupportedMediaFormats(var PortSupportedMediaFormats: TPortSupportedMediaFormats): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ZeroMemory(@PortSupportedMediaFormats, SizeOf(TPortSupportedMediaFormats));

  Buffer := AnsiChar($20);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    PortSupportedMediaFormats.JPEG    := (Ord(FReceivedData[4]) and $01) > 0;
    PortSupportedMediaFormats.MPEG420 := (Ord(FReceivedData[5]) and $01) > 0;
    PortSupportedMediaFormats.MPEG422 := (Ord(FReceivedData[6]) and $01) > 0;
  end;
end;

function TWMPinnacle.GetPositionRequest(PositionType: TPositionType; var TC: String): Integer; // 0X30.06
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Word;
begin
  TC := IDLE_TIMECODE;

  case PositionType of
    ptRemain: Buffer := AnsiChar($00);
    ptCurrent: Buffer := AnsiChar($01);
    else Buffer := AnsiChar($00);
  end;

  Result := TransmitCommand($30, $06, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Frame    := BCDToInt(Ord(FReceivedData[4]));
    Second   := BCDToInt(Ord(FReceivedData[5]));
    Minute   := BCDToInt(Ord(FReceivedData[6]));
    Hour     := BCDToInt(Ord(FReceivedData[7]));

    TC       := EncodeTimeCode(Hour, Minute, Second, Frame);
  end;
end;

function TWMPinnacle.GetActiveID(var Activate: Boolean; var ActiveID: String): Integer;
var
  ActiveIDLen: Integer;
begin
  Activate := False;
  ActiveID := '';

  Result := TransmitCommand($B0, $07, '', 0);

  if Result = D_OK then
  begin
    Activate := Ord(FReceivedData[3]) = 1;
    if Activate then
    begin
      ActiveIDLen := Ord(FReceivedData[4]);
      ActiveID    := System.Copy(FReceivedData, 5, ActiveIDLen);
    end
    else ActiveID := '';
  end;
end;

function TWMPinnacle.GetDeviceType(var DeviceTypeName: String): Integer;
begin
  DeviceTypeName := '';

  Result := TransmitCommand($30, $08, '', 0);

  if Result = D_OK then
  begin
    DeviceTypeName := System.Copy(FReceivedData, 3, Length(FReceivedData));
  end;
end;

// System Status 1, 7
function TWMPinnacle.GetStorageTimeRemaining(var TotalTC, AvailableTC: String; Extended: Boolean = False): Integer;
var
  Buffer: AnsiString;
  Hour1, Hour2, Hour, Minute, Second, Frame: Word;
begin
  TotalTC     := IDLE_TIMECODE;
  AvailableTC := IDLE_TIMECODE;
  
  if Extended then Buffer := AnsiChar($41)
  else Buffer := AnsiChar($01);

  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Extended then
    begin
      Frame   := BCDToInt(Ord(FReceivedData[4]));
      Second  := BCDToInt(Ord(FReceivedData[5]));
      Minute  := BCDToInt(Ord(FReceivedData[6]));
      Hour    := BCDToInt(Ord(FReceivedData[7])) +
                 BCDToInt(Ord(FReceivedData[8])) * 100 +
                 BCDToInt(Ord(FReceivedData[9])) * 10000;
      TotalTC := EncodeTimeCode(Hour, Minute, Second, Frame, True);

      Frame   := BCDToInt(Ord(FReceivedData[10]));
      Second  := BCDToInt(Ord(FReceivedData[11]));
      Minute  := BCDToInt(Ord(FReceivedData[12]));
      Hour    := BCDToInt(Ord(FReceivedData[13])) +
                 BCDToInt(Ord(FReceivedData[14])) * 100 +
                 BCDToInt(Ord(FReceivedData[15])) * 10000;
      AvailableTC := EncodeTimeCode(Hour, Minute, Second, Frame, True);
    end
    else
    begin
      Frame   := BCDToInt(Ord(FReceivedData[4]));
      Second  := BCDToInt(Ord(FReceivedData[5]));
      Minute  := BCDToInt(Ord(FReceivedData[6]));
      Hour    := BCDToInt(Ord(FReceivedData[7]));
      TotalTC := EncodeTimeCode(Hour, Minute, Second, Frame);

      Frame   := BCDToInt(Ord(FReceivedData[8]));
      Second  := BCDToInt(Ord(FReceivedData[9]));
      Minute  := BCDToInt(Ord(FReceivedData[10]));
      Hour    := BCDToInt(Ord(FReceivedData[11]));
      AvailableTC := EncodeTimeCode(Hour, Minute, Second, Frame);
    end;
  end;
end;

// System Status 2, 7
function TWMPinnacle.GetNumberOfIDsStored(var IDCount: Integer; Extended: Boolean = False): Integer;
var
  Buffer: AnsiString;
begin
  IDCount := 0;

  if Extended then Buffer := AnsiChar($42)
  else Buffer := AnsiChar($02);

  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Extended then IDCount := PAnsiCharToIntR(@FReceivedData[4])
    else IDCount := PAnsiCharToSmallIntR(@FReceivedData[4]);
  end;
end;

// System Status 3
function TWMPinnacle.GetDiskStatus(var DiskStatus: TDiskStatus): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@DiskStatus, SizeOf(TDiskStatus));

  Buffer := AnsiChar($04);
  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    DiskStatus.DiskNearFull := (Ord(FReceivedData[4]) and $01) > 0;
  end;
end;

// System Status 4
function TWMPinnacle.GetSubSystemStatus(var SubSystemStatus: TSubSystemStatus): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@SubSystemStatus, SizeOf(TSubSystemStatus));

  Buffer := AnsiChar($08);
  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    SubSystemStatus.PeerAvailable := (Ord(FReceivedData[4]) and $01) > 0;

    SubSystemStatus.LocalArchiveAvailable   := (Ord(FReceivedData[5]) and $01) > 0;
    SubSystemStatus.SystemArchiveAvailable  := (Ord(FReceivedData[5]) and $02) > 0;
    SubSystemStatus.LocalArchiveFull        := (Ord(FReceivedData[5]) and $04) > 0;
    SubSystemStatus.SystemArchiveFull       := (Ord(FReceivedData[5]) and $08) > 0;
  end;
end;

// System Status 5
function TWMPinnacle.GetStandardTime(var StandardTime: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Word;
begin
  StandardTime := IDLE_TIMECODE;

  Buffer := AnsiChar($10);
  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Frame   := BCDToInt(Ord(FReceivedData[4]));
    Second  := BCDToInt(Ord(FReceivedData[5]));
    Minute  := BCDToInt(Ord(FReceivedData[6]));
    Hour    := BCDToInt(Ord(FReceivedData[7]));
    StandardTime := EncodeTimeCode(Hour, Minute, Second, Frame);
  end;
end;

// System Status 6
function TWMPinnacle.GetMinimumFreeSpacePercentage(var Percent: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Percent := 0;

  Buffer := AnsiChar($20);
  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Percent := Ord(FReceivedData[4]);
  end;
end;

function TWMPinnacle.GetList(ListType: TListType; var RemainIDCount: Integer; var IDList: TStringList): Integer;
var
  Buffer: AnsiString;

  IDs, ID: String;
  IDLen: Integer;
begin
  Result := D_FALSE;
  RemainIDCount := 0;

  if IDList = nil then exit;
  IDList.Clear;

  case ListType of
    ltAlphaNumeric: Buffer := AnsiChar($00);
    ltFIFO: Buffer := Char($01);
    else Buffer := AnsiChar($00);
  end;

  Result := TransmitCommand($B0, $11, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    RemainIDCount := PAnsiCharToSmallIntR(@FReceivedData[3]);

    IDs := TrimRight(System.Copy(FReceivedData, 5, Length(FReceivedData)));
    while Length(IDs) > 0 do
    begin
      IDLen := Ord(IDs[1]);
      ID := System.Copy(IDs, 2, IDLen);
      IDList.Add(ID);

      IDs := System.Copy(IDs, IDLen + 2, Length(IDs));
    end;
  end;
end;

function TWMPinnacle.GetSize(ID: String; var DurationTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Word;
begin
  DurationTC := IDLE_TIMECODE;

  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $14, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Frame   := BCDToInt(Ord(FReceivedData[3]));
    Second  := BCDToInt(Ord(FReceivedData[4]));
    Minute  := BCDToInt(Ord(FReceivedData[5]));
    Hour    := BCDToInt(Ord(FReceivedData[6]));
    DurationTC := EncodeTimeCode(Hour, Minute, Second, Frame);
  end;  
end;

function TWMPinnacle.GetIDsAddedToMainArchive(ListType: TListType; var RemainIDCount: Integer; var IDList: TStringList): Integer;
var
  Buffer: AnsiString;

  IDs, ID: String;
  IDLen: Integer;
begin
  Result := D_FALSE;
  RemainIDCount := 0;

  if IDList = nil then exit;
  IDList.Clear;

  case ListType of
    ltAlphaNumeric: Buffer := AnsiChar($00);
    ltFIFO: Buffer := Char($01);
    else Buffer := AnsiChar($00);
  end;

  Result := TransmitCommand($B0, $15, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    RemainIDCount := PAnsiCharToSmallIntR(@FReceivedData[3]);

    IDs := System.Copy(FReceivedData, 5, Length(FReceivedData));
    while Length(IDs) > 0 do
    begin
      IDLen := Ord(IDs[1]);
      ID := System.Copy(IDs, 2, IDLen);
      IDList.Add(ID);

      IDs := System.Copy(IDs, IDLen + 2, Length(IDs));
    end;
  end;
end;

function TWMPinnacle.GetIDRequest(ID: String; var IDRequest: TIDRequest): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@IDRequest, SizeOf(TIDRequest));

  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $16, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    IDRequest.InDisk            := (Ord(FReceivedData[3]) and $01) > 0;
    IDRequest.InMarkedForXFer   := (Ord(FReceivedData[3]) and $02) > 0;
    IDRequest.InRemoteSystem    := (Ord(FReceivedData[3]) and $04) > 0;
    IDRequest.DeleteProtected   := (Ord(FReceivedData[3]) and $08) > 0;
    IDRequest.InArchive         := (Ord(FReceivedData[3]) and $10) > 0;
    IDRequest.ArchivePending    := (Ord(FReceivedData[3]) and $20) > 0;
    IDRequest.InXFer            := (Ord(FReceivedData[3]) and $40) > 0;
    IDRequest.OperationPending  := (Ord(FReceivedData[3]) and $80) > 0;
  end;
end;

function TWMPinnacle.GetAudioSampleRateAndMode(var AudioSampleRate: TAudioSampleRate; var AudioSampleMode: TAudioSampleMode): Integer;
var
  Buffer: AnsiString;
begin
  AudioSampleRate := srUnKnown;
  AudioSampleMode := smUnKnown;

  Buffer := AnsiChar($02);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    case Ord(FReceivedData[3]) of
      $01: AudioSampleRate := sr32000;
      $02: AudioSampleRate := sr44100;
      $04: AudioSampleRate := sr48000;
      else AudioSampleRate := srUnKnown;
    end;

    case Ord(FReceivedData[4]) of
      $01: AudioSampleMode := smStereo;
      $02: AudioSampleMode := smDual;
      $04: AudioSampleMode := smJoint;
      $08: AudioSampleMode := smMono;
      else AudioSampleMode := smUnKnown;
    end;
  end;
end;

function TWMPinnacle.GetCompressSystemBitRate(var SystemBitRate: Integer): Integer;
var
  Buffer: AnsiString;
begin
  SystemBitRate := 0;

  Buffer := AnsiChar($04);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    SystemBitRate := PAnsiCharToIntR(@FReceivedData[3]);
  end;
end;

function TWMPinnacle.GetCompressVideoBitRate(var VideoBitRate: Integer): Integer;
var
  Buffer: AnsiString;
begin
  VideoBitRate := 0;

  Buffer := AnsiChar($08);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    VideoBitRate := PAnsiCharToSmallIntR(@FReceivedData[3]);
  end;
end;

function TWMPinnacle.GetCompressAudioBitRate(var AudioBitRate: Integer): Integer;
var
  Buffer: AnsiString;
begin
  AudioBitRate := 0;

  Buffer := AnsiChar($10);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    AudioBitRate := PAnsiCharToSmallIntR(@FReceivedData[3]);
  end;
end;

function TWMPinnacle.GetVideoStandardAndResolution(var VideoStandard: TVideoStandard; var HorizontalResolution, VerticalResolution: Integer): Integer;
var
  Buffer: AnsiString;
begin
  VideoStandard         := vsNTSC;
  HorizontalResolution  := 0;
  VerticalResolution    := 0;

  Buffer := AnsiChar($20);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    case Ord(FReceivedData[3]) of
      $00: VideoStandard := vsNTSC;
      $01: VideoStandard := vsPAL;
      else VideoStandard := vsNTSC;
    end;

    HorizontalResolution := PAnsiCharToSmallIntR(@FReceivedData[4]);
    VerticalResolution   := PAnsiCharToSmallIntR(@FReceivedData[6]);
  end;
end;

function TWMPinnacle.GetClosedCaption(var ClosedCaption: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  ClosedCaption := False;

  Buffer := AnsiChar($40);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    ClosedCaption := (Ord(FReceivedData[3]) = $01);
  end;
end;

function TWMPinnacle.GetIDsAdded(var RemainIDCount: Integer; var IDList: TStringList): Integer;
var
  IDs, ID: String;
  IDLen: Integer;
begin
  Result := D_FALSE;
  RemainIDCount := 0;

  if IDList = nil then exit;
  IDList.Clear;

  Result := TransmitCommand($B0, $18, '', 0);
  if Result = D_OK then
  begin
    RemainIDCount := PAnsiCharToSmallIntR(@FReceivedData[3]);

    IDs := System.Copy(FReceivedData, 5, Length(FReceivedData));
    while Length(IDs) > 0 do
    begin
      IDLen := Ord(IDs[1]);
      ID := System.Copy(IDs, 2, IDLen);
      IDList.Add(ID);

      IDs := System.Copy(IDs, IDLen + 2, Length(IDs));
    end;
  end;
end;

function TWMPinnacle.GetIDsDeleted(var RemainIDCount: Integer; var IDList: TStringList): Integer;
var
  IDs, ID: String;
  IDLen: Integer;
begin
  Result := D_FALSE;
  RemainIDCount := 0;

  if IDList = nil then exit;
  IDList.Clear;

  Result := TransmitCommand($B0, $19, '', 0);
  if Result = D_OK then
  begin
    RemainIDCount := PAnsiCharToSmallIntR(@FReceivedData[3]);

    IDs := System.Copy(FReceivedData, 5, Length(FReceivedData));
    while Length(IDs) > 0 do
    begin
      IDLen := Ord(IDs[1]);
      ID := System.Copy(IDs, 2, IDLen);
      IDList.Add(ID);

      IDs := System.Copy(IDs, IDLen + 2, Length(IDs));
    end;
  end;
end;

function TWMPinnacle.GetDecoderVideoStandard(var VideoStandard: TVideoStandard): Integer;
var
  Buffer: AnsiString;
begin
  VideoStandard := vsNTSC;

  Buffer := AnsiChar($20);
  Result := TransmitCommand($30, $23, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    case Ord(FReceivedData[3]) of
      $00: VideoStandard := vsNTSC;
      $01: VideoStandard := vsPAL;
      else VideoStandard := vsNTSC;
    end;
  end;
end;

function TWMPinnacle.GetSoftwareRevisionQuery(var Revision: String): Integer;
begin
  Revision := '';

  Result := TransmitCommand($30, $60, '', 0);
  if Result = D_OK then
  begin
    Revision := System.Copy(FReceivedData, 3, Length(FReceivedData));
  end;
end;

function TWMPinnacle.GetDecoderConfigurationQuery(var DecoderConfiguration: TDecoderConfiguration): Integer;
begin
  ZeroMemory(@DecoderConfiguration, SizeOf(TDecoderConfiguration));

  Result := TransmitCommand($30, $61, '', 0);
  if Result = D_OK then
  begin
    DecoderConfiguration.LastFrame  := (Ord(FReceivedData[6]) and $01) > 0;
    DecoderConfiguration.EOF        := (Ord(FReceivedData[6]) and $02) > 0;
    DecoderConfiguration.IreSetup   := (Ord(FReceivedData[6]) and $04) > 0;
  end;
end;

function TWMPinnacle.GetAudioFormatQuery(PairID: Byte; var Format, Value: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Format := 0;
  Value  := 0;

  Buffer := AnsiChar(PairID);
  Result := TransmitCommand($30, $62, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Format := Ord(FReceivedData[3]);
    Value  := Ord(FReceivedData[4]);
  end;
end;

function TWMPinnacle.GetUserInfoQuery(Keyword: String; var Value: String): Integer;
begin
  Value  := '';

  Result := TransmitCommand($30, $63, Keyword, Length(Keyword));
  if Result = D_OK then
  begin
    Value  := System.Copy(FReceivedData, 3, Length(FReceivedData));
  end;
end;

function TWMPinnacle.GetUserInfoList(Keyword: String; var RemainCount: Integer; var Value: String): Integer;
begin
  RemainCount := 0;
  Value       := '';

  Result := TransmitCommand($30, $64, Keyword, Length(Keyword));
  if Result = D_OK then
  begin
    RemainCount := PAnsiCharToSmallIntR(@FReceivedData[3]);
    Value       := System.Copy(FReceivedData, 5, Length(FReceivedData));
  end;
end;

function TWMPinnacle.GetEmbededdAudoioQuery(var EmbeddedAudio: Boolean): Integer;
begin
  EmbeddedAudio := False;;

  Result := TransmitCommand($30, $65, '', 0);
  if Result = D_OK then
  begin
    EmbeddedAudio := Ord(FReceivedData[3]) = $01;
  end;
end;

function TWMPinnacle.GetIDQuery(ID: String; var IDRequest: TIDRequest): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@IDRequest, SizeOf(TIDRequest));

  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $6F, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    IDRequest.InDisk            := (Ord(FReceivedData[3]) and $01) > 0;
    IDRequest.InMarkedForXFer   := (Ord(FReceivedData[3]) and $02) > 0;
    IDRequest.InRemoteSystem    := (Ord(FReceivedData[3]) and $04) > 0;
    IDRequest.DeleteProtected   := (Ord(FReceivedData[3]) and $08) > 0;
    IDRequest.InArchive         := (Ord(FReceivedData[3]) and $10) > 0;
    IDRequest.ArchivePending    := (Ord(FReceivedData[3]) and $20) > 0;
    IDRequest.InXFer            := (Ord(FReceivedData[3]) and $40) > 0;
    IDRequest.OperationPending  := (Ord(FReceivedData[3]) and $80) > 0;
  end;
end;

function TWMPinnacle.GetIDInfoVideoAttributes(ID: String; var VideoAttributes: TVideoAttributes): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@VideoAttributes, SizeOf(TVideoAttributes));

  Buffer := AnsiChar($01) + AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $70, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    // Media Standard
    case Ord(FReceivedData[3]) of
      $00: VideoAttributes.MediaStandard := vsNTSC;
      $01: VideoAttributes.MediaStandard := vsPAL;
      else VideoAttributes.MediaStandard := vsNTSC;
    end;
    // Media Format
    case Ord(FReceivedData[4]) of
      $02: VideoAttributes.MediaFormat := vfMpeg420;
      $03: VideoAttributes.MediaFormat := vfMpeg422;
      else VideoAttributes.MediaFormat := vfMpeg420;
    end;
    // Media Sub Format
    case Ord(FReceivedData[5]) of
      $00: VideoAttributes.MediaSubFormat := vfsGopIBP;
      $01: VideoAttributes.MediaSubFormat := vfsGopIB;
      $02: VideoAttributes.MediaSubFormat := vsfGopIOnly;
      else VideoAttributes.MediaSubFormat := vfsGopIBP;
    end;
  end;
end;

function TWMPinnacle.GetIDInfoEncodeRates(ID: String; var EncodeRates: Integer): Integer;
var
  Buffer: AnsiString;
begin
  EncodeRates := 0;

  Buffer := AnsiChar($02) + AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $70, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    EncodeRates := Ord(FReceivedData[3]);
  end;
end;

function TWMPinnacle.GetIDInfoTimeCode(ID: String; var StartTC, DurationTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Word;
begin
  StartTC     := IDLE_TIMECODE;
  DurationTC  := IDLE_TIMECODE;

  Buffer := AnsiChar($04) + AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $70, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Frame   := BCDToInt(Ord(FReceivedData[3]));
    Second  := BCDToInt(Ord(FReceivedData[4]));
    Minute  := BCDToInt(Ord(FReceivedData[5]));
    Hour    := BCDToInt(Ord(FReceivedData[6]));
    StartTC := EncodeTimeCode(Hour, Minute, Second, Frame, True);

    Frame   := BCDToInt(Ord(FReceivedData[7]));
    Second  := BCDToInt(Ord(FReceivedData[8]));
    Minute  := BCDToInt(Ord(FReceivedData[9]));
    Hour    := BCDToInt(Ord(FReceivedData[10]));
    DurationTC := EncodeTimeCode(Hour, Minute, Second, Frame, True);
  end;  
end;

function TWMPinnacle.GetIDInfoAudio(ID: String; var Format1, Format2, Format3, Value1, Value2, Value3: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Format1 := 0;
  Format2 := 0;
  Format3 := 0;
  Value1  := 0;
  Value2  := 0;
  Value3  := 0;

  Buffer := AnsiChar($08) + AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $70, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Format1 := Ord(FReceivedData[3]);
    Value1  := Ord(FReceivedData[4]);
    Format2 := Ord(FReceivedData[5]);
    Value2  := Ord(FReceivedData[6]);
    Format3 := Ord(FReceivedData[7]);
    Value3  := Ord(FReceivedData[8]);
  end;
end;

function TWMPinnacle.GetIDByteCount(ID: String; var Current, Final: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Current := 0;
  Final   := 0;

  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($B0, $71, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Current := PAnsiCharToIntR(@FReceivedData[3]);
    Final   := PAnsiCharToIntR(@FReceivedData[7]);
  end;
end;

function TWMPinnacle.GetMediaParametersQuery(Cmd: Byte; var Parameter: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Parameter := Byte(#0);

  Buffer := AnsiChar(Cmd);
  Result := TransmitCommand($30, $72, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Parameter := Byte(FReceivedData[3]);
  end;
end;

function TWMPinnacle.GetParameterLimits(Cmd, Parameter: Byte; var Value: String): Integer;
var
  Buffer: AnsiString;
begin
  Value := '';

  Buffer := AnsiChar(Cmd) + AnsiChar(Parameter);
  Result := TransmitCommand($30, $73, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Value := System.Copy(FReceivedData, 3, Length(FReceivedData));
  end;
end;

function TWMPinnacle.GetParametersSupported(Cmd, Parameter, OptParam: Byte; var Supported: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  Supported := False;

  Buffer := AnsiChar(Cmd) + AnsiChar(Parameter) + AnsiChar(OptParam);
  Result := TransmitCommand($30, $74, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Supported := (Ord(FReceivedData[3]) = 1);
  end;
end;

function TWMPinnacle.GetEncoderAutoStopQuery(var AutoStop: Boolean): Integer;
begin
  AutoStop := False;

  Result := TransmitCommand($30, $75, '', 0);
  if Result = D_OK then
  begin
    AutoStop := (Ord(FReceivedData[3]) = 1);
  end;
end;

function TWMPinnacle.GetDropFrameQuery(var DropFrame: Boolean): Integer;
begin
  DropFrame := False;

  Result := TransmitCommand($30, $76, '', 0);
  if Result = D_OK then
  begin
    DropFrame := (Ord(FReceivedData[3]) = 1);
  end;
end;

function TWMPinnacle.GetAudioQueQuery(var AudioQueMode: TAudioQueMode; var Continued: Boolean): Integer;
begin
  AudioQueMode := aqOFF;
  Continued := False;

  Result := TransmitCommand($30, $77, '', 0);
  if Result = D_OK then
  begin
    case Ord(FReceivedData[3]) of
      $00: AudioQueMode := aqOFF;
      $0C: AudioQueMode := aqPausedFrameAfter30;
      $1C: AudioQueMode := aqPausedFrameBefore30;
      $22: AudioQueMode := aqPausedFrameAfter100;
      $A2: AudioQueMode := aqPausedFrameBefore100;
      else AudioQueMode := aqOFF;
    end;
    Continued := (Ord(FReceivedData[4]) = 1);
  end;
end;

function TWMPinnacle.GetVideoStandardQuery(var VideoStandard: TVideoStandard): Integer;
begin
  VideoStandard := vsNTSC;

  Result := TransmitCommand($30, $78, '', 0);
  if Result = D_OK then
  begin
    case Ord(FReceivedData[3]) of
      $00: VideoStandard := vsNTSC;
      $01: VideoStandard := vsPAL;
      else VideoStandard := vsNTSC;
    end;
  end;
end;

function TWMPinnacle.GetGenLockModeQuery(var GenLockMode: Boolean): Integer;
begin
  GenLockMode := False;

  Result := TransmitCommand($30, $79, '', 0);
  if Result = D_OK then
  begin
    GenLockMode := (Ord(FReceivedData[3]) = 1);
  end;
end;

function TWMPinnacle.GetSubcarrierAdjustQuery(var BurstPhase, HuePhase: Integer): Integer;
begin
  BurstPhase  := 0;
  HuePhase    := 0;

  Result := TransmitCommand($30, $7A, '', 0);
  if Result = D_OK then
  begin
    BurstPhase := PAnsiCharToSmallIntR(@FReceivedData[3]) div 10;
    HuePhase   := PAnsiCharToSmallIntR(@FReceivedData[5]) div 10;
  end;
end;

function TWMPinnacle.GetHorizontalSyncTimingQuery(var Value: Integer): Integer;
begin
  Value  := 0;

  Result := TransmitCommand($30, $7B, '', 0);
  if Result = D_OK then
  begin
    Value := Ord(FReceivedData[3]);
  end;
end;

function TWMPinnacle.GetVerticalLineInfoQuery(Nbr: Integer; var Line, Field: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Line  := 0;
  Field := 0;

  Buffer := AnsiChar(Nbr);
  Result := TransmitCommand($30, $7C, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Line  := Ord(FReceivedData[3]);
    Field := Ord(FReceivedData[4]);
  end;
end;

function TWMPinnacle.GetDiskStorageSize(var Total, Available: Integer): Integer;
begin
  Total  := 0;
  Available := 0;

  Result := TransmitCommand($30, $7D, '', 0);
  if Result = D_OK then
  begin
    Total     := PAnsiCharToIntR(@FReceivedData[3]);
    Available := PAnsiCharToIntR(@FReceivedData[7]);
  end;
end;

function TWMPinnacle.GetProtocolQuery(var PortProtocol: TPortProtocol): Integer;
begin
  PortProtocol := ppNotSelectedPort;

  Result := TransmitCommand($30, $7E, '', 0);
  if Result = D_OK then
  begin
    case Ord(FReceivedData[3]) of
      $00: PortProtocol := ppNotSelectedPort;
      $01: PortProtocol := ppLouth;
      $02: PortProtocol := ppOdetics;
      else PortProtocol := ppNotSelectedPort;
    end;
  end;
end;

function TWMPinnacle.GetAudioLevel(Level: Integer; var Value: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Value  := 0;

  Buffer := AnsiChar(Level);
  Result := TransmitCommand($30, $7F, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Value := Ord(FReceivedData[3]);
  end;
end;

{ TStatusThread }

constructor TStatusThread.Create(APinnacle: TWMPinnacle);
begin
  FPinnacle := APinnacle;
  FreeOnTerminate := False;
  inherited Create(False);
end;

destructor TStatusThread.Destroy;
begin
  inherited Destroy;
end;

procedure TStatusThread.DoStatus;
var
  R: Integer;

  function GetStatus(var APortStateStatus: TPortStateStatus): Integer;
  var
    Buffer: AnsiString;
  begin
    Result := D_FALSE;
    ZeroMemory(@APortStateStatus, SizeOf(TPortStateStatus));

    with FPinnacle do
    begin
      Buffer := AnsiChar($01);
      Result := TransmitStatus($30, $05, Buffer, Length(Buffer));

      if Result = D_OK then
      begin
        if Length(FReceivedData) < 4 then exit;
        APortStateStatus.Idle        := (Ord(FReceivedData[4]) and $01) > 0;
        APortStateStatus.Cue         := (Ord(FReceivedData[4]) and $02) > 0;
        APortStateStatus.PlayRecord  := (Ord(FReceivedData[4]) and $04) > 0;
        APortStateStatus.Still       := (Ord(FReceivedData[4]) and $08) > 0;
        APortStateStatus.Jog         := (Ord(FReceivedData[4]) and $10) > 0;
        APortStateStatus.Shuttle     := (Ord(FReceivedData[4]) and $20) > 0;
        APortStateStatus.PortBusy    := (Ord(FReceivedData[4]) and $40) > 0;
        APortStateStatus.CueDone     := (Ord(FReceivedData[4]) and $80) > 0;
      end;
    end;
  end;

  function GetTC(var ATC: String): Integer;
  var
    Buffer: AnsiString;
    Hour, Minute, Second, Frame: Word;
  begin
    Result := D_FALSE;
    ATC := IDLE_TIMECODE;

    with FPinnacle do
    begin
      Buffer := AnsiChar($01);
      Result := TransmitStatus($30, $06, Buffer, Length(Buffer));
      if Result = D_OK then
      begin
        if Length(FReceivedData) < 7 then exit;
        Frame    := BCDToInt(Ord(FReceivedData[4]));
        Second   := BCDToInt(Ord(FReceivedData[5]));
        Minute   := BCDToInt(Ord(FReceivedData[6]));
        Hour     := BCDToInt(Ord(FReceivedData[7]));

        ATC      := EncodeTimeCode(Hour, Minute, Second, Frame);
      end;
    end;
  end;

begin
  inherited;
  if not FPinnacle.Connected then exit;

  with FPinnacle do
  begin
    ResetEvent(FCompleteEvent);
    try
      FSaveConnected     := FConnected;
      FSaveStateStatus   := FPortStateStatus;
      FSaveTC            := FCurrentTC;

      R := GetStatus(FPortStateStatus);
      if R = D_OK then FConnected := True
      else FConnected := False;

      Sleep(30);
      if FConnected then
        R := GetTC(FCurrentTC)
      else FCurrentTC := IDLE_TIMECODE;
    finally
      SetEvent(FCompleteEvent);
    end;
  end;
end;

procedure TStatusThread.DoControl;
begin
  inherited;
  if not FPinnacle.Connected then exit;

  with FPinnacle do
  begin
    if Assigned(FOnStateStatusChanged) then
      if (FSaveStateStatus.Idle <> FPortStateStatus.Idle) or
         (FSaveStateStatus.Cue <> FPortStateStatus.Cue) or
         (FSaveStateStatus.PlayRecord <> FPortStateStatus.PlayRecord) or
         (FSaveStateStatus.Still <> FPortStateStatus.Still) or
         (FSaveStateStatus.Jog <> FPortStateStatus.Jog) or
         (FSaveStateStatus.Shuttle <> FPortStateStatus.Shuttle) or
         (FSaveStateStatus.PortBusy <> FPortStateStatus.PortBusy) or
         (FSaveStateStatus.CueDone <> FPortStateStatus.CueDone) then
        FOnStateStatusChanged(FPinnacle, FPortStateStatus);

    if Assigned(FOnTimeCodeChanged) then
      if FSaveTC <> FCurrentTC then
        FOnTimeCodeChanged(FPinnacle, FCurrentTC);

    if Assigned(FOnConnectChanged) then
      if FSaveConnected <> FConnected then
        FOnConnectChanged(FPinnacle, FConnected);
  end;
end;

procedure TStatusThread.Execute;
var
  R: Integer;
begin
  FExecuteEvent := CreateEvent(nil, True, True, nil);
  FCompleteEvent := CreateEvent(nil, True, True, nil);
  while not Terminated do
  begin
    if WaitForSingleObject(FExecuteEvent, INFINITE) = WAIT_OBJECT_0 then
    begin
      DoStatus;
//      DoControl;
      Synchronize(DoControl);
    end;
    Sleep(30);
  end;
  CloseHandle(FCompleteEvent);
  CloseHandle(FExecuteEvent);
end;

end.
