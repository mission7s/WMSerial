unit WMNewsScroll;

interface

uses
  Forms, Windows, Messages, SysUtils, Classes, WMSerial, SyncObjs, Dialogs;

const
  // Nak Received, Error Bit
  NEWSSCROLL_NAK_UNDEFINED = $01;
  NEWSSCROLL_NAK_SYNTAX    = $02;
  NEWSSCROLL_NAK_CHECKSUM  = $04;
  NEWSSCROLL_NAK_PARITY    = $10;
  NEWSSCROLL_NAK_OVERRUN   = $20;
  NEWSSCROLL_NAK_FRAMING   = $40;
  NEWSSCROLL_NAK_TIMEOUT   = $80;

type
  TLocType = (ltBottom, ltTop);
  TScrollMode = (smCount, smTime);

  TPortStatus = record
    Play: Boolean;
    Scroll: Boolean;
    Logo: Boolean;
    Clock: Boolean;
    ScrollLoc: TLocType;
    ScrollMoveEnabled: Boolean;
    AutoScroll: Boolean;
    Box: Boolean;
    BoxLoc: TLocType;
    ScrollSpeed: Byte;
    AutoScrollMode: TScrollMode;
    AutoScrollMin: Word;
    AutoScrollCount: Word;
    AutoScrollTerm: Word;
  end;

  TWMNewsScroll = class(TWMSerial)
  private
    FCaption: String;
    FDeviceID: Word;
    FCriticalSection: TCriticalSection;

    procedure SetCaption(AValue: String);
    procedure SetDeviceID(AValue: Word);

    function SendCommand(Cmd: Byte; DataBuf: String; DataSize: Integer): Integer;
  protected
    { Protected declarations }
    procedure DataEvent; override;
  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    function CheckSum(AValue: String): Boolean;
    function TransmitCommand(Cmd: Byte; DataBuf: String; DataSize: Integer): Integer;
    function TransmitResponse(Cmd: Byte; DataBuf: String; DataSize: Integer): Integer;

    // 접속관련
    function ConnectNewsScroll: Integer;                            // 0X04, 01
    function DisconnectNewsScroll: Integer;                         // 0X04, 00
    function GetPortStatus(var PortStatus: TPortStatus): Integer;   // 0X04, 01

    // 템플릿 데이터 관련
    function SetTempleteName(TempleteName: String): Integer;        // 0X20
    function SetTempleteData(TempleteData: String): Integer;        // 0X21
    function SetPage(PageNumber: Integer): Integer;                 // 0X22
    function OpenTemplete: Integer;                                 // 0X23, 01
    function CloseTemplete: Integer;                                // 0X23, 00
    function ContinueTempleteData(TempleteData: String): Integer;   // 0X24
    function FinishTempleteData(TempleteData: String): Integer;     // 0X25

    // 송출 제어 관련
    function PlayScroll(Scroll, Logo, Clock: Boolean): Integer;     // 0X05, 01
    function StopScroll(Scroll, Logo, Clock: Boolean): Integer;     // 0X05, 00
    function PlayCut: Integer;                                      // 0X10, 01
    function StopCut: Integer;                                      // 0X10, 00
    function PlayCutAll: Integer;                                   // 0X12, 01
    function SetScroll(Value: Boolean): Integer;                    // 0X06
    function SetLogo(Value: Boolean): Integer;                      // 0X07
    function SetColck(Value: Boolean): Integer;                     // 0X08
    function SetScrollLocType(LocType: TLocType; var ScrollMoveEnabled: Boolean): Integer; // 0X09
    function SetAutoScroll(Value: Boolean): Integer;                // 0X0A
    function SetAutoScrollMode(ScrollMode: TScrollMode; Minute, Count, Term: Word): Integer; // 0X0B
    function SetBox(Value: Boolean): Integer;                       // 0X0C
    function SetBoxLocType(LocType: TLocType): Integer;             // 0X0D
    function SetScrollSpeed(Speed: Byte): Integer;                  // 0X0E
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property DeviceID: Word read FDeviceID write SetDeviceID;
  end;

implementation

{ TWMNewsScroll }

