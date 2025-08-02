unit WMLyric;

interface

uses
  Windows, Messages, SysUtils, Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms,
  Vcl.Dialogs, SyncObjs, WMSerial;

const
  // Nak Received, Error Bit
{  LYRIC_NAK_TIMEOUT             = $00000001;
  LYRIC_NAK_UNIMPLEMENTED       = $00000002;
  LYRIC_NAK_ILLEGAL_SERVICE     = $00000003;
  LYRIC_NAK_ILLEGAL_NODE        = $00000004;
  LYRIC_NAK_OBJECT_DELETED      = $00000005;
  LYRIC_NAK_INVALID_OBJECT_ID   = $00000006;
  LYRIC_NAK_INCORRECT_OBJECT_ID = $00000007;
  LYRIC_NAK_INCORRECT_OBJECT_TYPE = $00000008;
  LYRIC_NAK_OBJECT_NOTFOUND       = $00000009;
  LYRIC_NAK_NO_TASK_CONTROL_BLOCKS = $00000014;
  LYRIC_NAK_NO_STACK_SPACE_AVAILABLE = $00000015; }

  LYRIC_NAK_SYNTAX        = $00805001;
  LYRIC_NAK_SCRIPT        = $00805002;
  LYRIC_NAK_DIRECTORY     = $00805003;
  LYRIC_NAK_MESSAGE       = $00805004;
  LYRIC_NAK_VALUE         = $00805005;
  LYRIC_NAK_IGNORED       = $00805006;
  LYRIC_NAK_COMMAND       = $00805007;
  LYRIC_NAK_NOTAVAILABLE  = $00805008;

type
  TWMLyric = class(TWMSerial)
  private
    { Private declarations }
    FCaption: String;
    FDeviceID: Word;
    FCriticalSection: TCriticalSection;
    FLastCMD: Byte;

    procedure SetCaption(AValue: String);
    procedure SetDeviceID(AValue: Word);

    function SendCommand(ACMD: Byte; ADataBuf: String; ADataSize: Integer): Integer;
  protected
    { Protected declarations }
    procedure DataEvent; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    function CheckSum(AValue: AnsiString): Boolean;
    function TransmitCommand(ACMD: Byte; ADataBuf: String; ADataSize: Integer): Integer;

    // Procedure for Lyric Command
    // E Commands - Send and Execute Macros
    function ExecuteMacros(AMacroBufs: array of String): Integer; // E

    // V Commands - Special Effects and Control
    function Read(AFrameBuffer: Byte; AMsgNo: Integer; ADisplayMode: Byte; ADataBufs: array of String): Integer;                     // V\5\3
    function ReadMessage(AFrameBuffer: Byte; AMsgNo: Integer; ADisplayMode: Byte; ADataBufs: array of String): Integer;

    // Y Commands - Assorted
    function ErasesCLIAcute: Integer; // Y\CD
    function ClearFrameBuffer(AFrameBuffer: Byte): Integer; // Y\C5\FE
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property DeviceID: Word read FDeviceID write SetDeviceID;
  end;

implementation

{ TWMLyric }

constructor TWMLyric.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;
//  if SyncMode then OnDataEvent := DataEvent;
end;

destructor TWMLyric.Destroy;
begin
  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

procedure TWMLyric.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMLyric.SetDeviceID(AValue: Word);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

function TWMLyric.CheckSum(AValue: AnsiString): Boolean;
var
  I, Len: Integer;
  CRC: Byte;
begin
  Result := False;

  Len := Length(AValue);
  CRC := 0;
  for I := 1 to Len - 1 do
    CRC := CRC + Ord(AValue[I]);
//  CRC := not (CRC) + 1;

  Result := (CRC = Ord(AValue[Len]));
end;

function TWMLyric.SendCommand(ACMD: Byte; ADataBuf: String; ADataSize: Integer): Integer;
var
//  Buffer: PByte;
  Buffer: WideString;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

