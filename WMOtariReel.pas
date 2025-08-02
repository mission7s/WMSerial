unit WMOtariReel;

interface

uses
  Forms, Windows, Messages, SysUtils, Classes, WMSerial, SyncObjs, Dialogs;

const
  // Nak Received, Error Bit
  OTARI_REEL_NAK_UNDEFINED = $01;
  OTARI_REEL_NAK_SYNTAX    = $02;
  OTARI_REEL_NAK_CHECKSUM  = $04;
  OTARI_REEL_NAK_PARITY    = $10;
  OTARI_REEL_NAK_OVERRUN   = $20;
  OTARI_REEL_NAK_FRAMING   = $40;
  OTARI_REEL_NAK_TIMEOUT   = $80;

type
  TWMOtariReel = class(TWMSerial)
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

    function CheckSum(AValue: String): Boolean;
    function TransmitCommand(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;

    // Stand By 0X24.01
    function StandByOn1: Integer;
    function StandByOn2: Integer;
    function StandByOn3: Integer;

    // Control 0X23.01
    function Stop: Integer;
    function Play: Integer;
    function Rec: Integer;
    function FastFWD: Integer;
    function Rewind: Integer;
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property DeviceID: Word read FDeviceID write SetDeviceID;
  end;

implementation

{ TWMOtariReel }

constructor TWMOtariReel.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;
//  if SyncMode then OnDataEvent := DataEvent;
end;

destructor TWMOtariReel.Destroy;
begin
  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

procedure TWMOtariReel.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMOtariReel.SetDeviceID(AValue: Word);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

function TWMOtariReel.CheckSum(AValue: String): Boolean;
var
  Len: Integer;
begin
  Result := False;

  Len := Length(AValue);

  Result := (Ord(AValue[Len]) = $0D);
end;

procedure TWMOtariReel.DataEvent;
var
  ByteCount: Integer;
begin
  inherited;
  
{  ByteCount := Ord(FReceivedBuffer[1]) and $0F;
  if Length(FReceivedBuffer) = (ByteCount + 3) then
  begin
    if Copy(FReceivedBuffer, 1, 2) = #$10#$01 then // Ack
    begin
      if CheckSum(FReceivedBuffer) then FLastResult := D_OK
      else FLastResult := E_NAK_CHECKSUM;
    end
    else if Copy(FReceivedBuffer, 1, 2) = #$11#$12 then // Nak
    begin
      if CheckSum(FReceivedBuffer) then
      begin
        if (Ord(FReceivedBuffer[3]) and OTARI_REEL_NAK_UNDEFINED) > 0 then FLastResult := E_NAK_UNDEFINED
        else if (Ord(FReceivedBuffer[3]) and OTARI_REEL_NAK_SYNTAX) > 0 then FLastResult := E_NAK_SYNTAX
        else if (Ord(FReceivedBuffer[3]) and OTARI_REEL_NAK_CHECKSUM) > 0 then FLastResult := E_NAK_CHECKSUM
        else if (Ord(FReceivedBuffer[3]) and OTARI_REEL_NAK_PARITY) > 0 then FLastResult := E_NAK_PARITY
        else if (Ord(FReceivedBuffer[3]) and OTARI_REEL_NAK_OVERRUN) > 0 then FLastResult := E_NAK_OVERRUN
        else if (Ord(FReceivedBuffer[3]) and OTARI_REEL_NAK_FRAMING) > 0 then FLastResult := E_NAK_FRAMING
        else if (Ord(FReceivedBuffer[3]) and OTARI_REEL_NAK_TIMEOUT) > 0 then FLastResult := E_NAK_TIMEOUT
        else FLastResult := E_NAK_IGNORED;
      end
      else FLastResult := E_NAK_CHECKSUM;
    end
    else // Data
    begin
      if CheckSum(FReceivedBuffer) then
      begin
        // Checksum을 제외한 데이타
        FReceivedData := System.Copy(FReceivedBuffer, 1, ByteCount + 2);
        FLastResult := D_OK;
      end
      else FLastResult := E_NAK_CHECKSUM;
    end;
    SetEvent(FSyncMsgEvent);
    FReceivedBuffer := '';
  end; }
  SetEvent(FSyncMsgEvent);
  FReceivedBuffer := '';
end;

function TWMOtariReel.SendCommand(Cmd1, Cmd2: BYTE; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: AnsiString;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  Buffer := Chr(Cmd1) + Chr(Cmd2) + DataBuf;
  CheckSum := $0D;

  Buffer := Buffer + Chr(CheckSum);

  ErrCnt := 0;
  while ErrCnt < MAX_RETRY do
  begin
    if SendData(Pointer(Buffer), DataSize + 3) = D_FALSE then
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

function TWMOtariReel.TransmitCommand(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;
  ResetEvent(FSyncMsgEvent);
  FReceivedBuffer := '';
  FReceivedData := '';

  FCriticalSection.Enter;
  Result := SendCommand(Cmd1, Cmd2, DataBuf, DataSize);
{  if SendCommand(Cmd1, Cmd2, DataBuf, DataSize) = D_OK then
  begin
    R := WaitForSingleObject(FSyncMsgEvent, FTimeOut);
    case R of
      WAIT_OBJECT_0:
        begin
          Result := FLastResult;
        end;
      else Result := E_TIMEOUT;
     end;
  end; }
  FCriticalSection.Leave;
end;

{ Stand By }

function TWMOtariReel.StandByOn1: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '1F';
  Result := TransmitCommand($24, $30, Buffer, Length(Buffer));
end;

function TWMOtariReel.StandByOn2: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '1x1';
  Result := TransmitCommand($24, $30, Buffer, Length(Buffer));
end;

function TWMOtariReel.StandByOn3: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '16';
  Result := TransmitCommand($24, $30, Buffer, Length(Buffer));
end;

{ Control }

function TWMOtariReel.Stop: Integer;
var
  Buffer: AnsiString;
begin
  // ON
  Buffer := '11101';
  Result := TransmitCommand($23, $30, Buffer, Length(Buffer));

  Sleep(100);

  // OFF
  Buffer := '11100';
  Result := TransmitCommand($23, $30, Buffer, Length(Buffer));
end;

function TWMOtariReel.Play: Integer;
var
  Buffer: AnsiString;
begin
  // ON
  Buffer := '11001';
  Result := TransmitCommand($23, $30, Buffer, Length(Buffer));

  Sleep(100);

  // OFF
  Buffer := '11000';
  Result := TransmitCommand($23, $30, Buffer, Length(Buffer));
end;

function TWMOtariReel.Rec: Integer;
var
  Buffer: AnsiString;
begin
// 정의된것이 없음
{  Buffer := '';
  Result := TransmitCommand($23, $30, Buffer, Length(Buffer)); }
end;

function TWMOtariReel.FastFWD: Integer;
var
  Buffer: AnsiString;
begin
  // ON
  Buffer := '11201';
  Result := TransmitCommand($23, $30, Buffer, Length(Buffer));

  Sleep(100);

  // OFF
  Buffer := '11200';
  Result := TransmitCommand($23, $30, Buffer, Length(Buffer));
end;

function TWMOtariReel.Rewind: Integer;
var
  Buffer: AnsiString;
begin
  // ON
  Buffer := '11301';
  Result := TransmitCommand($23, $30, Buffer, Length(Buffer));

  Sleep(100);

  // OFF
  Buffer := '11300';
  Result := TransmitCommand($23, $30, Buffer, Length(Buffer));
end;

end.
