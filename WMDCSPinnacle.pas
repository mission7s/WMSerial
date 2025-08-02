unit WMDCSPinnacle;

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
  TWMDCSPinnacle = class(TWMSerial)
  private
    { Private declarations }
    FCriticalSection: TCriticalSection;
    FLastErrorCode: Integer;
    FReceivedData: String;

    function SendCommand(CMD1, CMD2: BYTE; DataBuf: String; DataSize: Integer): Integer;
    function TransmitCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;
    procedure DataAvailable(Sender: TObject);
  protected
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    property ReceivedData: String read FReceivedData;
  published
    { Published declarations }
  end;

implementation

{ TWMDCSPinnacle }

constructor TWMDCSPinnacle.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FCriticalSection := TCriticalSection.Create;
  FLastErrorCode := D_OK;
  if SyncMode then OnDataAvailable := DataAvailable;
end;

destructor TWMDCSPinnacle.Destroy;
begin
  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

function TWMDCSPinnacle.SendCommand(CMD1, CMD2: BYTE; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: String;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_ERROR;

  Buffer := #2 + Chr($02 + DataSize) + Chr(CMD1) + Chr(CMD2) + DataBuf;
  CheckSum := CMD1 + CMD2;
  for I := 1 to DataSize do
    CheckSum := CheckSum + Ord(DataBuf[I]);

  CheckSum := 0 - CheckSum;
  Buffer := Buffer + Chr(CheckSum);

  ErrCnt := 0;
  while ErrCnt < MAXRETRY do
  begin
    if SendData(Pointer(Buffer), DataSize + 5) = D_ERROR then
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

function TWMDCSPinnacle.TransmitCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_ERROR;

  FReceivedData := '';
  ResetEvent(FSyncMsgEvent);

  FCriticalSection.Enter;
  if SendCommand(CMD1, CMD2, DataBuf, DataSize) = D_OK then
  begin
    R := WaitForSingleObject(FSyncMsgEvent, FTimeOut);
    case R of
      WAIT_OBJECT_0:
        begin
          Result := FLastErrorCode;
        end;
     end;
  end;
  FCriticalSection.Leave;
end;

procedure TWMDCSPinnacle.DataAvailable(Sender: TObject);
var
  DataSize: Integer;
  Buffer: String;
begin
  DataSize := RxCount;
  if DataSize = 0 then exit;

  if ReadString(Buffer, DataSize) = D_ERROR then exit;

  case Buffer[1] of
    #5: // NAK
      begin
        if (Ord(Buffer[2]) and PINNACLE_NAK_UNDEFINED) > 0 then FLastErrorCode := D_ERROR_NAK_UNDEFINED
        else if (Ord(Buffer[2]) and PINNACLE_NAK_SYNTAX) > 0 then FLastErrorCode := D_ERROR_NAK_SYNTAX
        else if (Ord(Buffer[2]) and PINNACLE_NAK_CHECKSUM) > 0 then FLastErrorCode := D_ERROR_NAK_CHECKSUM
        else if (Ord(Buffer[2]) and PINNACLE_NAK_PARITY) > 0 then FLastErrorCode := D_ERROR_NAK_PARITY
        else if (Ord(Buffer[2]) and PINNACLE_NAK_OVERRUN) > 0 then FLastErrorCode := D_ERROR_NAK_OVERRUN
        else if (Ord(Buffer[2]) and PINNACLE_NAK_FRAMING) > 0 then FLastErrorCode := D_ERROR_NAK_FRAMING
        else if (Ord(Buffer[2]) and PINNACLE_NAK_TIMEOUT) > 0 then FLastErrorCode := D_ERROR_NAK_TIMEOUT
        else FLastErrorCode := D_ERROR_NAK_IGNORED;
      end;
    #4: // ACK
      begin
        FLastErrorCode := D_OK;
      end;
    #2:
      begin
        FReceivedData := System.Copy(Buffer, 3, DataSize - 1);
        FLastErrorCode := D_OK;
      end;
    else FLastErrorCode := D_ERROR_IGNORED;
  end;

  SetEvent(FSyncMsgEvent);
end;

end.
