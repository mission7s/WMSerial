unit WMIStore;

interface

uses
  Windows, Messages, SysUtils, Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms,
  Vcl.Dialogs, SyncObjs, WMSerial;

const
  // Nak Received, Error Bit
  ISTORE_NAK_SYNTAX        = $00805001;
  ISTORE_NAK_SCRIPT        = $00805002;
  ISTORE_NAK_DIRECTORY     = $00805003;
  ISTORE_NAK_MESSAGE       = $00805004;
  ISTORE_NAK_VALUE         = $00805005;
  ISTORE_NAK_IGNORED       = $00805006;
  ISTORE_NAK_COMMAND       = $00805007;
  ISTORE_NAK_NOTAVAILABLE  = $00805008;

type
  TWMIStore = class(TWMSerial)
  private
    { Private declarations }
    FCaption: String;
    FDeviceID: Word;
    FCriticalSection: TCriticalSection;
    FLastCommand: AnsiString;
    FUserID: AnsiString;
    FPassword: AnsiString;

    procedure SetCaption(AValue: String);
    procedure SetDeviceID(AValue: Word);

    function SendCommand(ACMD: Byte; ADataBuf: AnsiString; ADataSize: Integer): Integer;
    function SendCommonData(ADataBuf: AnsiString; ADataSize: Integer): Integer;
  protected
    { Protected declarations }
    procedure DataEvent; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    function TransmitCommand(ACMD: Byte; ADataBuf: AnsiString; ADataSize: Integer): Integer;
    function TransmitCommonData(ADataBuf: AnsiString; ADataSize: Integer): Integer;

    function User(AID: String): Integer;
    function Password(APassword: String): Integer;

    // Y Commands
    function Read(ASceneID: String): Integer;
    function Erase: Integer;
    function Dissolve: Integer;
    function Slide: Integer;
    function Venetian: Integer;
    function Take: Integer;
    function Play: Integer;
    function UserCommand(ACommand: String): Integer;
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property DeviceID: Word read FDeviceID write SetDeviceID;
  end;

implementation

{ TWMIStore }

constructor TWMIStore.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;
//  if SyncMode then OnDataEvent := DataEvent;
end;

destructor TWMIStore.Destroy;
begin
  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

procedure TWMIStore.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMIStore.SetDeviceID(AValue: Word);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

