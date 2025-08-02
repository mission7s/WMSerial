unit WMDCCTools;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  SyncObjs, WMSerial, WMClient;

const
  // Error Code
  E_DEVICE_NOT_ALLOCATED      = Longint($80001001);
  E_DEVICE_ALLREADY_ALLOCATED = Longint($80001002);
  E_DEVICE_ANOTHER_ALLOCATED  = Longint($80001003);
  E_DEVICE_UNDEFINED          = Longint($80001FFF);

  E_SYNC_TIMEOUT              = Longint($80002001);
  E_SYNC_NO_DEVICE            = Longint($80002002);

  E_IGNORED                   = Longint($8000FFFF);

type
  TWMDCCClient = class;

  TWMDCCSerial = class(TWMSerial)
  private
    { Private declarations }
    FCriticalSection: TCriticalSection;
    FClients: TList;
    FCaption: String;
    FClientID: Integer;
    FSyncCommandEvent: THandle;

    procedure SetCaption(AValue: String);
    procedure SetClientID(AValue: Integer);

    function GetClient(AIndex: Integer): TWMDCCClient;
    function FindClient(const ADeviceID: Word): TWMDCCClient;

    function SendCommand(CMD1, CMD2, CMD3: BYTE; DataBuf: String; DataSize: Integer): Integer;

    procedure ConstructClient(AClient: TWMDCCClient);
  protected
    procedure DataEvent; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    function CheckSum(AValue: String): Boolean;
    function TransmitCommand(CMD1, CMD2, CMD3: Byte; DataBuf: String; DataSize: Integer): Integer;

    // System Access (0X00)
    // System Command (0X00.00)
    function SyncCommand: Integer; // 0X00.00.01
    function SyncSleep(DeviceID: Integer; SleepTime: DWORD): Integer; // 0X00.00.02

    // Channel Command (0X00.10)
    function ChannelQuery(var DeviceIDs: array of Integer): Integer; // 0X00.10.01
    function ChannelAllocate(DeviceID: Integer): Integer; // 0X00.10.02
    function ChannelFree(DeviceID: Integer): Integer; // 0X00.10.03

    // Time Code Event
    function GetTimeCodeChanged(DeviceID: Integer): Integer; // 0X00.60.01
    // Status Event
    function GetStatusChanged(DeviceID: Integer): Integer; // 0X00.60.02

    property Clients[Index: Integer]: TWMDCCClient read GetClient;
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property ClientID: Integer read FClientID write SetClientID;
  end;

  TOnDCCEvent = procedure(Sender: TComponent; ACmd1, ACmd2, ACmd3: Byte; ABuffer: String) of object;

  TWMDCCClient = class(TComponent)
  private
    { Private declarations }
    FDCCSerial: TWMDCCSerial;
    FCaption: String;
    FOnDCCEvent: TOnDCCEvent;

    procedure SetDCCSerial(AValue: TWMDCCSerial);
    procedure SetCaption(AValue: String);
    procedure SetDeviceID(AValue: Word);
  protected
    FDeviceID: Word;
    FAllocated: Boolean;
    FLastResult: Integer;
    FLastErrorCode: Integer;

    procedure GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: String); virtual;

    property DCCSerial: TWMDCCSerial read FDCCSerial write SetDCCSerial;
    property DeviceID: Word read FDeviceID write SetDeviceID;
    property LastResult: Integer read FLastResult;
    property LastErrorCode: Integer read FLastErrorCode;

    property OnDCCEvent: TOnDCCEvent read FOnDCCEvent write FOnDCCEvent;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property Allocated: Boolean read FAllocated;
  end;

implementation

uses RTLConsts;

{ TWMDCCSerial }

constructor TWMDCCSerial.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FClients := TList.Create;
  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;

  FSyncCommandEvent := CreateEvent(nil, True, False, nil);
//  if SyncMode then OnDataEvent := DataEvent;
end;

destructor TWMDCCSerial.Destroy;
var
  I: Integer;
begin
  if FSyncCommandEvent > 0 then
  begin
    try
      CloseHandle(FSyncCommandEvent);
      FSyncCommandEvent := 0;
    except
      OutputDebugString(PAnsiChar('SyncCommandEvent Handle Close Fail' + IntToStr(FSyncCommandEvent)));
    end;
  end;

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

procedure TWMDCCSerial.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMDCCSerial.SetClientID(AValue: Integer);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Client ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FClientID then FClientID := AValue;
end;

function TWMDCCSerial.GetClient(AIndex: Integer): TWMDCCClient;
begin
  if FClients = nil then TList.Error(@SListIndexError, AIndex);
  Result := FClients[AIndex];
end;

function TWMDCCSerial.FindClient(const ADeviceID: Word): TWMDCCClient;
var
  I: Integer;