constructor TWMNewsScroll.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;
//  if SyncMode then OnDataEvent := DataEvent;
end;

destructor TWMNewsScroll.Destroy;
begin
  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

procedure TWMNewsScroll.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMNewsScroll.SetDeviceID(AValue: Word);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

function TWMNewsScroll.CheckSum(AValue: String): Boolean;
var
  I, Len: Integer;
  CRC: Byte;
begin
  Result := False;

  Len := Length(AValue);
  CRC := 0;
  for I := 4 to Len - 1 do
    CRC := CRC + Ord(AValue[I]);
//  CRC := not (CRC) + 1;

  Result := (CRC = Ord(AValue[Len]));
end;

procedure TWMNewsScroll.DataEvent;
var
  ByteCount: Integer;
begin
  inherited;

  case FReceivedBuffer[1] of
    #5: // NAK
      begin
        if (Ord(FReceivedBuffer[2]) and NEWSSCROLL_NAK_UNDEFINED) > 0 then FLastResult := E_NAK_UNDEFINED
        else if (Ord(FReceivedBuffer[2]) and NEWSSCROLL_NAK_SYNTAX) > 0 then FLastResult := E_NAK_SYNTAX
        else if (Ord(FReceivedBuffer[2]) and NEWSSCROLL_NAK_CHECKSUM) > 0 then FLastResult := E_NAK_CHECKSUM
        else if (Ord(FReceivedBuffer[2]) and NEWSSCROLL_NAK_PARITY) > 0 then FLastResult := E_NAK_PARITY
        else if (Ord(FReceivedBuffer[2]) and NEWSSCROLL_NAK_OVERRUN) > 0 then FLastResult := E_NAK_OVERRUN
        else if (Ord(FReceivedBuffer[2]) and NEWSSCROLL_NAK_FRAMING) > 0 then FLastResult := E_NAK_FRAMING
        else if (Ord(FReceivedBuffer[2]) and NEWSSCROLL_NAK_TIMEOUT) > 0 then FLastResult := E_NAK_TIMEOUT
        else FLastResult := E_NAK_IGNORED;
        SetEvent(FSyncMsgEvent);
        FReceivedBuffer := '';
      end;
    #4: // ACK
      begin
//        FLastResult := D_OK;
        FLastResult := Ord(FReceivedBuffer[2]);
        SetEvent(FSyncMsgEvent);
        FReceivedBuffer := '';
      end;
    #2:
      begin
        ByteCount := PCharToWordR(@FReceivedBuffer[2]);
        if Length(FReceivedBuffer) = ByteCount + 4 then
        begin
          if CheckSum(FReceivedBuffer) then
          begin
  //          ByteCount := Ord(FReceivedBuffer[2]);

//            SetLength(FReceivedData, ByteCount);
//            CopyMemory(PChar(FReceivedData), @FReceivedBuffer[3], ByteCount);

            FReceivedData := System.Copy(FReceivedBuffer, 4, ByteCount);
            FLastResult := D_OK;
          end
          else FLastResult := E_NAK_CHECKSUM;
          SetEvent(FSyncMsgEvent);
          FReceivedBuffer := '';
        end
        else if (ByteCount <= 0) or (Length(FReceivedBuffer) > ByteCount + 4) then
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

