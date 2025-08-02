unit WMClient;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  SyncObjs, WMSerial;

const
  // Nak Received, Error Bit
  CLIENT_NAK_UNDEFINED = $01;
  CLIENT_NAK_SYNTAX    = $02;
  CLIENT_NAK_CHECKSUM  = $04;
  CLIENT_NAK_PARITY    = $10;
  CLIENT_NAK_OVERRUN   = $20;
  CLIENT_NAK_FRAMING   = $40;
  CLIENT_NAK_TIMEOUT   = $80;

type
  TWMClient = class(TWMSerial)
  private
    { Private declarations }
    FCriticalSection: TCriticalSection;
    FClients: TList;
    FCaption: String;
    FDeviceID: Integer;

    procedure SetCaption(AValue: String);
    procedure SetDeviceID(AValue: Integer);

    function SendCommand(Cmd1, Cmd2, Cmd3: Byte; DataBuf: String; DataSize: Integer): Integer;
  protected
    procedure DataEvent; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    function CheckSum(AValue: String): Boolean;
    function TransmitCommand(Cmd1, Cmd2, Cmd3: Byte; DataBuf: String; DataSize: Integer): Integer;
    function TransmitResponse(Cmd1, Cmd2, Cmd3: Byte; DataBuf: String; DataSize: Integer): Integer;
    function TransmitAck(DataBuf: String): Integer;
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property DeviceID: Integer read FDeviceID write SetDeviceID;
  end;

implementation

uses RTLConsts;//, WDMain;

{ TWMClient }

constructor TWMClient.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FClients := TList.Create;

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;
//  if SyncMode then OnDataEvent := DataEvent;
end;

destructor TWMClient.Destroy;
var
  I: Integer;
begin
  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  if FClients <> nil then
  begin
    FClients.Free;
    FClients := nil;
  end;

  inherited Destroy;
end;

procedure TWMClient.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMClient.SetDeviceID(AValue: Integer);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Client ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

function TWMClient.CheckSum(AValue: String): Boolean;
var
  I, Len: Integer;
  CRC: Byte;
begin
  Result := False;

  Len := Length(AValue);
  CRC := 0;
  for I := 3 to Len - 1 do
    CRC := CRC + Ord(AValue[I]);

  Result := (CRC = Ord(AValue[Len]));
end;

function TWMClient.SendCommand(Cmd1, Cmd2, Cmd3: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: String;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  Buffer := #2 + Chr($04 + DataSize) + Chr(FDeviceID) + Chr(CMD1) + Chr(CMD2) + Chr(CMD3) + DataBuf;
  CheckSum := Ord(FDeviceID) + CMD1 + CMD2 + CMD3;
  for I := 1 to DataSize do
    CheckSum := CheckSum + Ord(DataBuf[I]);

  Buffer := Buffer + Chr(CheckSum);

  ErrCnt := 0;
  while ErrCnt < MAX_RETRY do
  begin
    if SendData(Pointer(Buffer), DataSize + 7) = D_FALSE then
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

function TWMClient.TransmitCommand(Cmd1, Cmd2, Cmd3: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  ResetEvent(FSyncMsgEvent);
  FReceivedBuffer := '';
  FReceivedData := '';

  FCriticalSection.Enter;
  if SendCommand(CMD1, CMD2, CMD3, DataBuf, DataSize) = D_OK then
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

function TWMClient.TransmitResponse(Cmd1, Cmd2, Cmd3: Byte; DataBuf: String; DataSize: Integer): Integer;
begin
  Result := D_FALSE;

  FCriticalSection.Enter;
  Result := SendCommand(CMD1, CMD2, CMD3, DataBuf, DataSize);
  FCriticalSection.Leave;
end;

function TWMClient.TransmitAck(DataBuf: String): Integer;
begin
  Result := D_FALSE;

  FCriticalSection.Enter;
  Result := SendString(Chr($04) + DataBuf);
  FCriticalSection.Leave;
end;

procedure TWMClient.DataEvent;
var
  ByteCount: Integer;
  ClientID: Integer;
  Cmd1, Cmd2, Cmd3: Byte;
begin
  inherited;
  if Length(FReceivedBuffer) < 1 then exit;
  // Command 전송 후 Ack/Nack 응답 처리
  case FReceivedBuffer[1] of
    #5: // NAK
      begin
        if Length(FReceivedBuffer) < 2 then exit;
        if (Ord(FReceivedBuffer[2]) and CLIENT_NAK_UNDEFINED) > 0 then FLastResult := E_NAK_UNDEFINED
        else if (Ord(FReceivedBuffer[2]) and CLIENT_NAK_SYNTAX) > 0 then FLastResult := E_NAK_SYNTAX
        else if (Ord(FReceivedBuffer[2]) and CLIENT_NAK_CHECKSUM) > 0 then FLastResult := E_NAK_CHECKSUM
        else if (Ord(FReceivedBuffer[2]) and CLIENT_NAK_PARITY) > 0 then FLastResult := E_NAK_PARITY
        else if (Ord(FReceivedBuffer[2]) and CLIENT_NAK_OVERRUN) > 0 then FLastResult := E_NAK_OVERRUN
        else if (Ord(FReceivedBuffer[2]) and CLIENT_NAK_FRAMING) > 0 then FLastResult := E_NAK_FRAMING
        else if (Ord(FReceivedBuffer[2]) and CLIENT_NAK_TIMEOUT) > 0 then FLastResult := E_NAK_TIMEOUT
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
            FLastResult := D_OK;

  //          ByteCount := Ord(FReceivedBuffer[2]);
{            ClientID  := Ord(FReceivedBuffer[3]);
            Cmd1      := Ord(FReceivedBuffer[4]);
            Cmd2      := Ord(FReceivedBuffer[5]);
            Cmd3      := Ord(FReceivedBuffer[6]); }

            FReceivedData := System.Copy(FReceivedBuffer, 3, ByteCount);

  {          case Cmd1 of
              $10:
                begin
                end;
            end; }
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

end.