begin
  if (ADeviceID in [0..255]) and (FClients <> nil) then
    for I := 0 to FClients.Count - 1 do
    begin
      Result := FClients[I];
      if Result.DeviceID = ADeviceID then exit;
    end;
  Result := nil;
end;

procedure TWMDCCSerial.ConstructClient(AClient: TWMDCCClient);
var
  I: Integer;
begin
  if AClient = nil then exit;

  for I := 0 to FClients.Count - 1 do
    if FClients[I] = AClient then exit;

  FClients.Add(AClient);
end;

function TWMDCCSerial.CheckSum(AValue: String): Boolean;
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

function TWMDCCSerial.SendCommand(CMD1, CMD2, CMD3: BYTE; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: String;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

//  ShowMessage('Start');
  Buffer := #2 + Chr($04 + DataSize) + Chr(FClientID) + Chr(CMD1) + Chr(CMD2) + Chr(CMD3) + DataBuf;
  CheckSum := Ord(FClientID) + CMD1 + CMD2 + CMD3;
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
//  ShowMessage('End');
end;

function TWMDCCSerial.TransmitCommand(CMD1, CMD2, CMD3: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  if (Cmd1 = $00) and (Cmd2 = $00) and (Cmd3 = $01) then ResetEvent(FSyncCommandEvent)
  else ResetEvent(FSyncMsgEvent);
  FReceivedBuffer := '';
  FReceivedData := '';

  FCriticalSection.Enter;
  if SendCommand(CMD1, CMD2, CMD3, DataBuf, DataSize) = D_OK then
  begin
    if (Cmd1 = $00) and (Cmd2 = $00) and (Cmd3 = $01) then
    begin
//      R := WaitForResult(1, [FSyncCommandEvent], False, FTimeOut, QS_PAINT or QS_SENDMESSAGE);
      R := WaitForSingleObject(FSyncCommandEvent, FTimeOut)
    end
    else
    begin
//      R := WaitForResult(1, [FSyncMsgEvent], False, FTimeOut, QS_PAINT or QS_SENDMESSAGE);
      R := WaitForSingleObject(FSyncMsgEvent, FTimeOut);
    end;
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

procedure TWMDCCSerial.DataEvent;
label
  ReCall;
var
  ByteCount: Integer;
  Cmd1, Cmd2, Cmd3: Byte;
  ClientID: Integer;

  DeviceID: Integer;
  DCCClient: TWMDCCClient;
  Success: Boolean;
  ErrorCode: Integer;
begin
  inherited;

{  ReCall:

  case FReceivedBuffer[1] of
    #5: // NAK
      begin
        if (Ord(FReceivedBuffer[2]) and CLIENT_NAK_UNDEFINED) > 0 then FLastResult := E_NAK_UNDEFINED
        else if (Ord(FReceivedBuffer[2]) and CLIENT_NAK_SYNTAX) > 0 then FLastResult := E_NAK_SYNTAX
        else if (Ord(FReceivedBuffer[2]) and CLIENT_NAK_CHECKSUM) > 0 then FLastResult := E_NAK_CHECKSUM
        else if (Ord(FReceivedBuffer[2]) and CLIENT_NAK_PARITY) > 0 then FLastResult := E_NAK_PARITY
        else if (Ord(FReceivedBuffer[2]) and CLIENT_NAK_OVERRUN) > 0 then FLastResult := E_NAK_OVERRUN
        else if (Ord(FReceivedBuffer[2]) and CLIENT_NAK_FRAMING) > 0 then FLastResult := E_NAK_FRAMING
        else if (Ord(FReceivedBuffer[2]) and CLIENT_NAK_TIMEOUT) > 0 then FLastResult := E_NAK_TIMEOUT
        else FLastResult := E_NAK_IGNORED;
        SetEvent(FSyncMsgEvent);
//        FReceivedBuffer := '';
        FReceivedBuffer := Copy(FReceivedBuffer, 3, Length(FReceivedBuffer));
      end;
    #4: // ACK
      begin
        FLastResult := PCharToInt(@FReceivedBuffer[2]);
        SetEvent(FSyncMsgEvent);
//        FReceivedBuffer := '';
        FReceivedBuffer := Copy(FReceivedBuffer, 6, Length(FReceivedBuffer));
      end;
    #2:
      begin
        ByteCount := Ord(FReceivedBuffer[2]);

        if CheckSum(Copy(FReceivedBuffer, 1, ByteCount + 3)) then
        begin
          FLastResult := D_OK;

//          ByteCount := Ord(FReceivedBuffer[2]);
          ClientID  := Ord(FReceivedBuffer[3]);
          Cmd1      := Ord(FReceivedBuffer[4]);
          Cmd2      := Ord(FReceivedBuffer[5]);
          Cmd3      := Ord(FReceivedBuffer[6]);
          FReceivedData := System.Copy(FReceivedBuffer, 3, ByteCount);

          // Sync Command
          if (Cmd1 = $00) and (Cmd2 = $00) and (Cmd3 = $01) then
          begin
            FLastResult := Ord(FReceivedBuffer[7]);
            if FLastResult <> D_OK then FLastResult := PCharToInt(@FReceivedBuffer[8]);
            SetEvent(FSyncCommandEvent);
            FReceivedBuffer := Copy(FReceivedBuffer, ByteCount + 4, Length(FReceivedBuffer));
          end
          else
          begin
            case Cmd1 of
              $00:  // System Command
                case Cmd2 of
                  $10:  // Channel Command
                    case Cmd3 of
                      $02, $03:
                      begin
                        FLastResult := Ord(FReceivedBuffer[7]);
                        if FLastResult <> D_OK then FLastResult := PCharToInt(@FReceivedBuffer[8]);
            SetEvent(FSyncMsgEvent);
                        FReceivedBuffer := Copy(FReceivedBuffer, ByteCount + 4, Length(FReceivedBuffer));
                      end;
                    end;
                  $60:  // VCR Event
                  begin
                    FReceivedData := System.Copy(FReceivedBuffer, 3, ByteCount);

                    DeviceID  := Ord(FReceivedBuffer[7]);

                    DCCClient := FindClient(DeviceID);
                    if DCCClient <> nil then
                    begin
                      DCCClient.GenerateEvent(Cmd1, Cmd2, Cmd3, System.Copy(FReceivedBuffer, 8, ByteCount - 5));
                    end;
//                    SendString(FReceivedBuffer);
                    FReceivedBuffer := Copy(FReceivedBuffer, ByteCount + 4, Length(FReceivedBuffer));
                  end;
                end;

              $10, $30, $60:
                begin
                  FReceivedData := System.Copy(FReceivedBuffer, 3, ByteCount);

                  DeviceID  := Ord(FReceivedBuffer[7]);

                  DCCClient := FindClient(DeviceID);
                  if DCCClient <> nil then
                  begin
                    DCCClient.GenerateEvent(Cmd1, Cmd2, Cmd3, System.Copy(FReceivedBuffer, 8, ByteCount - 5));
                  end;
            SetEvent(FSyncMsgEvent);
                  FReceivedBuffer := Copy(FReceivedBuffer, ByteCount + 4, Length(FReceivedBuffer));
                end;
            end;
          end;
//          FReceivedBuffer := '';
        end
        else exit;
      end;
    else
    begin
      FLastResult := D_FALSE;
      SetEvent(FSyncMsgEvent);
      FReceivedBuffer := '';
    end;
  end;
  if FReceivedBuffer <> '' then goto ReCall;

//  ShowMessage(IntToStr(Length(FReceivedBuffer))); }

  case FReceivedBuffer[1] of
    #5: // NAK
      begin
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
//        ShowMessage('1');
        FLastResult := PCharToInt(@FReceivedBuffer[2]);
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
            FLastResult := D_OK;

  //          ByteCount := Ord(FReceivedBuffer[2]);
            ClientID  := Ord(FReceivedBuffer[3]);
            Cmd1      := Ord(FReceivedBuffer[4]);
            Cmd2      := Ord(FReceivedBuffer[5]);
            Cmd3      := Ord(FReceivedBuffer[6]);
            FReceivedData := System.Copy(FReceivedBuffer, 3, ByteCount);

            // Sync Command
            if (Cmd1 = $00) and (Cmd2 = $00) and (Cmd3 = $01) then
            begin
              FLastResult := Ord(FReceivedBuffer[7]);
              if FLastResult <> D_OK then FLastResult := PCharToInt(@FReceivedBuffer[8]);
              SetEvent(FSyncCommandEvent);
            end
            // Sync Sleep
            else if (Cmd1 = $00) and (Cmd2 = $00) and (Cmd3 = $02) then
            begin
              FLastResult := Ord(FReceivedBuffer[7]);
              if FLastResult <> D_OK then FLastResult := PCharToInt(@FReceivedBuffer[8]);
              SetEvent(FSyncMsgEvent);
            end
            else
            begin
              case Cmd1 of
                $00:  // System Command
                  case Cmd2 of
                    $10:  // Channel Command
                      case Cmd3 of
                        $02, $03:
                        begin
                          FLastResult := Ord(FReceivedBuffer[7]);
                          if FLastResult <> D_OK then FLastResult := PCharToInt(@FReceivedBuffer[8]);
                        end;
                      end;
                    $30, $60, $90:  // Event
                    begin
                      FReceivedData := System.Copy(FReceivedBuffer, 3, ByteCount);

                      DeviceID  := Ord(FReceivedBuffer[7]);

                      DCCClient := FindClient(DeviceID);
                      if DCCClient <> nil then
                      begin
                        DCCClient.GenerateEvent(Cmd1, Cmd2, Cmd3, System.Copy(FReceivedBuffer, 8, ByteCount - 5));
                      end;
  //                    SendString(FReceivedBuffer);
                    end;
                  end;

                $10, $30, $60, $90:
                  begin
                    FReceivedData := System.Copy(FReceivedBuffer, 3, ByteCount);

                    DeviceID  := Ord(FReceivedBuffer[7]);

                    DCCClient := FindClient(DeviceID);
                    if DCCClient <> nil then
                    begin
                      DCCClient.GenerateEvent(Cmd1, Cmd2, Cmd3, System.Copy(FReceivedBuffer, 8, ByteCount - 5));
                    end;
                  end;
              end;
              SetEvent(FSyncMsgEvent);
            end;
          end
          else FLastResult := D_FALSE;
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

function TWMDCCSerial.SyncCommand: Integer;
begin
  Result := TransmitCommand($00, $00, $01, '', 0);
{  if Result = E_SYNC_TIMEOUT then ShowMessage('E_SYNC_TIMEOUT');
  ShowMessage(Format('%x', [Result])); }
end;

function TWMDCCSerial.SyncSleep(DeviceID: Integer; SleepTime: DWORD): Integer; // 0X00.00.02
var
  Buffer: String;
begin
  Buffer := Chr(DeviceID) + IntToPChar(SleepTime);
  Result := TransmitCommand($00, $00, $02, Buffer, Length(Buffer));
end;

function TWMDCCSerial.ChannelQuery(var DeviceIDs: array of Integer): Integer;
var
  I: Integer;
  IDs: String;
  DCCClient: TWMDCCClient;
begin
  for I := Low(DeviceIDs) to High(DeviceIDs) do DeviceIDs[I] := 0;

  Result := TransmitCommand($00, $10, $01, '', 0);
  if Result = D_OK then
  begin
    IDs := Copy(FReceivedData, 5, Length(FReceivedData));
    for I := 1 to Length(IDs) do
      if High(DeviceIDs) > I then
      begin
        DeviceIDs[I - 1] := Ord(IDs[I]);
        DCCClient := FindClient(Ord(IDs[I]));
        if DCCClient <> nil then DCCClient.FAllocated := True;
      end;
  end;
end;

function TWMDCCSerial.ChannelAllocate(DeviceID: Integer): Integer;
var
  Buffer: String;
  DCCClient: TWMDCCClient;
begin
  Buffer := Chr(DeviceID);
  Result := TransmitCommand($00, $10, $02, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    DCCClient := FindClient(DeviceID);
    if DCCClient <> nil then DCCClient.FAllocated := True;
  end;
end;

function TWMDCCSerial.ChannelFree(DeviceID: Integer): Integer;
var
  Buffer: String;
  DCCClient: TWMDCCClient;
begin
  Buffer := Chr(DeviceID);
  Result := TransmitCommand($00, $10, $03, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    DCCClient := FindClient(DeviceID);
    if DCCClient <> nil then
    begin
      DCCClient.FAllocated := False;
    end;
  end;
end;

function TWMDCCSerial.GetTimeCodeChanged(DeviceID: Integer): Integer; // 0X00.60.01
var
  Buffer: String;
  DCCClient: TWMDCCClient;
begin
  Buffer := Chr(DeviceID);
  Result := TransmitCommand($00, $60, $01, Buffer, Length(Buffer));
end;

function TWMDCCSerial.GetStatusChanged(DeviceID: Integer): Integer; // 0X00.60.02
var
  Buffer: String;
  DCCClient: TWMDCCClient;
begin
  Buffer := Chr(DeviceID);
  Result := TransmitCommand($00, $60, $02, Buffer, Length(Buffer));
end;

{ TWMDCCClient }

constructor TWMDCCClient.Create(AOwner: TComponent);
begin
  FAllocated := False;
  FLastResult := D_OK;
  inherited Create(AOwner);
end;

destructor TWMDCCClient.Destroy;
begin
  inherited Destroy;
end;

procedure TWMDCCClient.SetDCCSerial(AValue: TWMDCCSerial);
begin
  if AValue <> FDCCSerial then
  begin
    if AValue <> nil then AValue.ConstructClient(Self)
    else if FDCCSerial <> nil then FDCCSerial.ConstructClient(Self);

    FDCCSerial := AValue;
  end;
end;

procedure TWMDCCClient.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMDCCClient.SetDeviceID(AValue: Word);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

procedure TWMDCCClient.GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: String);
begin
  if Assigned(FOnDCCEvent) then FOnDCCEvent(Self, ACmd1, ACmd2, ACmd3, ABuffer);
end;

end.
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        