{  Buffer := GetMemory(ADataSize + 6);
  try
    Buffer[0] := ACMD;
    Buffer[1] := Ord('\');
    for I := 2 to ADataSize + 1 do
      Buffer[I] := Ord(ADataBuf[I - 1]);

    Buffer[ADataSize + 2] := Ord('\');
    Buffer[ADataSize + 3] := Ord('\');

{    CheckSum := ACMD;
    for I := 1 to ADataSize do
      CheckSum := CheckSum + Ord(ADataBuf[I]);

    CheckSum := CheckSum + Ord('\') + Ord('\');

    Buffer[ADataSize + 4] := CheckSum; }
{    Buffer[ADataSize + 4] := 13;
    Buffer[ADataSize + 5] := 10;

    ErrCnt := 0;
    while ErrCnt < MAX_RETRY do
    begin
      if SendData(Pointer(Buffer), ADataSize + 6) = D_FALSE then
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
  finally
    FreeMemory(Buffer);
  end; }


  Buffer := WideChar(ACMD) + '\' + WideString(ADataBuf);
//  ShowMessage(PAnsiCharToHexCode(PAnsiChar(Buffer), Length(Buffer)));
{  CheckSum := ACMD;
  for I := 1 to ADataSize do
    CheckSum := CheckSum + Ord(ADataBuf[I]);
  CheckSum := CheckSum + Ord('\') + Ord('\');

//  CheckSum := 0 - CheckSum;
  Buffer := Buffer + '\\' + WideChar(CheckSum) + #13#10;  }

  Buffer := Buffer + '\\' + #13#10;

  ErrCnt := 0;
  while ErrCnt < MAX_RETRY do
  begin
    if SendData(Pointer(Buffer), Length(Buffer) * 2) = D_FALSE then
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

function TWMLyric.TransmitCommand(ACMD: Byte; ADataBuf: String; ADataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  FReceivedBuffer := '';
  FReceivedData := '';

  FCriticalSection.Enter;
  try
    FLastCMD := ACMD;
    if SendCommand(ACMD, ADataBuf, ADataSize) = D_OK then
    begin
      ResetEvent(FSyncMsgEvent);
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

procedure TWMLyric.DataEvent;
var
  Len: Integer;
begin
  inherited;
  Len := Length(FReceivedBuffer);
  if Len < 1 then exit;
  case FReceivedBuffer[1] of
{    #5: // NAK
      begin
{        if Length(FReceivedBuffer) < 2 then exit;
        if (Ord(FReceivedBuffer[2]) and LYRIC_NAK_UNDEFINED) > 0 then FLastResult := E_NAK_UNDEFINED
        else if (Ord(FReceivedBuffer[2]) and LYRIC_NAK_SYNTAX) > 0 then FLastResult := E_NAK_SYNTAX
        else if (Ord(FReceivedBuffer[2]) and LYRIC_NAK_CHECKSUM) > 0 then FLastResult := E_NAK_CHECKSUM
        else if (Ord(FReceivedBuffer[2]) and LYRIC_NAK_PARITY) > 0 then FLastResult := E_NAK_PARITY
        else if (Ord(FReceivedBuffer[2]) and LYRIC_NAK_OVERRUN) > 0 then FLastResult := E_NAK_OVERRUN
        else if (Ord(FReceivedBuffer[2]) and LYRIC_NAK_FRAMING) > 0 then FLastResult := E_NAK_FRAMING
        else if (Ord(FReceivedBuffer[2]) and LYRIC_NAK_TIMEOUT) > 0 then FLastResult := E_NAK_TIMEOUT
        else FLastResult := E_NAK_IGNORED; }
{        SetEvent(FSyncMsgEvent);
        FReceivedBuffer := '';
      end;
    #4: // ACK
      begin
        FLastResult := D_OK;
        SetEvent(FSyncMsgEvent);
        FReceivedBuffer := '';
      end; }
    #42:  // Success (*)
      begin
        if (Len < 6) then exit;
        if (FReceivedBuffer[3] = #13) and
           (FReceivedBuffer[5] = #10) then
        begin
          if (AnsiChar(FLastCMD) in ['V', 'X', 'R']) then
          begin
            FReceivedData := '';
            FReceivedBuffer := '';
            exit;
          end
          else
          begin
            FReceivedData := '';
            FLastResult := D_OK;
            SetEvent(FSyncMsgEvent);
            FReceivedBuffer := '';
          end;
        end
        else if (FReceivedBuffer[Len - 3] = #13) and
                (FReceivedBuffer[Len - 1] = #10) then
        begin
//         if CheckSum(FReceivedBuffer) then
          begin
            FReceivedData := System.Copy(FReceivedBuffer, 3, Len - 6);
            FLastResult := D_OK;
//            ShowMessage(PAnsiCharToHexCode(@FReceivedData[1], Length(FReceivedData)));
          end;{
          else FLastResult := E_NAK_CHECKSUM; }
          SetEvent(FSyncMsgEvent);
          FReceivedBuffer := '';
        end;
      end;
    else
    begin
      if ((Len >= 4) and (FReceivedBuffer[Len - 3] = #13)) and // Error Code
         ((Len >= 6) and (FReceivedBuffer[Len - 1] = #10)) then
      begin
        FLastResult := PAnsiCharToInt(@FReceivedBuffer[1]);
      end
      else FLastResult := D_FALSE;
      SetEvent(FSyncMsgEvent);
      FReceivedBuffer := '';
    end;
  end;
end;

{ E Commands - Send and Execute Macros }
function TWMLyric.ExecuteMacros(AMacroBufs: array of String): Integer;
var
  I: Integer;
  Buffer: AnsiString;
begin
  for I := Low(AMacroBufs) to High(AMacroBufs) do
    if I = 0 then
      Buffer := AMacroBufs[I]
    else
      Buffer := Buffer + '~' + AMacroBufs[I];

  Result := TransmitCommand(Byte('E'), Buffer, Length(Buffer));
end;

{ V Commands - Special Effects and Control }

function TWMLyric.Read(AFrameBuffer: Byte; AMsgNo: Integer; ADisplayMode: Byte; ADataBufs: array of String): Integer;                     // V\5\3
var
  I: Integer;
  Buffer: AnsiString;
begin
  Buffer := Format('5\3\1\%d\%d\%d', [AFrameBuffer, AMsgNo, ADisplayMode]);
  for I := Low(ADataBufs) to High(ADataBufs) do
    Buffer := Buffer + '\' + ADataBufs[I];

  Result := TransmitCommand(Byte('V'), Buffer, Length(Buffer));
end;

function TWMLyric.ReadMessage(AFrameBuffer: Byte; AMsgNo: Integer; ADisplayMode: Byte; ADataBufs: array of String): Integer;
var
  I: Integer;
  Buffer: AnsiString;
begin
  Buffer := Format('5\13\1\%d\%d\%d', [AFrameBuffer, AMsgNo, ADisplayMode]);
  for I := Low(ADataBufs) to High(ADataBufs) do
    Buffer := Buffer + '\' + ADataBufs[I];

  Result := TransmitCommand(Byte('V'), Buffer, Length(Buffer));
end;

{ Y Commands - Assorted }

function TWMLyric.ErasesCLIAcute: Integer;
var
  I: Integer;
  Buffer: AnsiString;
begin
  Buffer := 'Í';
  Result := TransmitCommand(Byte('Y'), Buffer, Length(Buffer));
end;

function TWMLyric.ClearFrameBuffer(AFrameBuffer: Byte): Integer;
var
  I: Integer;
  Buffer: AnsiString;
begin
  Buffer := Format('Õþ%d', [AFrameBuffer]);
  Result := TransmitCommand(Byte('Y'), Buffer, Length(Buffer));
end;

end.