function TWMIStore.SendCommand(ACMD: Byte; ADataBuf: AnsiString; ADataSize: Integer): Integer;
var
  Buffer: PByte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  Buffer := GetMemory(ADataSize + 6);
  try
    Buffer[0] := ACMD;
    Buffer[1] := Ord('\');
    for I := 2 to ADataSize + 1 do
      Buffer[I] := Ord(ADataBuf[I - 1]);

    Buffer[ADataSize + 2] := Ord('\');
    Buffer[ADataSize + 3] := Ord('\');
    Buffer[ADataSize + 4] := Ord(#13);
    Buffer[ADataSize + 5] := Ord(#10);

    SetLength(FLastCommand, ADataSize + 6);
    Move(Buffer^, FLastCommand[1], ADataSize + 6);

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
  end;
end;

function TWMIStore.SendCommonData(ADataBuf: AnsiString; ADataSize: Integer): Integer;
var
  Buffer: PByte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  Buffer := GetMemory(ADataSize + 2);
  try
    for I := 0 to ADataSize - 1 do
      Buffer[I] := Ord(ADataBuf[I + 1]);

    Buffer[ADataSize] := Ord(#13);
    Buffer[ADataSize + 1] := Ord(#10);

    SetLength(FLastCommand, ADataSize + 2);
    Move(Buffer^, FLastCommand[1], ADataSize + 2);

    ErrCnt := 0;
    while ErrCnt < MAX_RETRY do
    begin
      if SendData(Pointer(Buffer), ADataSize + 2) = D_FALSE then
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
  end;
end;

function TWMIStore.TransmitCommand(ACMD: Byte; ADataBuf: AnsiString; ADataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  FReceivedBuffer := '';
  FReceivedData := '';

  FCriticalSection.Enter;
  try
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

function TWMIStore.TransmitCommonData(ADataBuf: AnsiString; ADataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  FReceivedBuffer := '';
  FReceivedData := '';

  FCriticalSection.Enter;
  try
    if SendCommonData(ADataBuf, ADataSize) = D_OK then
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

procedure TWMIStore.DataEvent;
var
  Len: Integer;
  P: Integer;
  R: TTypeConvInt;
begin
  inherited;
  Len := Length(FReceivedBuffer);
  if Len < 1 then exit;

  // TCP Connect Message
  if (FReceivedBuffer[1] = AnsiChar($FF)) and
     (FReceivedBuffer[2] = AnsiChar($FB)) and
     (FReceivedBuffer[3] = AnsiChar($18)) and
     (Pos('login:', FReceivedBuffer) > 0) then
  begin
    FReceivedData := '';
    FLastResult := D_OK;
    SetEvent(FSyncMsgEvent);
    FReceivedBuffer := '';
    exit;
  end;

  // User Check
  if (Pos(FUserID, FLastCommand) >= 4) and
     (Pos(FUserID, FReceivedBuffer) > 0) then
  begin
    if (Pos('password:', FReceivedBuffer) > 0) then
      FLastResult := D_OK
    else
    begin
      FLastCommand := Copy(FLastCommand, 4, Length(FLastCommand)); // FF FE 18 Á¦°Å
      P := Pos(FLastCommand, FReceivedBuffer);
      if (Length(FReceivedBuffer) <= Length(FLastCommand) + 2) then
        FLastResult := D_FALSE
      else
        FLastResult := StrToIntDef('$' + Copy(FReceivedBuffer, P + Length(FLastCommand), 8), D_FALSE);
    end;

    FReceivedData := FReceivedBuffer;
    SetEvent(FSyncMsgEvent);
    FReceivedBuffer := '';
  end
  // Password Check
  else if (Pos(FPassword, FLastCommand) > 0) and
          (Pos(FPassword, FReceivedBuffer) > 0) then
  begin
    if Pos('login:', FReceivedBuffer) > 0 then
    begin
      FLastResult := D_FALSE;
    end
    else
    begin
      P := Pos(FLastCommand, FReceivedBuffer);
      if (Length(FReceivedBuffer) <= Length(FLastCommand) + 2) then
        FLastResult := D_OK
      else
        FLastResult := StrToIntDef('$' + Copy(FReceivedBuffer, P + Length(FLastCommand), 8), D_FALSE);
    end;

    FReceivedData := FReceivedBuffer;
    SetEvent(FSyncMsgEvent);
    FReceivedBuffer := '';
  end
  else
  begin
    P := Pos(FLastCommand, FReceivedBuffer);
    if (P > 0) then
    begin
      if (FReceivedBuffer[P + Length(FLastCommand)] = #42) then
      begin
        FReceivedData := '';
        FLastResult := D_OK;
        SetEvent(FSyncMsgEvent);
        FReceivedBuffer := '';
      end
      else
      begin
        if ((Len - P - Length(FLastCommand)) >= 8) then // Error Code
        begin
          FLastResult := StrToIntDef('$' + Copy(FReceivedBuffer, P + Length(FLastCommand), 8), D_FALSE);
          SetEvent(FSyncMsgEvent);
          FReceivedBuffer := '';
        end;
      end;
    end
    else
    begin
      if ((Len - Length(FLastCommand)) >= 8) then // Error Code
      begin
        FLastResult := StrToIntDef('$' + Copy(FReceivedBuffer, 1, 8), D_FALSE);
      end
      else FLastResult := D_FALSE;
      SetEvent(FSyncMsgEvent);
      FReceivedBuffer := '';
    end;
  end;
end;

function TWMIStore.User(AID: String): Integer;
var
  Buffer: AnsiString;
begin
  FUserID := AnsiString(AID);

  Buffer := AnsiChar($FF) + AnsiChar($FE) + AnsiChar($18);
  Buffer := Buffer + AnsiString(AID);
//FF FE 18 79 74 6E 0D 0A

  Result := TransmitCommonData(Buffer, Length(Buffer));
end;

function TWMIStore.Password(APassword: String): Integer;
var
  Buffer: AnsiString;
begin
  FPassword := APassword;

  Buffer := AnsiString(APassword);
  Result := TransmitCommonData(Buffer, Length(Buffer));
end;

{ Y Commands }

function TWMIStore.Read(ASceneID: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := ASceneID;
  Result := TransmitCommand(Byte('Y'), Buffer, Length(Buffer));
end;

function TWMIStore.Erase: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := 'E';
  Result := TransmitCommand(Byte('Y'), Buffer, Length(Buffer));
end;

function TWMIStore.Dissolve: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := 'Dissolve';
  Result := TransmitCommand(Byte('Y'), Buffer, Length(Buffer));
end;

function TWMIStore.Slide: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := 'Slide';
  Result := TransmitCommand(Byte('Y'), Buffer, Length(Buffer));
end;

function TWMIStore.Venetian: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := 'Venetian';
  Result := TransmitCommand(Byte('Y'), Buffer, Length(Buffer));
end;

function TWMIStore.Take: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := 'TAKE';
  Result := TransmitCommand(Byte('Y'), Buffer, Length(Buffer));
end;

function TWMIStore.Play: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := 'PLAY';
  Result := TransmitCommand(Byte('Y'), Buffer, Length(Buffer));
end;

function TWMIStore.UserCommand(ACommand: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := ACommand;
  Result := TransmitCommand(Byte('Y'), Buffer, Length(Buffer));
end;

end.
