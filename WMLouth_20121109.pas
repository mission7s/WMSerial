unit WMLouth;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, SyncObjs,
  WMSerial;

const
  // Nak Received, Error Bit
  LOUTH_NAK_UNDEFINED = $01;
  LOUTH_NAK_SYNTAX    = $02;
  LOUTH_NAK_CHECKSUM  = $04;
  LOUTH_NAK_PARITY    = $10;
  LOUTH_NAK_OVERRUN   = $20;
  LOUTH_NAK_FRAMING   = $40;
  LOUTH_NAK_TIMEOUT   = $80;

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

  TWMLouth = class(TWMSerial)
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

    function CheckSum(AValue: String): Boolean;
    function TransmitAck: Integer;
    function TransmitNack(NakError: Byte): Integer;
    function TransmitResponse(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
    function TransmitStatus(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
    function TransmitCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;

    function CmdWhileBusy: Integer;

    // Video Server Function & Procedure for Louth Command
    // System Control (0X00, 0X80)
    function LocalDisable: Integer;                 // 0X00.0C
    function LocalEnable: Integer;                  // 0X00.0D
    function ArchiveDelete(ID: String): Integer;    // 0X80.14
    function DeleteProtect(ID: String): Integer;    // 0X80.15
    function DeleteUnProtect(ID: String): Integer;  // 0X80.16

    // Immdiate Commands (0X10)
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
    function SortMode(Value: Byte): Integer;                              // 0X20.20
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
    function SelectLogicalDrive(Value: Byte): Integer;                    // 0X20.2D
    function SystemDeleteID(ID: String): Integer;                         // 0XA0.2E
    function Preset: Integer;                                                 // 0X20.30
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
    function Open(PortNumber: Integer; LockMode: Byte): Integer;                      // 0X30.01
    function GetNext(var RemainIDCount: Integer; var IDList: TStringList): Integer;   // 0XB0.02
    function GetLastResponse(var Response: Integer): Integer;                         // 0X30.03

    function GetPortStateStatus(var PortStateStatus: TPortStateStatus): Integer; // 0X30.05 - Status1
    function GetPortSystemStatus(var PortSystemStatus: TPortSystemStatus; Extend: Boolean = True): Integer; // 0X30.05 - Status2, 7
    function GetPortErrorStatus(var PortErrorStatus: TPortErrorStatus): Integer; // 0X30.05 - Status3
    function GetPortSettings(var PortSettings: TPortSettings): Integer; // 0X30.05 - Status4
    function GetPortSupportedMediaFormats(var PortSupportedMediaFormats: TPortSupportedMediaFormats): Integer; // 0X30.05 - Status5
    function GetPositionRequest(PositionType: TPositionType; var TC: String): Integer; // 0X30.06
    function GetActiveID(var Activate: Boolean; var ActiveID: String): Integer;      // 0XB0.07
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
//    function GetMultiplePortStatus;                                                          // 0X30.25

    // Macro Commands
    function AbortMacro(Value: Word): Integer;                               // 0X50.60
    function ActiveMacroList(var MacroList: Word): Integer;                  // 0X50.61
//    function MacroStatus;                                                    // 0X50.62
    function CopyFileMacro(MacroNum: Word; Source, Destination: Byte): Integer; // 0X50.63
    function GetFromArchiveMacro(MacroNum: Word): Integer;                   // 0X50.64
    function SendArchiveMacro(MacroNum: Word): Integer;                      // 0X50.65
    function PrepareIDToPlay(MacroNum: Word; PrepareFH: Byte; ID, StartTC, EndTC: String): Integer; // 0X50.66
    function CloseIDFromPlay(MacroNum: Word; ID: String): Integer;           // 0X50.67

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
    FLouth: TWMLouth;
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
    constructor Create(ALouth: TWMLouth);
    destructor Destroy; override;
  end;

implementation

{ TWMLouth }

constructor TWMLouth.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;
//  if SyncMode then OnDataEvent := DataEvent;

  ZeroMemory(@FPortStateStatus, SizeOf(TPortStateStatus));
//  ZeroMemory(@FPortSystemStatus, SizeOf(TPortSystemStatus)); 
  FCurrentTC := IDLE_TIMECODE;

  FConnected  := True;
  FAutoStatus := False;
end;

destructor TWMLouth.Destroy;
begin
  if Assigned(FStatusThread) then
  begin
    FStatusThread.Terminate;
    FStatusThread.WaitFor;
    FreeAndNil(FStatusThread);
  end;

  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

{procedure TWMLouth.SetPortNumber(AValue: Integer);
begin
  if not (Abs(AValue) in [0..127]) then
  begin
    MessageDlg('Device ID must between 0 and 127 or between -127 and -1', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FPortNumber then FPortNumber := AValue;
end; }

procedure TWMLouth.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMLouth.SetDeviceID(AValue: Word);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

procedure TWMLouth.SetPortNumber(AValue: Integer);
begin
//  if (csDesigning in ComponentState) or
//     (csReading in ComponentState) then
  begin
    if AValue <> FPortNumber then FPortNumber := AValue;
  end;  
end;

procedure TWMLouth.SetAutoStatus(AValue: Boolean);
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
      FStatusThread.WaitFor;
      FreeAndNil(FStatusThread);
    end;
  end;
end;

function TWMLouth.CheckSum(AValue: String): Boolean;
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

function TWMLouth.SendCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: String;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  Buffer := #2 + Chr($02 + DataSize) + Chr(CMD1) + Chr(CMD2) + DataBuf;
  CheckSum := CMD1 + CMD2;
  for I := 1 to DataSize do
    CheckSum := CheckSum + Ord(DataBuf[I]);

  CheckSum := 0 - CheckSum;
  Buffer := Buffer + Chr(CheckSum);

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

function TWMLouth.TransmitAck: Integer;
begin
  Result := D_FALSE;

  FCriticalSection.Enter;
  try
    Result := SendString(Chr($04));
  finally
    FCriticalSection.Leave;
  end;
end;

function TWMLouth.TransmitNack(NakError: Byte): Integer;
begin
  Result := D_FALSE;

  FCriticalSection.Enter;
  try
    Result := SendString(Chr($05) + Chr(NakError));
  finally
    FCriticalSection.Leave;
  end;
end;

function TWMLouth.TransmitResponse(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  FCriticalSection.Enter;
  try
    Result := SendCommand(CMD1, CMD2, DataBuf, DataSize);
  finally
    FCriticalSection.Leave;
  end;
end;

function TWMLouth.TransmitStatus(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;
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

function TWMLouth.TransmitCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;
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

function TWMLouth.CmdWhileBusy: Integer;
var
  PortStateStatus: TPortStateStatus;
begin
  repeat
    Result := GetPortStateStatus(PortStateStatus);
//    Application.ProcessMessages;
//    Sleep(30);
  until not PortStateStatus.PortBusy;
end;

procedure TWMLouth.DataEvent;
var
  ByteCount: Integer;
begin
  inherited;
  if Length(FReceivedBuffer) < 1 then exit;
  case FReceivedBuffer[1] of
    #5: // NAK
      begin
        if Length(FReceivedBuffer) < 2 then exit;
        if (Ord(FReceivedBuffer[2]) and LOUTH_NAK_UNDEFINED) > 0 then FLastResult := E_NAK_UNDEFINED
        else if (Ord(FReceivedBuffer[2]) and LOUTH_NAK_SYNTAX) > 0 then FLastResult := E_NAK_SYNTAX
        else if (Ord(FReceivedBuffer[2]) and LOUTH_NAK_CHECKSUM) > 0 then FLastResult := E_NAK_CHECKSUM
        else if (Ord(FReceivedBuffer[2]) and LOUTH_NAK_PARITY) > 0 then FLastResult := E_NAK_PARITY
        else if (Ord(FReceivedBuffer[2]) and LOUTH_NAK_OVERRUN) > 0 then FLastResult := E_NAK_OVERRUN
        else if (Ord(FReceivedBuffer[2]) and LOUTH_NAK_FRAMING) > 0 then FLastResult := E_NAK_FRAMING
        else if (Ord(FReceivedBuffer[2]) and LOUTH_NAK_TIMEOUT) > 0 then FLastResult := E_NAK_TIMEOUT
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

function TWMLouth.LocalDisable: Integer;
begin
  Result := TransmitCommand($00, $0C, '', 0);
end;

function TWMLouth.LocalEnable: Integer;
begin
  Result := TransmitCommand($00, $0D, '', 0);
end;

function TWMLouth.ArchiveDelete(ID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(ID)) + ID;
  Result := TransmitCommand($80, $14, Buffer, Length(Buffer));
end;

function TWMLouth.DeleteProtect(ID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(ID)) + ID;
  Result := TransmitCommand($80, $15, Buffer, Length(Buffer));
end;

function TWMLouth.DeleteUnProtect(ID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(ID)) + ID;
  Result := TransmitCommand($80, $16, Buffer, Length(Buffer));
end;

{ Immediate Command 1X.XX }

function TWMLouth.Stop: Integer;
begin
  Result := TransmitCommand($10, $00, '', 0);
end;

function TWMLouth.Play: Integer;
begin
  Result := TransmitCommand($10, $01, '', 0);
end;

function TWMLouth.Rec: Integer;
begin
  Result := TransmitCommand($10, $02, '', 0);
end;

function TWMLouth.Freeze: Integer;
begin
  Result := TransmitCommand($10, $03, '', 0);
end;

function TWMLouth.Pause: Integer;
begin
  Result := TransmitCommand($10, $04, '', 0);
end;

function TWMLouth.Step: Integer;
begin
  Result := TransmitCommand($10, $05, '', 0);
end;

function TWMLouth.Continue: Integer;
begin
  Result := TransmitCommand($10, $06, '', 0);
end;

function TWMLouth.Jog(Value: Integer): Integer;
var
  Buffer: String;
begin
  case Value of
    -128..127: Buffer := Chr(Value);
{    -32768..-129, 128..32767: Buffer := IntToPCharR2(Value);
    -8388608..-32769, 32768..8388607: Buffer := IntToPCharR3(Value); }
    else Buffer := IntToPCharR(Value);
  end;
  Result := TransmitCommand($10, $07, Buffer, Length(Buffer));
end;

function TWMLouth.Shuttle(Value: Integer): Integer;
var
  Buffer: String;
begin
  Buffer := IntToPCharR3(Value);
  Result := TransmitCommand($10, $08, Buffer, Length(Buffer));
end;

function TWMLouth.Unfreeze: Integer;
begin
  Result := TransmitCommand($10, $09, '', 0);
end;

function TWMLouth.EEMode(Value: Boolean): Integer;
var
  Buffer: String;
begin
  case Value of
    True: Buffer := Chr($01);
    False : Buffer := Chr($00);
  end;

  Result := TransmitCommand($10, $0A, Buffer, Length(Buffer));
end;

{ Preset/Select Commands }

function TWMLouth.IDRename(SourceID, TargetID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(SourceID)) + SourceID +
            Chr(Length(TargetID)) + TargetID;
  Result := TransmitCommand($A0, $1D, Buffer, Length(Buffer));
end;

function TWMLouth.PresetStandardTime(TCMode: Byte; TC: String): Integer;
var
  Buffer: String;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := Chr(TCMode);

  DecodeTimeCode(TC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));
  Result := TransmitCommand($20, $1E, Buffer, Length(Buffer));
end;

function TWMLouth.NewCopy(SourceID, TargetID, MarkInTC, DurationTC: String): Integer;
var
  Buffer: String;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := Chr(Length(SourceID)) + SourceID +
            Chr(Length(TargetID)) + TargetID;

  DecodeTimeCode(MarkInTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));
  Result := TransmitCommand($A0, $1F, Buffer, Length(Buffer));
end;

function TWMLouth.SortMode(Value: Byte): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Value);
  Result := TransmitCommand($20, $20, Buffer, 1);
end;

function TWMLouth.ClosePort(PortNumber: Integer): Integer;
var
  Port: Integer;
  Buffer: String;
begin
  if PortNumber < 0 then Port := 128 + Abs(PortNumber)
  else Port := PortNumber;

  Buffer := Chr(Port);
  Result := TransmitCommand($20, $21, Buffer, 1);
end;

function TWMLouth.SelectPort(PortNumber: Integer): Integer;
var
  Port: Integer;
  Buffer: String;
begin
  Result := D_FALSE;

  if PortNumber < 0 then Port := 128 + Abs(PortNumber)
  else Port := PortNumber;

  Buffer := Chr(Port);
  Result := TransmitCommand($20, $22, Buffer, 1);
end;

function TWMLouth.RecordCue(ID: String; DurationTC: String): Integer;
var
  Buffer: String;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := Chr(Length(ID)) + ID;

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  Result := TransmitCommand($A0, $23, Buffer, Length(Buffer));
end;

function TWMLouth.PlayCue(ID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(ID)) + ID;
  Result := TransmitCommand($A0, $24, Buffer, Length(Buffer));
end;

function TWMLouth.PlayCueWithData(ID, StartTC, DurationTC: String): Integer;
var
  Buffer: String;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := Chr(Length(ID)) + ID;

  DecodeTimeCode(StartTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  Result := TransmitCommand($A0, $25, Buffer, Length(Buffer));
end;

function TWMLouth.IDDelete(ID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(ID)) + ID;
  Result := TransmitCommand($A0, $26, Buffer, Length(Buffer));
end;

function TWMLouth.MarkArchiveGet(ID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(ID)) + ID;
  Result := TransmitCommand($A0, $27, Buffer, Length(Buffer));
end;

function TWMLouth.DiskClear: Integer;
begin
  Result := TransmitCommand($20, $29, '', 0);
end;

function TWMLouth.ArchivePut(ID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(ID)) + ID;
  Result := TransmitCommand($A0, $2A, Buffer, Length(Buffer));
end;

function TWMLouth.SetMinimumFreeSpace(Percent: Integer): Integer;
var
  Buffer: String;
begin
  // Free Space Percent 1 Byte
  Buffer := Chr(Percent);
  Result := TransmitCommand($20, $2B, Buffer, Length(Buffer));
end;

function TWMLouth.RecordCueWithData(ID, StartTC, DurationTC: String): Integer; 
var
  Buffer: String;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := Chr(Length(ID)) + ID;

  DecodeTimeCode(StartTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  Result := TransmitCommand($A0, $2C, Buffer, Length(Buffer));
end;

function TWMLouth.SelectLogicalDrive(Value: Byte): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Value);
  Result := TransmitCommand($20, $2D, Buffer, Length(Buffer));
end;

function TWMLouth.SystemDeleteID(ID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(ID)) + ID;
  Result := TransmitCommand($A0, $2E, Buffer, Length(Buffer));
end;

function TWMLouth.Preset: Integer;
begin
  Result := TransmitCommand($20, $30, '', 0);
end;

function TWMLouth.SetVideoBitRate(BitRate: Integer): Integer;
var
  Buffer: String;
begin
  Buffer := IntToPChar(BitRate);
  Result := TransmitCommand($20, $31, Buffer, Length(Buffer));
end;

function TWMLouth.SetAudioSampleRate(SampleRate: Byte): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(SampleRate);
  Result := TransmitCommand($20, $32, Buffer, Length(Buffer));
end;

function TWMLouth.SetAudioBitrate(BitRate: Byte): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(BitRate);
  Result := TransmitCommand($20, $33, Buffer, Length(Buffer));
end;

function TWMLouth.SetAudioInLevel(Level: Word): Integer;
var
  Buffer: String;
begin
  Buffer := WordToPChar(Level);
  Result := TransmitCommand($20, $34, Buffer, Length(Buffer));
end;

function TWMLouth.SetAudioOutLevel(Level: Word): Integer;
var
  Buffer: String;
begin
  Buffer := WordToPChar(Level);
  Result := TransmitCommand($20, $35, Buffer, Length(Buffer));
end;

function TWMLouth.SetVideoCompParameters(Param: Integer): Integer;
var
  Buffer: String;
begin
  Buffer := IntToPChar(Param);
  Result := TransmitCommand($20, $37, Buffer, Length(Buffer));
end;

function TWMLouth.SelectOutput(Output: Byte): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Output);
  Result := TransmitCommand($20, $38, Buffer, Length(Buffer));
end;

function TWMLouth.SelectInput(Input: Byte): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Input);
  Result := TransmitCommand($20, $39, Buffer, Length(Buffer));
end;

function TWMLouth.RecordMode(Mode: Word): Integer;
var
  Buffer: String;
begin
  Buffer := WordToPChar(Mode);
  Result := TransmitCommand($20, $3A, Buffer, Length(Buffer));
end;

function TWMLouth.SetSubcarrierAdjust(BurstPhase, HuePhase: SmallInt): Integer;
var
  Buffer: String;
begin
  // BURST PHASE = -1800~1800
  // HUE PHASE = -1800~1800
  Buffer := SmallIntToPCharR(BurstPhase * 10) + SmallIntToPCharR(HuePhase * 10);
  Result := TransmitCommand($20, $41, Buffer, Length(Buffer));
end;

function TWMLouth.SetHorizentalSyncTiming(Value: Word): Integer;
var
  Buffer: String;
begin
  // Horizental Sync Offset = 0~8191
  Buffer := WordToPChar(Value);
  Result := TransmitCommand($20, $42, Buffer, Length(Buffer));
end;

function TWMLouth.SetDiskPreroll(Frame, Second: Byte): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Frame) + Chr(Second);
  Result := TransmitCommand($20, $43, Buffer, Length(Buffer));
