unit WMLocal;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  SyncObjs, WMSerial;

const
  // Nak Received, Error Bit
  LOCAL_NAK_UNDEFINED = $01;
  LOCAL_NAK_SYNTAX    = $02;
  LOCAL_NAK_CHECKSUM  = $04;
  LOCAL_NAK_PARITY    = $10;
  LOCAL_NAK_OVERRUN   = $20;
  LOCAL_NAK_FRAMING   = $40;
  LOCAL_NAK_TIMEOUT   = $80;

type
  TPortStatus = record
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
    RecordFailed: Boolean;
    RecordCompleted: Boolean;
    CopyFailed: Boolean;
    CopyCompleted: Boolean;
    MoveFailed: Boolean;
    MoveCompleted: Boolean;
    DeleteFailed: Boolean;
    DeleteCompleted: Boolean;
  end;

  TOnConnectChanged = procedure(Sender: TComponent; AConnected: Boolean) of object;
  TOnTimeCodeChanged = procedure(Sender: TComponent; ATC: String) of object;
  TOnStatusChanged = procedure(Sender: TComponent; APortStatus: TPortStatus) of object;
  TOnSystemStatusChanged = procedure(Sender: TComponent; APortSystemStatus: TPortSystemStatus) of object;

  TStatusThread = class;

  TWMLocal = class(TWMSerial)
  private
    { Private declarations }
    FStatusThread: TStatusThread;

    FCriticalSection: TCriticalSection;
    FCaption: String;
    FDeviceID: Integer;
    FPortStatus: TPortStatus;
    FPortSystemStatus: TPortSystemStatus;
    FCurrentTC: String;
    FConnected: Boolean;
    FAutoStatus: Boolean;

    FOnConnectChanged: TOnConnectChanged;
    FOnTimeCodeChanged: TOnTimeCodeChanged;
    FOnStatusChanged: TOnStatusChanged;
    FOnSystemStatusChanged: TOnSystemStatusChanged;

    procedure SetCaption(AValue: String);
    procedure SetDeviceID(AValue: Integer);
    procedure SetAutoStatus(AValue: Boolean);

    function SendCommand(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
    function SendResponse(Cmd1, Cmd2, Cmd3: Byte; DataBuf: String; DataSize: Integer): Integer;
  protected
    procedure DataEvent; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    function CheckSum(AValue: AnsiString; AByteCount: Integer): Boolean;
    function TransmitStatus(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
    function TransmitCommand(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;

    // Immdiate Commands (0X10)
    function Stop: Integer;                     // 0X10.00
    function Play: Integer;                     // 0X10.01
    function Rec: Integer;                      // 0X10.02
    function Pause: Integer;                    // 0X10.04

    // Preset/Select Commands (0X20)
    function PlayCue(ID: String): Integer;                              // 0X20.01
    function RecordCue(ID: String; DurationTC: String): Integer;        // 0X20.02
    function IDCopy(SourceID, TargetPath, TargetID: String): Integer;   // 0X20.11
    function IDMove(SourceID, TargetPath, TargetID: String): Integer;   // 0X20.12
    function IDRemove(ID: String): Integer;                             // 0X20.13

    // Sense Queries (0X30)
    function GetPortStatus(var PortStatus: TPortStatus; var PortSystemStatus: TPortSystemStatus): Integer;       // 0X30.01
    function GetPosition(var TC: String): Integer;                      // 0X30.02
    function GetDropFrame(var DropFrame: Boolean): Integer;             // 0X30.03
    function GetFrameRate(var FrameRate: Double): Integer;              // 0X30.04
    function GetSize(ID: String; var Size: Int64): Integer;             // 0X30.21
    function GetDuration(ID: String; var TC: String): Integer;          // 0X30.22

    property PortStatus: TPortStatus read FPortStatus;
    property PortSystemStatus: TPortSystemStatus read FPortSystemStatus;
    property CurrentTC: String read FCurrentTC;
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property DeviceID: Integer read FDeviceID write SetDeviceID;
//    property LogFolder;
    property AutoStatus: Boolean read FAutoStatus write SetAutoStatus;

    property OnConnectChanged: TOnConnectChanged read FOnConnectChanged write FOnConnectChanged;
    property OnTimeCodeChanged: TOnTimeCodeChanged read FOnTimeCodeChanged write FOnTimeCodeChanged;
    property OnStatusChanged: TOnStatusChanged read FOnStatusChanged write FOnStatusChanged;
    property OnSystemStatusChanged: TOnSystemStatusChanged read FOnSystemStatusChanged write FOnSystemStatusChanged;
  end;

  TStatusThread = class(TThread)
  private
    FLocal: TWMLocal;
    FExecuteEvent: THandle;
    FCompleteEvent: THandle;
    FSaveConnected: Boolean;
    FSaveStatus: TPortStatus;
    FSaveSystemStatus: TPortSystemStatus;
    FSaveTC: String;

    procedure DoStatus;
    procedure DoControl;
  protected
    procedure Execute; override;
  public
    constructor Create(ALocal: TWMLocal);
    destructor Destroy; override;
  end;

implementation

uses RTLConsts;//, WDMain;

{ TWMLocal }

constructor TWMLocal.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;
//  if SyncMode then OnDataEvent := DataEvent;

  ZeroMemory(@FPortStatus, SizeOf(TPortStatus));
  ZeroMemory(@FPortSystemStatus, SizeOf(TPortSystemStatus));
  FCurrentTC := IDLE_TIMECODE;

  FConnected  := False;
  FAutoStatus := False;
end;

destructor TWMLocal.Destroy;
var
  I: Integer;
begin
//  if Assigned(FStatusThread) then
//  begin
//    FStatusThread.Terminate;
{//    SetEvent(FStatusThread.FCompleteEvent);
//    FStatusThread.WaitFor;
    FreeAndNil(FStatusThread); }
//  end;

  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

procedure TWMLocal.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMLocal.SetDeviceID(AValue: Integer);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

procedure TWMLocal.SetAutoStatus(AValue: Boolean);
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

function TWMLocal.CheckSum(AValue: AnsiString; AByteCount: Integer): Boolean;
var
  I, Len: Integer;
  CRC: Byte;
begin
  Result := False;

//  Len := Length(AValue);
  CRC := 0;
//  for I := 3 to Len - 1 do
  for I := 3 to AByteCount - 1 do
    CRC := CRC + Ord(AValue[I]);

//  Result := (CRC = Ord(AValue[Len]));
  Result := (CRC = Ord(AValue[AByteCount]));
end;

function TWMLocal.SendCommand(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: AnsiString;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  Buffer := AnsiChar($02) + AnsiChar($02 + DataSize) + AnsiChar(Cmd1) + AnsiChar(Cmd2) + AnsiString(DataBuf);
  CheckSum := Cmd1 + Cmd2;
  for I := 1 to DataSize do
    CheckSum := CheckSum + Ord(DataBuf[I]);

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

function TWMLocal.SendResponse(Cmd1, Cmd2, Cmd3: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: AnsiString;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  Buffer := #2 + AnsiChar($03 + DataSize) + AnsiChar(Cmd1) + AnsiChar(Cmd2) + AnsiChar(Cmd3) + DataBuf;
  CheckSum := Cmd1 + Cmd2 + Cmd3;
  for I := 1 to DataSize do
    CheckSum := CheckSum + Ord(DataBuf[I]);

  Buffer := Buffer + AnsiChar(CheckSum);

  ErrCnt := 0;
  while ErrCnt < MAX_RETRY do
  begin
    if SendData(Pointer(Buffer), DataSize + 6) = D_FALSE then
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

function TWMLocal.TransmitStatus(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  try
//    FCriticalSection.Enter;
    try
      ResetEvent(FSyncMsgEvent);
      FReceivedBuffer := '';
      FReceivedData := '';

      if SendCommand(Cmd1, Cmd2, DataBuf, DataSize) = D_OK then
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
//      FCriticalSection.Leave;
    end;
  except
    Result := D_FALSE;
//    exit;
  end;
end;

function TWMLocal.TransmitCommand(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

//  FStatusThread.Suspend;
  if Assigned(FStatusThread) then ResetEvent(FStatusThread.FExecuteEvent);
  try
    if Assigned(FStatusThread) then R := WaitForSingleObject(FStatusThread.FCompleteEvent, INFINITE);
    Sleep(30);

//    FCriticalSection.Enter;
    try
      ResetEvent(FSyncMsgEvent);
      FReceivedBuffer := '';
      FReceivedData := '';

      if SendCommand(Cmd1, Cmd2, DataBuf, DataSize) = D_OK then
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
//      FCriticalSection.Leave;
    end;
  finally
//    FStatusThread.Resume;
    if Assigned(FStatusThread) then SetEvent(FStatusThread.FExecuteEvent);
  end;
end;

procedure TWMLocal.DataEvent;
var
  ByteCount: Integer;
label
  Remain;
begin
  inherited;
  Remain:
  if Length(FReceivedBuffer) < 1 then exit;
  // Command 전송 후 Ack/Nack 응답 처리
  case FReceivedBuffer[1] of
    #5: // NAK
      begin
        if Length(FReceivedBuffer) < 2 then exit;
        if (Ord(FReceivedBuffer[2]) and LOCAL_NAK_UNDEFINED) > 0 then FLastResult := E_NAK_UNDEFINED
        else if (Ord(FReceivedBuffer[2]) and LOCAL_NAK_SYNTAX) > 0 then FLastResult := E_NAK_SYNTAX
        else if (Ord(FReceivedBuffer[2]) and LOCAL_NAK_CHECKSUM) > 0 then FLastResult := E_NAK_CHECKSUM
        else if (Ord(FReceivedBuffer[2]) and LOCAL_NAK_PARITY) > 0 then FLastResult := E_NAK_PARITY
        else if (Ord(FReceivedBuffer[2]) and LOCAL_NAK_OVERRUN) > 0 then FLastResult := E_NAK_OVERRUN
        else if (Ord(FReceivedBuffer[2]) and LOCAL_NAK_FRAMING) > 0 then FLastResult := E_NAK_FRAMING
        else if (Ord(FReceivedBuffer[2]) and LOCAL_NAK_TIMEOUT) > 0 then FLastResult := E_NAK_TIMEOUT
        else FLastResult := E_NAK_IGNORED;
        SetEvent(FSyncMsgEvent);
        FReceivedBuffer := '';
      end;
    #4: // ACK
      begin
        if Length(FReceivedBuffer) < 5 then exit;
        FLastResult := PAnsiCharToInt(@FReceivedBuffer[2]);
        SetEvent(FSyncMsgEvent);
        FReceivedBuffer := '';
      end;
//    #0, #1,  //--- 2010.12.14 원인불명, KBS 시청율동영상 Declink Comport 사용 시 #0, #1이 들어 옴
    #2:
      begin
        if Length(FReceivedBuffer) < 2 then exit;
        ByteCount := Ord(FReceivedBuffer[2]);
        if Length(FReceivedBuffer) >= ByteCount + 3 then
        begin
          if CheckSum(FReceivedBuffer, ByteCount + 3) then
          begin
            FLastResult := D_OK;

            FReceivedData := System.Copy(FReceivedBuffer, 3, ByteCount);
          end
          else FLastResult := E_NAK_CHECKSUM;

//          FReceivedBuffer := System.Copy(FReceivedBuffer, ByteCount + 4, Length(FReceivedBuffer));
//          if FReceivedBuffer <> '' then goto Remain;
          SetEvent(FSyncMsgEvent);
          FReceivedBuffer := '';
{        end
        else if (ByteCount <= 0) {or (Length(FReceivedBuffer) > ByteCount + 3) }//then
{        begin
          FLastResult := D_FALSE;
          SetEvent(FSyncMsgEvent);
          FReceivedBuffer := ''; }
        end;
      end;
    else
    begin
//      ShowMessage(PAnsiCharToHexCode(PChar(FReceivedBuffer), Length(FReceivedBuffer)));
//      FReceivedBuffer := Copy(FReceivedBuffer, 2, Length(FReceivedBuffer));
//      if FReceivedBuffer <> '' then goto Remain;
      FLastResult := D_FALSE;
      SetEvent(FSyncMsgEvent);
      FReceivedBuffer := '';
    end;
  end;
end;

{ Immediate Command 1X.XX }

function TWMLocal.Stop: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($10, $00, Buffer, Length(Buffer));
end;

function TWMLocal.Play: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($10, $01, Buffer, Length(Buffer));
end;

function TWMLocal.Rec: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($10, $02, Buffer, Length(Buffer));
end;

function TWMLocal.Pause: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($10, $04, Buffer, Length(Buffer));
end;

{ Preset/Select Commands }

function TWMLocal.PlayCue(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($20, $01, Buffer, Length(Buffer));
end;

function TWMLocal.RecordCue(ID: String; DurationTC: String): Integer;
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

  Result := TransmitCommand($20, $02, Buffer, Length(Buffer));
end;

function TWMLocal.IDCopy(SourceID, TargetPath, TargetID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(SourceID)) + SourceID +
            AnsiChar(Length(TargetPath)) + TargetPath +
            AnsiChar(Length(TargetID)) + TargetID;

  Result := TransmitCommand($20, $11, Buffer, Length(Buffer));
end;

function TWMLocal.IDMove(SourceID, TargetPath, TargetID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(SourceID)) + SourceID +
            AnsiChar(Length(TargetPath)) + TargetPath +
            AnsiChar(Length(TargetID)) + TargetID;

  Result := TransmitCommand($20, $12, Buffer, Length(Buffer));
end;

function TWMLocal.IDRemove(ID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(ID)) + ID;

  Result := TransmitCommand($20, $13, Buffer, Length(Buffer));
end;

{ Sense Queries }

function TWMLocal.GetPortStatus(var PortStatus: TPortStatus; var PortSystemStatus: TPortSystemStatus): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ZeroMemory(@PortStatus, SizeOf(TPortStatus));
  ZeroMemory(@PortSystemStatus, SizeOf(TPortSystemStatus));

  Buffer := '';
  Result := TransmitStatus($30, $01, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 3 then exit;
//    ShowMessage(PAnsiCharToHexCode(PChar(FReceivedData), Length(FReceivedData)));
    PortStatus.Idle        := (Ord(FReceivedData[3]) and $01) > 0;
    PortStatus.Cue         := (Ord(FReceivedData[3]) and $02) > 0;
    PortStatus.PlayRecord  := (Ord(FReceivedData[3]) and $04) > 0;
    PortStatus.Still       := (Ord(FReceivedData[3]) and $08) > 0;
    PortStatus.Jog         := (Ord(FReceivedData[3]) and $10) > 0;
    PortStatus.Shuttle     := (Ord(FReceivedData[3]) and $20) > 0;
    PortStatus.PortBusy    := (Ord(FReceivedData[3]) and $40) > 0;
    PortStatus.CueDone     := (Ord(FReceivedData[3]) and $80) > 0;

    if Length(FReceivedData) < 4 then exit;
//    ShowMessage(PAnsiCharToHexCode(PChar(FReceivedData), Length(FReceivedData)));
    PortSystemStatus.RecordFailed     := (Ord(FReceivedData[4]) and $01) > 0;
    PortSystemStatus.RecordCompleted  := (Ord(FReceivedData[4]) and $02) > 0;
    PortSystemStatus.CopyFailed       := (Ord(FReceivedData[4]) and $04) > 0;
    PortSystemStatus.CopyCompleted    := (Ord(FReceivedData[4]) and $08) > 0;
    PortSystemStatus.MoveFailed       := (Ord(FReceivedData[4]) and $10) > 0;
    PortSystemStatus.MoveCompleted    := (Ord(FReceivedData[4]) and $20) > 0;
    PortSystemStatus.DeleteFailed     := (Ord(FReceivedData[4]) and $40) > 0;
    PortSystemStatus.DeleteCompleted  := (Ord(FReceivedData[4]) and $80) > 0;
  end;
end;

function TWMLocal.GetPosition(var TC: String): Integer;  // 0X30.02
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Word;
begin
  TC := IDLE_TIMECODE;

  Buffer := '';
  Result := TransmitStatus($30, $02, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) < 6 then exit;
    Frame    := BCDToInt(Ord(FReceivedData[3]));
    Second   := BCDToInt(Ord(FReceivedData[4]));
    Minute   := BCDToInt(Ord(FReceivedData[5]));
    Hour     := BCDToInt(Ord(FReceivedData[6]));

    TC       := EncodeTimeCode(Hour, Minute, Second, Frame);
  end;
end;

function TWMLocal.GetDropFrame(var DropFrame: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  DropFrame := False;

  Buffer := '';
  Result := TransmitCommand($30, $03, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) < 3 then exit;
    DropFrame := (Ord(FReceivedData[3]) = 1);
  end;
end;

function TWMLocal.GetFrameRate(var FrameRate: Double): Integer;
var
  Buffer: AnsiString;
begin
  FrameRate := 0;

  Buffer := '';
  Result := TransmitCommand($30, $04, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) < 10 then exit;
    FrameRate := PAnsiCharToDouble(@FReceivedData[3]);
  end;
end;

function TWMLocal.GetSize(ID: String; var Size: Int64): Integer;
var
  Buffer: AnsiString;
begin
  Size := 0;

  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($30, $21, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) < 3 then exit;
    Size := PAnsiCharToInt64(@FReceivedData[3]);
  end;
end;

function TWMLocal.GetDuration(ID: String; var TC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Word;
begin
  TC := IDLE_TIMECODE;

  Buffer := AnsiChar(Length(ID)) + ID;
  Result := TransmitCommand($30, $22, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) < 6 then exit;
    Frame    := BCDToInt(Ord(FReceivedData[3]));
    Second   := BCDToInt(Ord(FReceivedData[4]));
    Minute   := BCDToInt(Ord(FReceivedData[5]));
    Hour     := BCDToInt(Ord(FReceivedData[6]));

    TC       := EncodeTimeCode(Hour, Minute, Second, Frame);
  end;
end;

{ TStatusThread }

constructor TStatusThread.Create(ALocal: TWMLocal);
begin
  FLocal := ALocal;
  FreeOnTerminate := True;
  inherited Create(True);
end;

destructor TStatusThread.Destroy;
begin
  inherited Destroy;
end;

procedure TStatusThread.DoStatus;
var
  R: Integer;

  function GetStatus(var APortStatus: TPortStatus; var APortSystemStatus: TPortSystemStatus): Integer;
  var
    Buffer: AnsiString;
  begin
    Result := D_FALSE;
//    ZeroMemory(@APortStatus, SizeOf(TPortStatus));
//    ZeroMemory(@APortSystemStatus, SizeOf(TPortSystemStatus));

    with FLocal do
    begin
      Buffer := '';
      Result := TransmitStatus($30, $01, Buffer, Length(Buffer));

      if Result = D_OK then
      begin
        if Length(FReceivedData) < 3 then exit;
    //    ShowMessage(PAnsiCharToHexCode(PChar(FReceivedData), Length(FReceivedData)));
        APortStatus.Idle        := (Ord(FReceivedData[3]) and $01) > 0;
        APortStatus.Cue         := (Ord(FReceivedData[3]) and $02) > 0;
        APortStatus.PlayRecord  := (Ord(FReceivedData[3]) and $04) > 0;
        APortStatus.Still       := (Ord(FReceivedData[3]) and $08) > 0;
        APortStatus.Jog         := (Ord(FReceivedData[3]) and $10) > 0;
        APortStatus.Shuttle     := (Ord(FReceivedData[3]) and $20) > 0;
        APortStatus.PortBusy    := (Ord(FReceivedData[3]) and $40) > 0;
        APortStatus.CueDone     := (Ord(FReceivedData[3]) and $80) > 0;

        if Length(FReceivedData) < 4 then exit;
    //    ShowMessage(PAnsiCharToHexCode(PChar(FReceivedData), Length(FReceivedData)));
        APortSystemStatus.RecordFailed     := (Ord(FReceivedData[4]) and $01) > 0;
        APortSystemStatus.RecordCompleted  := (Ord(FReceivedData[4]) and $02) > 0;
        APortSystemStatus.CopyFailed       := (Ord(FReceivedData[4]) and $04) > 0;
        APortSystemStatus.CopyCompleted    := (Ord(FReceivedData[4]) and $08) > 0;
        APortSystemStatus.MoveFailed       := (Ord(FReceivedData[4]) and $10) > 0;
        APortSystemStatus.MoveCompleted    := (Ord(FReceivedData[4]) and $20) > 0;
        APortSystemStatus.DeleteFailed     := (Ord(FReceivedData[4]) and $40) > 0;
        APortSystemStatus.DeleteCompleted  := (Ord(FReceivedData[4]) and $80) > 0;
      end;
    end;
  end;

  function GetTC(var ATC: String): Integer;  // 0X30.02
  var
    Buffer: AnsiString;
    Hour, Minute, Second, Frame: Word;
  begin
    Result := D_FALSE;
//    ATC := IDLE_TIMECODE;

    with FLocal do
    begin
      Buffer := '';
      Result := TransmitStatus($30, $02, Buffer, Length(Buffer));
      if Result = D_OK then
      begin
        if Length(FReceivedData) < 6 then exit;
        Frame    := BCDToInt(Ord(FReceivedData[3]));
        Second   := BCDToInt(Ord(FReceivedData[4]));
        Minute   := BCDToInt(Ord(FReceivedData[5]));
        Hour     := BCDToInt(Ord(FReceivedData[6]));

        ATC       := EncodeTimeCode(Hour, Minute, Second, Frame);
      end;
    end;
  end;

begin
  inherited;
  if not FLocal.Connected then exit;

  with FLocal do
  begin
    ResetEvent(FCompleteEvent);
    try
      FSaveConnected     := FConnected;
      FSaveStatus        := FPortStatus;
      FSaveSystemStatus  := FPortSystemStatus;
      FSaveTC            := FCurrentTC;

      R := GetStatus(FPortStatus, FPortSystemStatus);
      if R = D_OK then FConnected := True
//      if R <> D_FALSE then FConnected := True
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
  if not FLocal.Connected then exit;

  with FLocal do
  begin
    if Assigned(FOnStatusChanged) then
      if (FSaveStatus.Idle <> FPortStatus.Idle) or
         (FSaveStatus.Cue <> FPortStatus.Cue) or
         (FSaveStatus.PlayRecord <> FPortStatus.PlayRecord) or
         (FSaveStatus.Still <> FPortStatus.Still) or
         (FSaveStatus.Jog <> FPortStatus.Jog) or
         (FSaveStatus.Shuttle <> FPortStatus.Shuttle) or
         (FSaveStatus.PortBusy <> FPortStatus.PortBusy) or
         (FSaveStatus.CueDone <> FPortStatus.CueDone) then
        FOnStatusChanged(FLocal, FPortStatus);

    if Assigned(FOnSystemStatusChanged) then
      if (FSaveSystemStatus.RecordFailed <> FPortSystemStatus.RecordFailed) or
         (FSaveSystemStatus.RecordCompleted <> FPortSystemStatus.RecordCompleted) or
         (FSaveSystemStatus.CopyFailed <> FPortSystemStatus.CopyFailed) or
         (FSaveSystemStatus.CopyCompleted <> FPortSystemStatus.CopyCompleted) or
         (FSaveSystemStatus.MoveFailed <> FPortSystemStatus.MoveFailed) or
         (FSaveSystemStatus.MoveCompleted <> FPortSystemStatus.MoveCompleted) or
         (FSaveSystemStatus.DeleteFailed <> FPortSystemStatus.DeleteFailed) or
         (FSaveSystemStatus.DeleteCompleted <> FPortSystemStatus.DeleteCompleted) then
        FOnSystemStatusChanged(FLocal, FPortSystemStatus);

    if Assigned(FOnTimeCodeChanged) then
      if FSaveTC <> FCurrentTC then
        FOnTimeCodeChanged(FLocal, FCurrentTC);

    if Assigned(FOnConnectChanged) then
      if FSaveConnected <> FConnected then
        FOnConnectChanged(FLocal, FConnected);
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
