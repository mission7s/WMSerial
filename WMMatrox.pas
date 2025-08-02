unit WMMatrox;

interface

uses
  Forms, Windows, Messages, SysUtils, Classes, WMSerial, SyncObjs, Dialogs;

const
  // Nak Received, Error Bit
  MATROX_NAK_UNDEFINED = $01;
  MATROX_NAK_SYNTAX    = $02;
  MATROX_NAK_CHECKSUM  = $04;
  MATROX_NAK_PARITY    = $10;
  MATROX_NAK_OVERRUN   = $20;
  MATROX_NAK_FRAMING   = $40;
  MATROX_NAK_TIMEOUT   = $80;

type
  TMtxPortStatus = (psUninitialized, psStopped, psPaused, psPlaying, psStatusError);
  
  TWMMatrox = class(TWMSerial)
  private
    FCaption: String;
    FDeviceID: Word;
    FCriticalSection: TCriticalSection;

    procedure SetCaption(AValue: String);
    procedure SetDeviceID(AValue: Word);

    function SendCommand(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
  protected
    { Protected declarations }
    procedure DataEvent; override;
  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    function CheckSum(AValue: AnsiString): Boolean;
    function TransmitCommand(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
    function TransmitResponse(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;

    // Immediate Control 0X10
    function Stop: Integer;   // 0X10.00
    function Play: Integer;   // 0X10.01
    function Rec: Integer;    // 0X10.02
    function Pause: Integer;  // 0X10.03

    // Preset/Select Control 0X20
    function RecordCue(FileName, DurationTC: String): Integer;                  // 0X20.00
    function PlayCue(FileName: String): Integer;                                // 0X20.01
    function RecordCueWithData(FileName, StartTC, DurationTC: String): Integer; // 0X20.02
    function PlayCueWithData(FileName, StartTC, DurationTC: String): Integer;   // 0X20.03

    // Query Control 0X30
    function GetPortStatus(var PortStatus: TMtxPortStatus): Integer;  // 0X30.00
    function GetPositionFrame(var CurrentFrame: LongInt): Integer;    // 0X20.01
    function GetFrameCount(var FrameCount: LongInt): Integer;         // 0X20.02
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property DeviceID: Word read FDeviceID write SetDeviceID;
  end;

implementation

{ TWMMatrox }

constructor TWMMatrox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;
//  if SyncMode then OnDataEvent := DataEvent;
end;

destructor TWMMatrox.Destroy;
begin
  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

procedure TWMMatrox.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMMatrox.SetDeviceID(AValue: Word);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

function TWMMatrox.CheckSum(AValue: AnsiString): Boolean;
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

procedure TWMMatrox.DataEvent;
var
  ByteCount: Integer;
begin
  inherited;

  case FReceivedBuffer[1] of
    #5: // NAK
      begin
        if (Ord(FReceivedBuffer[2]) and MATROX_NAK_UNDEFINED) > 0 then FLastResult := E_NAK_UNDEFINED
        else if (Ord(FReceivedBuffer[2]) and MATROX_NAK_SYNTAX) > 0 then FLastResult := E_NAK_SYNTAX
        else if (Ord(FReceivedBuffer[2]) and MATROX_NAK_CHECKSUM) > 0 then FLastResult := E_NAK_CHECKSUM
        else if (Ord(FReceivedBuffer[2]) and MATROX_NAK_PARITY) > 0 then FLastResult := E_NAK_PARITY
        else if (Ord(FReceivedBuffer[2]) and MATROX_NAK_OVERRUN) > 0 then FLastResult := E_NAK_OVERRUN
        else if (Ord(FReceivedBuffer[2]) and MATROX_NAK_FRAMING) > 0 then FLastResult := E_NAK_FRAMING
        else if (Ord(FReceivedBuffer[2]) and MATROX_NAK_TIMEOUT) > 0 then FLastResult := E_NAK_TIMEOUT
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

function TWMMatrox.SendCommand(Cmd1, Cmd2: BYTE; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: AnsiString;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  Buffer := AnsiChar($02) + AnsiChar($02 + DataSize) + AnsiChar(CMD1) + AnsiChar(CMD2) + AnsiString(DataBuf);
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

function TWMMatrox.TransmitCommand(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;
  ResetEvent(FSyncMsgEvent);
  FReceivedBuffer := '';
  FReceivedData := '';

  FCriticalSection.Enter;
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
  FCriticalSection.Leave;
end;

function TWMMatrox.TransmitResponse(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
begin
  Result := D_FALSE;

  FCriticalSection.Enter;
  Result := SendCommand(Cmd1, Cmd2, DataBuf, DataSize);
  FCriticalSection.Leave;
end;

{ Immediate Control 1X.XX }

function TWMMatrox.Stop: Integer;
begin
  Result := TransmitCommand($10, $00, '', 0);
end;

function TWMMatrox.Play: Integer;
begin
  Result := TransmitCommand($10, $01, '', 0);
end;

function TWMMatrox.Rec: Integer;
begin
  Result := TransmitCommand($10, $02, '', 0);
end;

function TWMMatrox.Pause: Integer;
begin
  Result := TransmitCommand($10, $04, '', 0);
end;

{ Preset/Select Control 2X.XX }

function TWMMatrox.RecordCue(FileName, DurationTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := AnsiChar(Length(FileName)) + FileName;

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($20, $00, Buffer, Length(Buffer));
end;

function TWMMatrox.PlayCue(FileName: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(FileName)) + FileName;

  Result := TransmitCommand($20, $01, Buffer, Length(Buffer));
end;

function TWMMatrox.RecordCueWithData(FileName, StartTC, DurationTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := AnsiChar(Length(FileName)) + FileName;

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

  Result := TransmitCommand($20, $02, Buffer, Length(Buffer));
end;

function TWMMatrox.PlayCueWithData(FileName, StartTC, DurationTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := AnsiChar(Length(FileName)) + FileName;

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

  Result := TransmitCommand($20, $03, Buffer, Length(Buffer));
end;

// Query Control 0X30
function TWMMatrox.GetPortStatus(var PortStatus: TMtxPortStatus): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ZeroMemory(@PortStatus, SizeOf(TMtxPortStatus));

  Buffer := '';
  Result := TransmitCommand($30, $00, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    PortStatus := TMtxPortStatus(Ord(FReceivedData[4]));
  end;
end;

function TWMMatrox.GetPositionFrame(var CurrentFrame: LongInt): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  CurrentFrame := 0;

  Buffer := '';
  Result := TransmitCommand($30, $01, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    CurrentFrame := PAnsiCharToInt(@FReceivedData[4]);
  end;
end;

function TWMMatrox.GetFrameCount(var FrameCount: LongInt): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  FrameCount := 0;

  Buffer := '';
  Result := TransmitCommand($30, $02, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    FrameCount := PAnsiCharToInt(@FReceivedData[4]);
  end;
end;

end.
