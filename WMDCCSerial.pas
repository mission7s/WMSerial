unit WMDCCSerial;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  SyncObjs, WMSerial, WMDCCClient;

const
  // Nak Received, Error Bit
  DCS_NAK_UNDEFINED = $01;
  DCS_NAK_SYNTAX    = $02;
  DCS_NAK_CHECKSUM  = $04;
  DCS_NAK_PARITY    = $10;
  DCS_NAK_OVERRUN   = $20;
  DCS_NAK_FRAMING   = $40;
  DCS_NAK_TIMEOUT   = $80;

type
  TClientItem = record
    DeviceID: Integer;
    Client: TWMDCCClient;
  end;
  PClientItem = ^TClientItem;

  TWMDCCSerial = class(TWMSerial)
  private
    { Private declarations }
    FCriticalSection: TCriticalSection;
    FLastResult: Integer;
    FReceivedData: String;
    FClientList: TList;

    function SendCommand(CMD1, CMD2, CMD3: BYTE; DataBuf: String; DataSize: Integer): Integer;

    procedure DataAvailable(Sender: TObject);
  protected
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    function TransmitCommand(CMD1, CMD2, CMD3: Byte; DataBuf: String; DataSize: Integer): Integer;

    property LastResult: Integer read FLastResult;
    property ReceivedData: String read FReceivedData;
  published
    { Published declarations }
  end;

implementation

{ TWMDCCSerial }

constructor TWMDCCSerial.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FClientList := TList.Create;

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;
  if SyncMode then OnDataAvailable := DataAvailable;
end;

destructor TWMDCCSerial.Destroy;
var
  I: Integer;
begin
  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  if FClientList <> nil then
  begin
    for I := FClientList.Count - 1 to 0 do
      Dispose(PClientItem(FClientList[I]));

    FClientList.Free;
    FClientList := nil;
  end;

  inherited Destroy;
end;

function TWMDCCSerial.SendCommand(CMD1, CMD2, CMD3: BYTE; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: String;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_ERROR;

  Buffer := #2 + Chr($03 + DataSize) + Chr(CMD1) + Chr(CMD2) + Chr(CMD3) + DataBuf;
  CheckSum := CMD1 + CMD2 + CMD3;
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

function TWMDCCSerial.TransmitCommand(CMD1, CMD2, CMD3: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_ERROR;

  FReceivedData := '';
  ResetEvent(FSyncMsgEvent);

  FCriticalSection.Enter;
  if SendCommand(CMD1, CMD2, CMD3, DataBuf, DataSize) = D_OK then
  begin
    R := WaitForSingleObject(FSyncMsgEvent, FTimeOut);
    case R of
      WAIT_OBJECT_0:
        begin
          Result := FLastResult;
        end;
     end;
  end;
  FCriticalSection.Leave;
end;

procedure TWMDCCSerial.DataAvailable(Sender: TObject);
var
  DataSize: Integer;
  Buffer: String;

  DeviceID: Integer;
begin
  DataSize := RxCount;
  if DataSize = 0 then exit;

  if ReadString(Buffer, DataSize) = D_ERROR then exit;

  case Buffer[1] of
    #5: // NAK
      begin
        if (Ord(Buffer[2]) and DCS_NAK_UNDEFINED) > 0 then FLastResult := D_ERROR_NAK_UNDEFINED
        else if (Ord(Buffer[2]) and DCS_NAK_SYNTAX) > 0 then FLastResult := D_ERROR_NAK_SYNTAX
        else if (Ord(Buffer[2]) and DCS_NAK_CHECKSUM) > 0 then FLastResult := D_ERROR_NAK_CHECKSUM
        else if (Ord(Buffer[2]) and DCS_NAK_PARITY) > 0 then FLastResult := D_ERROR_NAK_PARITY
        else if (Ord(Buffer[2]) and DCS_NAK_OVERRUN) > 0 then FLastResult := D_ERROR_NAK_OVERRUN
        else if (Ord(Buffer[2]) and DCS_NAK_FRAMING) > 0 then FLastResult := D_ERROR_NAK_FRAMING
        else if (Ord(Buffer[2]) and DCS_NAK_TIMEOUT) > 0 then FLastResult := D_ERROR_NAK_TIMEOUT
        else FLastResult := D_ERROR_NAK_IGNORED;
      end;
    #4: // ACK
      begin
        FLastResult := D_OK;
      end;
    #2:
      begin
        DeviceID := PCharToInt(System.Copy(Buffer, 4, 1));
        
        FReceivedData := System.Copy(Buffer, 4, DataSize - 1);
        FLastResult := D_OK;
      end;
    else FLastResult := D_ERROR_IGNORED;
  end;

  SetEvent(FSyncMsgEvent);
end;

end.