end;

function TWMLouth.LouthCopy(SourceID: String; SourceNode, TargetNode: Byte): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(SourceID)) + SourceID + Chr(SourceNode) + Chr(TargetNode);
  Result := TransmitCommand($A0, $50, Buffer, Length(Buffer));
end;

function TWMLouth.LouthDelete(ID: String; Node: Byte): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(ID)) + ID + Chr(Node);
  Result := TransmitCommand($A0, $51, Buffer, Length(Buffer));
end;

function TWMLouth.CopyTerminate(TargetNode: Byte; ID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(TargetNode) + Chr(Length(ID)) + ID;
  Result := TransmitCommand($A0, $52, Buffer, Length(Buffer));
end;

{ Sense Queries }

function TWMLouth.Open(PortNumber: Integer; LockMode: Byte): Integer;
var
  Port: Integer;
  Buffer: String;
begin
  Result := D_FALSE;

  if PortNumber < 0 then Port := 128 + Abs(PortNumber)
  else Port := PortNumber;

  Buffer := Chr(Port) + Chr(LockMode);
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

function TWMLouth.GetNext(var RemainIDCount: Integer; var IDList: TStringList): Integer;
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
    RemainIDCount := PCharToSmallIntR(@FReceivedData[3]);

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

function TWMLouth.GetLastResponse(var Response: Integer): Integer;
var
  Buffer: String;
begin
  Response := 0;

  Result := TransmitCommand($30, $03, '', 0);
  if Result = D_OK then
  begin
    Response := Ord(FReceivedData[3]);
  end;
end;

// PortStatus 1
function TWMLouth.GetPortStateStatus(var PortStateStatus: TPortStateStatus): Integer;
var
  Buffer: String;
begin
  Result := D_FALSE;
  ZeroMemory(@PortStateStatus, SizeOf(TPortStateStatus));

  Buffer := Chr($01);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
//    ShowMessage(PcharToHexCode(PChar(FReceivedData), Length(FReceivedData)));
    if Length(FReceivedData) < 4 then exit;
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
function TWMLouth.GetPortSystemStatus(var PortSystemStatus: TPortSystemStatus; Extend: Boolean = True): Integer;
var
  Buffer: String;
begin
  Result := D_FALSE;
  ZeroMemory(@PortSystemStatus, SizeOf(TPortSystemStatus));

  if Extend then Buffer := Chr($42)
  else Buffer := Chr($02);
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
function TWMLouth.GetPortErrorStatus(var PortErrorStatus: TPortErrorStatus): Integer;
var
  Buffer: String;
begin
  Result := D_FALSE;
  ZeroMemory(@PortErrorStatus, SizeOf(TPortErrorStatus));

  Buffer := Chr($04);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
//    ShowMessage(PcharToHexCode(PChar(FReceivedData), Length(FReceivedData)));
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
function TWMLouth.GetPortSettings(var PortSettings: TPortSettings): Integer;
var
  Buffer: String;
begin
  Result := D_FALSE;
  ZeroMemory(@PortSettings, SizeOf(TPortSettings));

  Buffer := Chr($10);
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
function TWMLouth.GetPortSupportedMediaFormats(var PortSupportedMediaFormats: TPortSupportedMediaFormats): Integer;
var
  Buffer: String;
begin
  Result := D_FALSE;
  ZeroMemory(@PortSupportedMediaFormats, SizeOf(TPortSupportedMediaFormats));

  Buffer := Chr($20);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    PortSupportedMediaFormats.JPEG    := (Ord(FReceivedData[4]) and $01) > 0;
    PortSupportedMediaFormats.MPEG420 := (Ord(FReceivedData[5]) and $01) > 0;
    PortSupportedMediaFormats.MPEG422 := (Ord(FReceivedData[6]) and $01) > 0;
  end;
end;

function TWMLouth.GetPositionRequest(PositionType: TPositionType; var TC: String): Integer; // 0X30.06
var
  Buffer: String;
  Hour, Minute, Second, Frame: Word;
begin
  TC := IDLE_TIMECODE;

  case PositionType of
    ptRemain: Buffer := Chr($00);
    ptCurrent: Buffer := Chr($01);
    else Buffer := Chr($00);
  end;

  Result := TransmitCommand($30, $06, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) < 7 then exit;
    Frame    := BCDToInt(Ord(FReceivedData[4]));
    Second   := BCDToInt(Ord(FReceivedData[5]));
    Minute   := BCDToInt(Ord(FReceivedData[6]));
    Hour     := BCDToInt(Ord(FReceivedData[7]));

    TC       := EncodeTimeCode(Hour, Minute, Second, Frame);
  end;
end;

function TWMLouth.GetActiveID(var Activate: Boolean; var ActiveID: String): Integer;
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

// System Status 1, 7
function TWMLouth.GetStorageTimeRemaining(var TotalTC, AvailableTC: String; Extended: Boolean = False): Integer;
var
  Buffer: String;
  Hour, Minute, Second, Frame: Word;
begin
  TotalTC     := IDLE_TIMECODE;
  AvailableTC := IDLE_TIMECODE;

  if Extended then Buffer := Chr($41)
  else Buffer := Chr($01);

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
function TWMLouth.GetNumberOfIDsStored(var IDCount: Integer; Extended: Boolean = False): Integer;
var
  Buffer: String;
begin
  IDCount := 0;

  if Extended then Buffer := Chr($42)
  else Buffer := Chr($02);

  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Extended then IDCount := PCharToIntR(@FReceivedData[4])
    else IDCount := PCharToSmallIntR(@FReceivedData[4]);
  end;
end;

// System Status 3
function TWMLouth.GetDiskStatus(var DiskStatus: TDiskStatus): Integer;
var
  Buffer: String;
begin
  ZeroMemory(@DiskStatus, SizeOf(TDiskStatus));

  Buffer := Chr($04);
  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    DiskStatus.DiskNearFull := (Ord(FReceivedData[4]) and $01) > 0;
  end;
end;

// System Status 4
function TWMLouth.GetSubSystemStatus(var SubSystemStatus: TSubSystemStatus): Integer;
var
  Buffer: String;
begin
  ZeroMemory(@SubSystemStatus, SizeOf(TSubSystemStatus));

  Buffer := Chr($08);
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
function TWMLouth.GetStandardTime(var StandardTime: String): Integer;
var
  Buffer: String;
  Hour, Minute, Second, Frame: Word;
begin
  StandardTime := IDLE_TIMECODE;

  Buffer := Chr($10);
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
function TWMLouth.GetMinimumFreeSpacePercentage(var Percent: Integer): Integer;
var
  Buffer: String;
begin
  Percent := 0;

  Buffer := Chr($20);
  Result := TransmitCommand($30, $10, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Percent := Ord(FReceivedData[4]);
  end;
end;

function TWMLouth.GetList(ListType: TListType; var RemainIDCount: Integer; var IDList: TStringList): Integer;
var
  Buffer: String;

  IDs, ID: String;
  IDLen: Integer;
begin
  Result := D_FALSE;
  RemainIDCount := 0;

  if IDList = nil then exit;
  IDList.Clear;

  case ListType of
    ltAlphaNumeric: Buffer := Chr($00);
    ltFIFO: Buffer := Char($01);
    else Buffer := Chr($00);
  end;

  Result := TransmitCommand($B0, $11, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    RemainIDCount := PCharToSmallIntR(@FReceivedData[3]);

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

function TWMLouth.GetSize(ID: String; var DurationTC: String): Integer;
var
  Buffer: String;
  Hour, Minute, Second, Frame: Word;
begin
  DurationTC := IDLE_TIMECODE;

  Buffer := Chr(Length(ID)) + ID;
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

function TWMLouth.GetIDsAddedToMainArchive(ListType: TListType; var RemainIDCount: Integer; var IDList: TStringList): Integer;
var
  Buffer: String;

  IDs, ID: String;
  IDLen: Integer;
begin
  Result := D_FALSE;
  RemainIDCount := 0;

  if IDList = nil then exit;
  IDList.Clear;

  case ListType of
    ltAlphaNumeric: Buffer := Chr($00);
    ltFIFO: Buffer := Char($01);
    else Buffer := Chr($00);
  end;

  Result := TransmitCommand($B0, $15, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    RemainIDCount := PCharToSmallIntR(@FReceivedData[3]);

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

function TWMLouth.GetIDRequest(ID: String; var IDRequest: TIDRequest): Integer;
var
  Buffer: String;
begin
  ZeroMemory(@IDRequest, SizeOf(TIDRequest));

  Buffer := Chr(Length(ID)) + ID;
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

function TWMLouth.GetAudioSampleRateAndMode(var AudioSampleRate: TAudioSampleRate; var AudioSampleMode: TAudioSampleMode): Integer;
var
  Buffer: String;
begin
  AudioSampleRate := srUnKnown;
  AudioSampleMode := smUnKnown;

  Buffer := Chr($02);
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

function TWMLouth.GetCompressSystemBitRate(var SystemBitRate: Integer): Integer;
var
  Buffer: String;
begin
  SystemBitRate := 0;

  Buffer := Chr($04);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    SystemBitRate := PCharToIntR(@FReceivedData[3]);
  end;
end;

function TWMLouth.GetCompressVideoBitRate(var VideoBitRate: Integer): Integer;
var
  Buffer: String;
begin
  VideoBitRate := 0;

  Buffer := Chr($08);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    VideoBitRate := PCharToSmallIntR(@FReceivedData[3]);
  end;
end;

function TWMLouth.GetCompressAudioBitRate(var AudioBitRate: Integer): Integer;
var
  Buffer: String;
begin
  AudioBitRate := 0;

  Buffer := Chr($10);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    AudioBitRate := PCharToSmallIntR(@FReceivedData[3]);
  end;
end;

function TWMLouth.GetVideoStandardAndResolution(var VideoStandard: TVideoStandard; var HorizontalResolution, VerticalResolution: Integer): Integer;
var
  Buffer: String;
begin
  VideoStandard         := vsNTSC;
  HorizontalResolution  := 0;
  VerticalResolution    := 0;

  Buffer := Chr($20);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    case Ord(FReceivedData[3]) of
      $00: VideoStandard := vsNTSC;
      $01: VideoStandard := vsPAL;
      else VideoStandard := vsNTSC;
    end;

    HorizontalResolution := PCharToSmallIntR(@FReceivedData[4]);
    VerticalResolution   := PCharToSmallIntR(@FReceivedData[6]);
  end;
end;

function TWMLouth.GetClosedCaption(var ClosedCaption: Boolean): Integer;
var
  Buffer: String;
begin
  ClosedCaption := False;

  Buffer := Chr($40);
  Result := TransmitCommand($30, $17, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    ClosedCaption := (Ord(FReceivedData[3]) = $01);
  end;
end;

function TWMLouth.GetIDsAdded(var RemainIDCount: Integer; var IDList: TStringList): Integer;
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
    RemainIDCount := PCharToSmallIntR(@FReceivedData[3]);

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

function TWMLouth.GetIDsDeleted(var RemainIDCount: Integer; var IDList: TStringList): Integer;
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
    RemainIDCount := PCharToSmallIntR(@FReceivedData[3]);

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

function TWMLouth.AbortMacro(Value: Word): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Value);
  Result := TransmitCommand($50, $60, Buffer, Length(Buffer));
end;

function TWMLouth.ActiveMacroList(var MacroList: Word): Integer;
begin
  MacroList := 0;

  Result := TransmitCommand($50, $61, '', 0);
  if Result = D_OK then
    MacroList := PCharToWord(@FReceivedData[3]);
end;

function TWMLouth.CopyFileMacro(MacroNum: Word; Source, Destination: Byte): Integer;
var
  Buffer: String;
begin
  Buffer := WordToPChar(MacroNum) + Chr(Source) + Chr(Destination);
  Result := TransmitCommand($50, $63, Buffer, Length(Buffer));
end;

function TWMLouth.GetFromArchiveMacro(MacroNum: Word): Integer;
var
  Buffer: String;
begin
  Buffer := WordToPChar(MacroNum);
  Result := TransmitCommand($50, $64, Buffer, Length(Buffer));
end;

function TWMLouth.SendArchiveMacro(MacroNum: Word): Integer;
var
  Buffer: String;
begin
  Buffer := WordToPChar(MacroNum);
  Result := TransmitCommand($50, $65, Buffer, Length(Buffer));
end;

function TWMLouth.PrepareIDToPlay(MacroNum: Word; PrepareFH: Byte; ID, StartTC, EndTC: String): Integer;
var
  Buffer: String;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := WordToPChar(MacroNum) + Chr(PrepareFH) +
            Chr(Length(ID)) + ID;

  DecodeTimeCode(StartTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  DecodeTimeCode(EndTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  Result := TransmitCommand($50, $66, Buffer, Length(Buffer));
end;

function TWMLouth.CloseIDFromPlay(MacroNum: Word; ID: String): Integer;
var
  Buffer: String;
begin
  Buffer := WordToPChar(MacroNum) +
            Chr(Length(ID)) + ID;

  Result := TransmitCommand($50, $67, Buffer, Length(Buffer));
end;

{ TStatusThread }

constructor TStatusThread.Create(ALouth: TWMLouth);
begin
  FLouth := ALouth;
  FreeOnTerminate := False;
  inherited Create(True);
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
    Buffer: String;
  begin
    Result := D_FALSE;
    ZeroMemory(@APortStateStatus, SizeOf(TPortStateStatus));

    with FLouth do
    begin
      Buffer := Chr($01);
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
    Buffer: String;
    Hour, Minute, Second, Frame: Word;
  begin
    Result := D_FALSE;
    ATC := IDLE_TIMECODE;

    with FLouth do
    begin
      Buffer := Chr($01);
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
//  if not FLouth.Connected then exit;

  with FLouth do
  begin
//    FCriticalSection.Enter;
    try
    ResetEvent(FCompleteEvent);
    try
      FSaveConnected     := FConnected;
      FSaveStateStatus   := FPortStateStatus;
      FSaveTC            := FCurrentTC;

      R := GetStatus(FPortStateStatus);
      if R = D_OK then FConnected := True
      else FConnected := False;

//      Sleep(30);
      if FConnected then
        R := GetTC(FCurrentTC)
      else FCurrentTC := IDLE_TIMECODE;
    finally
      SetEvent(FCompleteEvent);
    end;
    finally
//      FCriticalSection.Leave;
    end;
  end;
end;

procedure TStatusThread.DoControl;
begin
  inherited;
//  if not FLouth.Connected then exit;

  with FLouth do
  begin
//    FCriticalSection.Enter;
    try
    if Assigned(FOnConnectChanged) then
      if FSaveConnected <> FConnected then
        FOnConnectChanged(FLouth, FConnected);

    if Assigned(FOnStateStatusChanged) then
      if (FSaveStateStatus.Idle <> FPortStateStatus.Idle) or
         (FSaveStateStatus.Cue <> FPortStateStatus.Cue) or
         (FSaveStateStatus.PlayRecord <> FPortStateStatus.PlayRecord) or
         (FSaveStateStatus.Still <> FPortStateStatus.Still) or
         (FSaveStateStatus.Jog <> FPortStateStatus.Jog) or
         (FSaveStateStatus.Shuttle <> FPortStateStatus.Shuttle) or
         (FSaveStateStatus.PortBusy <> FPortStateStatus.PortBusy) or
         (FSaveStateStatus.CueDone <> FPortStateStatus.CueDone) then
        FOnStateStatusChanged(FLouth, FPortStateStatus);

    if Assigned(FOnTimeCodeChanged) then
      if FSaveTC <> FCurrentTC then
        FOnTimeCodeChanged(FLouth, FCurrentTC);
    finally
//      FCriticalSection.Leave;
    end;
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