function TWMNewsScroll.SendCommand(Cmd: BYTE; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: String;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  Buffer := #2 + WordToPCharR(1 + DataSize) + Chr(CMD) + DataBuf;
  CheckSum := CMD;
  for I := 1 to DataSize do
    CheckSum := CheckSum + Ord(DataBuf[I]);

//  CheckSum := 0 - CheckSum;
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

function TWMNewsScroll.TransmitCommand(Cmd: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;
  ResetEvent(FSyncMsgEvent);
  FReceivedBuffer := '';
  FReceivedData := '';

  FCriticalSection.Enter;
  if SendCommand(CMD, DataBuf, DataSize) = D_OK then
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

function TWMNewsScroll.TransmitResponse(Cmd: Byte; DataBuf: String; DataSize: Integer): Integer;
begin
  Result := D_FALSE;

  FCriticalSection.Enter;
  Result := SendCommand(Cmd, DataBuf, DataSize);
  FCriticalSection.Leave;
end;

{ 접속관련 }

function TWMNewsScroll.ConnectNewsScroll: Integer;
var
  Buffer: String;
begin
  Buffer := Chr($01);
  Result := TransmitCommand($04, Buffer, Length(Buffer));
end;

function TWMNewsScroll.DisconnectNewsScroll: Integer;
var
  Buffer: String;
begin
  Buffer := Chr($00);
  Result := TransmitCommand($04, Buffer, Length(Buffer));
end;

function TWMNewsScroll.GetPortStatus(var PortStatus: TPortStatus): Integer;
var
  Buffer: String;
begin
  Result := D_FALSE;
  ZeroMemory(@PortStatus, SizeOf(TPortStatus));

  Buffer := Chr($01);
  Result := TransmitCommand($04, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    PortStatus.Play   := (Ord(FReceivedData[2]) and $01) > 0;
    PortStatus.Scroll := (Ord(FReceivedData[3]) and $01) > 0;
    PortStatus.Logo   := (Ord(FReceivedData[4]) and $01) > 0;
    PortStatus.Clock  := (Ord(FReceivedData[5]) and $01) > 0;

    case Ord(FReceivedData[6]) of
      $00: PortStatus.ScrollLoc := ltBottom;
      $01: PortStatus.ScrollLoc := ltTop;
      else PortStatus.ScrollLoc := ltBottom;
    end;

    PortStatus.ScrollMoveEnabled  := (Ord(FReceivedData[7]) and $01) > 0;
    PortStatus.AutoScroll         := (Ord(FReceivedData[8]) and $01) > 0;
    PortStatus.Box                := (Ord(FReceivedData[9]) and $01) > 0;

    case Ord(FReceivedData[10]) of
      $00: PortStatus.BoxLoc := ltBottom;
      $01: PortStatus.BoxLoc := ltTop;
      else PortStatus.BoxLoc := ltBottom;
    end;

    PortStatus.ScrollSpeed := Byte(FReceivedData[11]);

    case Ord(FReceivedData[12]) of
      $00: PortStatus.AutoScrollMode := smCount;
      $01: PortStatus.AutoScrollMode := smTime;
      else PortStatus.AutoScrollMode := smCount;
    end;

    PortStatus.AutoScrollMin    := PCharToWordR(@FReceivedData[13]);
    PortStatus.AutoScrollCount  := PCharToWordR(@FReceivedData[15]);
    PortStatus.AutoScrollTerm   := PCharToWordR(@FReceivedData[17]);
  end;
end;

{ 템플릿 데이터 관련 }

function TWMNewsScroll.SetTempleteName(TempleteName: String): Integer;
var
  Buffer: String;
begin
  Buffer := TempleteName;
  Result := TransmitCommand($20, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetTempleteData(TempleteData: String): Integer;
var
  Buffer: String;
begin
  Buffer := TempleteData;
  Result := TransmitCommand($21, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetPage(PageNumber: Integer): Integer;
var
  Buffer: String;
begin
  // Page Number range of 0..127
  Buffer := Chr(PageNumber + 128);
  Result := TransmitCommand($22, Buffer, Length(Buffer));
end;

function TWMNewsScroll.OpenTemplete: Integer;
var
  Buffer: String;
begin
  Buffer := Chr($01);
  Result := TransmitCommand($23, Buffer, Length(Buffer));
end;

function TWMNewsScroll.CloseTemplete: Integer;
var
  Buffer: String;
begin
  Buffer := Chr($00);
  Result := TransmitCommand($23, Buffer, Length(Buffer));
end;

function TWMNewsScroll.ContinueTempleteData(TempleteData: String): Integer;
var
  Buffer: String;
begin
  Buffer := TempleteData;
  Result := TransmitCommand($24, Buffer, Length(Buffer));
end;

function TWMNewsScroll.FinishTempleteData(TempleteData: String): Integer;
var
  Buffer: String;
begin
  Buffer := TempleteData;
  Result := TransmitCommand($25, Buffer, Length(Buffer));
end;

{ 송출 제어 관련 }

function TWMNewsScroll.PlayScroll(Scroll, Logo, Clock: Boolean): Integer;
var
  Buffer: String;
begin
  Buffer := Chr($01);

  if Scroll then Buffer := Buffer + Chr($01)
  else Buffer := Buffer + Chr($00);
  if Logo then Buffer := Buffer + Chr($01)
  else Buffer := Buffer + Chr($00);
  if Clock then Buffer := Buffer + Chr($01)
  else Buffer := Buffer + Chr($00);

  Result := TransmitCommand($05, Buffer, Length(Buffer));
end;

function TWMNewsScroll.StopScroll(Scroll, Logo, Clock: Boolean): Integer;
var
  Buffer: String;
begin
  Buffer := Chr($00);

  if Scroll then Buffer := Buffer + Chr($01)
  else Buffer := Buffer + Chr($00);
  if Logo then Buffer := Buffer + Chr($01)
  else Buffer := Buffer + Chr($00);
  if Clock then Buffer := Buffer + Chr($01)
  else Buffer := Buffer + Chr($00);

  Result := TransmitCommand($05, Buffer, Length(Buffer));
end;

function TWMNewsScroll.PlayCut: Integer;
var
  Buffer: String;
begin
  Buffer := Chr($01);

  Result := TransmitCommand($10, Buffer, Length(Buffer));
end;

function TWMNewsScroll.StopCut: Integer;
var
  Buffer: String;
begin
  Buffer := Chr($00);

  Result := TransmitCommand($10, Buffer, Length(Buffer));
end;

function TWMNewsScroll.PlayCutAll: Integer;
var
  Buffer: String;
begin
  Buffer := Chr($01);

  Result := TransmitCommand($12, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScroll(Value: Boolean): Integer;
var
  Buffer: String;
begin
  if Value then Buffer := Chr($01)
  else Buffer := Chr($00);

  Result := TransmitCommand($06, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetLogo(Value: Boolean): Integer;
var
  Buffer: String;
begin
  if Value then Buffer := Chr($01)
  else Buffer := Chr($00);

  Result := TransmitCommand($07, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetColck(Value: Boolean): Integer;
var
  Buffer: String;
begin
  if Value then Buffer := Chr($01)
  else Buffer := Chr($00);

  Result := TransmitCommand($08, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScrollLocType(LocType: TLocType; var ScrollMoveEnabled: Boolean): Integer;
var
  Buffer: String;
begin
  Result := D_FALSE;
  ScrollMoveEnabled := False;

  case LocType of
    ltBottom: Buffer := Chr($00);
    ltTop: Buffer := Chr($01);
  end;

  Result := TransmitCommand($09, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    Result            := Ord(FReceivedData[2]);
    ScrollMoveEnabled := (Ord(FReceivedData[3]) and $01) > 0;
  end;
end;

function TWMNewsScroll.SetAutoScroll(Value: Boolean): Integer;
var
  Buffer: String;
begin
  if Value then Buffer := Chr($01)
  else Buffer := Chr($00);

  Result := TransmitCommand($0A, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetAutoScrollMode(ScrollMode: TScrollMode; Minute, Count, Term: Word): Integer;
var
  Buffer: String;
begin
  case ScrollMode of
    smCount: Buffer := Chr($00);
    smTime: Buffer := Chr($01);
    else Buffer := Chr($00);
  end;

  Buffer := Buffer + WordToPCharR(Minute) + WordToPCharR(Count) + WordToPCharR(Term);

  Result := TransmitCommand($B, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetBox(Value: Boolean): Integer;
var
  Buffer: String;
begin
  if Value then Buffer := Chr($01)
  else Buffer := Chr($00);

  Result := TransmitCommand($0C, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetBoxLocType(LocType: TLocType): Integer;
var
  Buffer: String;
begin
  case LocType of
    ltBottom: Buffer := Chr($00);
    ltTop: Buffer := Chr($01);
  end;

  Result := TransmitCommand($0D, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScrollSpeed(Speed: Byte): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Speed);

  Result := TransmitCommand($0E, Buffer, Length(Buffer));
end;

end.
