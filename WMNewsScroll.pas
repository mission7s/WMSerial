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
  TLoopMode = (lmInterval, lmDelay, lmNoLoop);
  TScrollMode = (smCount, smTime);

  TPortStatus = record
    Play: Boolean;
    Scroll1: Boolean;
    Scroll1Cue: Boolean;
    Logo1: Boolean;
    Logo1Cue: Boolean;
    Logo2: Boolean;
    Logo2Cue: Boolean;
    Clock: Boolean;
    ClockCue: Boolean;
    Title: Boolean;
    TitleCue: Boolean;
    Grtade: Boolean;
    GrtadeCue: Boolean;
    Cut: Boolean;
    CutCue: Boolean;
    AutoScroll1: Boolean;
    Box: Boolean;
    BoxCue: Boolean;
    Scroll1Speed: Byte;
    AutoScroll1LoopMode: TLoopMode;
    AutoScroll1Mode: TScrollMode;
    AutoScroll1MinInterval: Word;
    AutoScroll1SecInterval: Byte;
    AutoScroll1MinDelay: Word;
    AutoScroll1SecDelay: Byte;
    AutoScroll1Count: Word;
    AutoScroll1MinTerm: Word;
    AutoScroll1SecTerm: Byte;

    AutoScroll1AllMode: TScrollMode;
    AutoScroll1AllCount: Byte;
    AutoScroll1AllHourTerm: Byte;
    AutoScroll1AllMinTerm: Byte;
    AutoScroll1AllSecTerm: Byte;
    AutoScroll1AllFinish: Boolean;

    Scheduller: Boolean;

    Scroll2: Boolean;
    Scroll2Cue: Boolean;
    Scroll2Speed: Byte;
    AutoScroll2: Boolean;
    AutoScroll2LoopMode: TLoopMode;
    AutoScroll2Mode: TScrollMode;
    AutoScroll2MinInterval: Word;
    AutoScroll2SecInterval: Byte;
    AutoScroll2MinDelay: Word;
    AutoScroll2SecDelay: Byte;
    AutoScroll2Count: Word;
    AutoScroll2MinTerm: Word;
    AutoScroll2SecTerm: Byte;

    AutoScroll2AllMode: TScrollMode;
    AutoScroll2AllCount: Byte;
    AutoScroll2AllHourTerm: Byte;
    AutoScroll2AllMinTerm: Byte;
    AutoScroll2AllSecTerm: Byte;
    AutoScroll2AllFinish: Boolean;

    Scroll1Pause: Boolean;
    Scroll2Pause: Boolean;

    Scroll1Standup: Boolean;
    Scroll2Standup: Boolean;

    Scroll1Play1: Boolean;
    Scroll2Play1: Boolean;

    Scroll1Mask: Boolean;
    Scroll2Mask: Boolean;

    ScrollLoc: TLocType;
    ScrollMoveEnabled: Boolean;
    BoxLoc: TLocType;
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

    function CheckSum(AValue: AnsiString): Boolean;
    function TransmitCommand(Cmd: Byte; DataBuf: String; DataSize: Integer): Integer;
    function TransmitResponse(Cmd: Byte; DataBuf: String; DataSize: Integer): Integer;

    // 접속관련
    function ConnectNewsScroll: Integer;                            // 0X04, 01
    function DisconnectNewsScroll: Integer;                         // 0X04, 00
    function GetPortStatus(var PortStatus: TPortStatus): Integer;   // 0X04, 01

    // 템플릿 데이터 관련
    function SetCutTemplete(TempleteName: String): Integer;         // 0X16
{    function SetTempleteData(TempleteData: String): Integer;        // 0X21
    function SetPage(PageNumber: Integer): Integer;                 // 0X22
    function OpenTemplete: Integer;                                 // 0X23, 01
    function CloseTemplete: Integer;                                // 0X23, 00
    function ContinueTempleteData(TempleteData: String): Integer;   // 0X24
    function FinishTempleteData(TempleteData: String): Integer;     // 0X25 }
    function SetScroll1Templete(TempleteName: String): Integer;     // 0X40
    function SetScroll2Templete(TempleteName: String): Integer;     // 0X41

    // 송출 제어 관련
    function Play: Integer;                                         // 0X05, 01
    function Stop: Integer;                                         // 0X05, 00
    function SetScroll1(Value: Boolean): Integer;                    // 0X06
    function SetLogo1(Value: Boolean): Integer;                      // 0X07
    function SetLogo2(Value: Boolean): Integer;                     // 0X08
    function SetColck(Value: Boolean): Integer;                     // 0X09
    function SetTitle(Value: Boolean): Integer;                     // 0X0A
    function SetGrade(Value: Boolean): Integer;                     // 0X0B
    function SetAutoScroll1(Value: Boolean): Integer;                // 0X0D
    function SetAutoScroll1Mode(ScrollMode: TScrollMode; Minute, Count, Term: Word): Integer; // 0X0E
    function SetBox(Value: Boolean): Integer;                       // 0X0F
    function SetScroll1Speed(Speed: Byte): Integer;                  // 0X11
    function SetScheduller(Value: Boolean): Integer;                // 0X12
    function SetScroll1Pause(Value: Boolean): Integer;               // 0X25
    function SetScroll1Standup(Value: Boolean): Integer;             // 0X27
    function PlayScroll1One(Pause: Boolean): Integer;                // 0X3C
    function SetScroll1Data(FileName: String): Integer;              // 0X40
    function SetScroll1Mask(Value: Boolean): Integer;                // 0X44
    function SetTitleData(Data: String): Integer;                   // 0X3E

    function SetScroll2(Value: Boolean): Integer;                 // 0X20
    function SetAutoScroll2(Value: Boolean): Integer;             // 0X22
    function SetAutoScroll2Mode(ScrollMode: TScrollMode; Minute, Count, Term: Word): Integer; // 0X23
    function SetScroll2Speed(Speed: Byte): Integer;               // 0X24
    function SetScroll2Pause(Value: Boolean): Integer;            // 0X26
    function SetScroll2Standup(Value: Boolean): Integer;          // 0X28
    function PlayScroll2One(Pause: Boolean): Integer;             // 0X3D
    function SetScroll2Data(FileName: String): Integer;           // 0X41
    function SetScroll2Mask(Value: Boolean): Integer;             // 0X45

    function SetLogFile1(LogoFileName: String): Integer;             // 0X34
    function SetLogFile2(LogoFileName: String): Integer;            // 0X3B
    function SetGradeFile(GradeFileName: String): Integer;          // 0X3A
    function SetColockFile(ColockFileName: String): Integer;        // 0X42
    function SetBoxFile(BoxFileName: String): Integer;              // 0X43

    function PlayCut: Integer;                                      // 0X15, 01
    function StopCut: Integer;                                      // 0X15, 00

    function SetScrollLocType(LocType: TLocType; var ScrollMoveEnabled: Boolean): Integer; // 0X09
    function SetBoxLocType(LocType: TLocType): Integer;             // 0X0D
    function PlayCutAll: Integer;                                   // 0X12, 01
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

function TWMNewsScroll.CheckSum(AValue: AnsiString): Boolean;
var
  I, Len: Integer;
  CRC: Byte;
begin
  Result := False;

  Len := Length(AValue);
  Result := Ord(AValue[Len]) = $03;
{  CRC := 0;
  for I := 4 to Len - 1 do
    CRC := CRC + Ord(AValue[I]);
//  CRC := not (CRC) + 1;

  Result := (CRC = Ord(AValue[Len]));  }
end;

procedure TWMNewsScroll.DataEvent;
var
  ByteCount: Integer;
begin
  inherited;
  if Length(FReceivedBuffer) < 1 then exit;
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
        if Length(FReceivedBuffer) < 2 then exit;
        ByteCount := Ord(FReceivedBuffer[2]);
        if Length(FReceivedBuffer) = ByteCount then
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
        else if (ByteCount <= 0) or (Length(FReceivedBuffer) > ByteCount) then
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
  Buffer: AnsiString;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  Buffer := AnsiChar($02) + AnsiChar(7 + DataSize) + AnsiChar(CMD) + AnsiString(DataBuf) + '####';
{  CheckSum := CMD;
  for I := 1 to DataSize do
    CheckSum := CheckSum + Ord(DataBuf[I]);

//  CheckSum := 0 - CheckSum;
  Buffer := Buffer + AnsiChar(CheckSum); }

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

function TWMNewsScroll.TransmitCommand(Cmd: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;
  ResetEvent(FSyncMsgEvent);
  FReceivedBuffer := '';
  FReceivedData := '';

  FCriticalSection.Enter;
  try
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
  finally
    FCriticalSection.Leave;
  end;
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
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($01);
  Result := TransmitCommand($04, Buffer, Length(Buffer));
end;

function TWMNewsScroll.DisconnectNewsScroll: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($00);
  Result := TransmitCommand($04, Buffer, Length(Buffer));
end;

function TWMNewsScroll.GetPortStatus(var PortStatus: TPortStatus): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ZeroMemory(@PortStatus, SizeOf(TPortStatus));

  Buffer := AnsiChar($01);
  Result := TransmitCommand($04, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    PortStatus.Play       := (Ord(FReceivedData[2]) and $01) > 0;
    PortStatus.Scroll1    := (Ord(FReceivedData[3]) and $01) > 0;
    PortStatus.Scroll1Cue := (Ord(FReceivedData[3]) and $04) > 0;
    PortStatus.Logo1      := (Ord(FReceivedData[4]) and $01) > 0;
    PortStatus.Logo1Cue   := (Ord(FReceivedData[4]) and $04) > 0;
    PortStatus.Logo2      := (Ord(FReceivedData[5]) and $01) > 0;
    PortStatus.Logo2Cue   := (Ord(FReceivedData[5]) and $04) > 0;
    PortStatus.Clock      := (Ord(FReceivedData[6]) and $01) > 0;
    PortStatus.ClockCue   := (Ord(FReceivedData[6]) and $04) > 0;
    PortStatus.Title      := (Ord(FReceivedData[7]) and $01) > 0;
    PortStatus.TitleCue   := (Ord(FReceivedData[7]) and $04) > 0;
    PortStatus.Grtade     := (Ord(FReceivedData[8]) and $01) > 0;
    PortStatus.GrtadeCue  := (Ord(FReceivedData[8]) and $04) > 0;
    PortStatus.Cut        := (Ord(FReceivedData[9]) and $01) > 0;
    PortStatus.CutCue     := (Ord(FReceivedData[9]) and $04) > 0;

    PortStatus.AutoScroll1  := (Ord(FReceivedData[11]) and $01) > 0;
    PortStatus.Box          := (Ord(FReceivedData[12]) and $01) > 0;
    PortStatus.BoxCue       := (Ord(FReceivedData[12]) and $04) > 0;

    PortStatus.Scroll1Speed := Byte(FReceivedData[14]);
    PortStatus.AutoScroll1LoopMode    := TLoopMode(Ord(FReceivedData[15]));
    PortStatus.AutoScroll1Mode        := TScrollMode(Ord(FReceivedData[16]));
    PortStatus.AutoScroll1MinInterval := PAnsiCharToWord(@FReceivedData[17]);
    PortStatus.AutoScroll1SecInterval := Ord(FReceivedData[19]);
    PortStatus.AutoScroll1MinDelay    := PAnsiCharToWord(@FReceivedData[20]);
    PortStatus.AutoScroll1SecDelay    := Ord(FReceivedData[22]);
    PortStatus.AutoScroll1Count       := Ord(FReceivedData[23]);
    PortStatus.AutoScroll1MinTerm     := PAnsiCharToWord(@FReceivedData[24]);
    PortStatus.AutoScroll1SecTerm     := Ord(FReceivedData[26]);
    PortStatus.AutoScroll1AllMode     := TScrollMode(Ord(FReceivedData[27]));
    PortStatus.AutoScroll1AllCount    := Ord(FReceivedData[28]);
    PortStatus.AutoScroll1AllHourTerm := Ord(FReceivedData[29]);
    PortStatus.AutoScroll1AllMinTerm  := Ord(FReceivedData[30]);
    PortStatus.AutoScroll1AllSecTerm  := Ord(FReceivedData[31]);
    PortStatus.AutoScroll1AllFinish   := (Ord(FReceivedData[32]) and $01) > 0;

    PortStatus.Scheduller             := (Ord(FReceivedData[33]) and $01) > 0;

    PortStatus.Scroll2                := (Ord(FReceivedData[34]) and $01) > 0;
    PortStatus.Scroll2Cue             := (Ord(FReceivedData[35]) and $04) > 0;
    PortStatus.Scroll2Speed           := Byte(FReceivedData[36]);
    PortStatus.AutoScroll2            := (Ord(FReceivedData[37]) and $01) > 0;
    PortStatus.AutoScroll2LoopMode    := TLoopMode(Ord(FReceivedData[38]));
    PortStatus.AutoScroll2Mode        := TScrollMode(Ord(FReceivedData[39]));
    PortStatus.AutoScroll2MinInterval := PAnsiCharToWord(@FReceivedData[40]);
    PortStatus.AutoScroll2SecInterval := Ord(FReceivedData[42]);
    PortStatus.AutoScroll2MinDelay    := PAnsiCharToWord(@FReceivedData[43]);
    PortStatus.AutoScroll2SecDelay    := Ord(FReceivedData[45]);
    PortStatus.AutoScroll2Count       := Ord(FReceivedData[46]);
    PortStatus.AutoScroll2MinTerm     := PAnsiCharToWord(@FReceivedData[47]);
    PortStatus.AutoScroll2SecTerm     := Ord(FReceivedData[49]);
    PortStatus.AutoScroll2AllMode     := TScrollMode(Ord(FReceivedData[50]));
    PortStatus.AutoScroll2AllCount    := Ord(FReceivedData[51]);
    PortStatus.AutoScroll2AllHourTerm := Ord(FReceivedData[52]);
    PortStatus.AutoScroll2AllMinTerm  := Ord(FReceivedData[53]);
    PortStatus.AutoScroll2AllSecTerm  := Ord(FReceivedData[54]);
    PortStatus.AutoScroll2AllFinish   := (Ord(FReceivedData[55]) and $01) > 0;

    PortStatus.Scroll1Pause           := (Ord(FReceivedData[56]) and $01) > 0;
    PortStatus.Scroll2Pause           := (Ord(FReceivedData[57]) and $01) > 0;

    PortStatus.Scroll1Standup         := (Ord(FReceivedData[58]) and $01) > 0;
    PortStatus.Scroll2Standup         := (Ord(FReceivedData[59]) and $01) > 0;

    PortStatus.Scroll1Play1           := (Ord(FReceivedData[60]) and $01) > 0;
    PortStatus.Scroll2Play1           := (Ord(FReceivedData[61]) and $01) > 0;

    PortStatus.Scroll1Mask            := (Ord(FReceivedData[62]) and $01) > 0;
    PortStatus.Scroll2Mask            := (Ord(FReceivedData[63]) and $01) > 0;
{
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

    PortStatus.AutoScrollMin    := PAnsiCharToWordR(@FReceivedData[13]);
    PortStatus.AutoScrollCount  := PAnsiCharToWordR(@FReceivedData[15]);
    PortStatus.AutoScrollTerm   := PAnsiCharToWordR(@FReceivedData[17]); }
  end;
end;

{ 템플릿 데이터 관련 }

function TWMNewsScroll.SetCutTemplete(TempleteName: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := TempleteName;
  Result := TransmitCommand($16, Buffer, Length(Buffer));
end;

{function TWMNewsScroll.SetTempleteData(TempleteData: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := TempleteData;
  Result := TransmitCommand($21, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetPage(PageNumber: Integer): Integer;
var
  Buffer: AnsiString;
begin
  // Page Number range of 0..127
  Buffer := AnsiChar(PageNumber + 128);
  Result := TransmitCommand($22, Buffer, Length(Buffer));
end;

function TWMNewsScroll.OpenTemplete: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($01);
  Result := TransmitCommand($23, Buffer, Length(Buffer));
end;

function TWMNewsScroll.CloseTemplete: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($00);
  Result := TransmitCommand($23, Buffer, Length(Buffer));
end;

function TWMNewsScroll.ContinueTempleteData(TempleteData: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := TempleteData;
  Result := TransmitCommand($24, Buffer, Length(Buffer));
end;

function TWMNewsScroll.FinishTempleteData(TempleteData: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := TempleteData;
  Result := TransmitCommand($25, Buffer, Length(Buffer));
end; }

function TWMNewsScroll.SetScroll1Templete(TempleteName: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := TempleteName;
  Result := TransmitCommand($40, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScroll2Templete(TempleteName: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := TempleteName;
  Result := TransmitCommand($41, Buffer, Length(Buffer));
end;

{ 송출 제어 관련 }

function TWMNewsScroll.Play: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($01);

  Result := TransmitCommand($05, Buffer, Length(Buffer));
end;

function TWMNewsScroll.Stop: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($00);

  Result := TransmitCommand($05, Buffer, Length(Buffer));
end;

function TWMNewsScroll.PlayCutAll: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($01);

  Result := TransmitCommand($12, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScroll1(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($06, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetLogo1(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($07, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetLogo2(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($08, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetColck(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($09, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetTitle(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($0A, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetGrade(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($0B, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetAutoScroll1(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($0D, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetAutoScroll1Mode(ScrollMode: TScrollMode; Minute, Count, Term: Word): Integer;
var
  Buffer: AnsiString;
begin
  case ScrollMode of
    smCount: Buffer := AnsiChar($00);
    smTime: Buffer := AnsiChar($01);
    else Buffer := AnsiChar($00);
  end;

  Buffer := Buffer + WordToAnsiStringR(Minute) + WordToAnsiStringR(Count) + WordToAnsiStringR(Term);

  Result := TransmitCommand($0E, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetBox(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($0F, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScroll1Speed(Speed: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Speed);

  Result := TransmitCommand($11, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScheduller(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($12, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScroll1Pause(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($25, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScroll1Standup(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($27, Buffer, Length(Buffer));
end;

function TWMNewsScroll.PlayScroll1One(Pause: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Pause then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($3C, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScroll1Data(FileName: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := FileName;

  Result := TransmitCommand($40, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScroll1Mask(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($44, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetTitleData(Data: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := Data;

  Result := TransmitCommand($3E, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScroll2(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($20, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetAutoScroll2(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($22, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetAutoScroll2Mode(ScrollMode: TScrollMode; Minute, Count, Term: Word): Integer; // 0X23
var
  Buffer: AnsiString;
begin
  case ScrollMode of
    smCount: Buffer := AnsiChar($00);
    smTime: Buffer := AnsiChar($01);
    else Buffer := AnsiChar($00);
  end;

  Buffer := Buffer + WordToAnsiStringR(Minute) + WordToAnsiStringR(Count) + WordToAnsiStringR(Term);

  Result := TransmitCommand($23, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScroll2Speed(Speed: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Speed);

  Result := TransmitCommand($24, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScroll2Pause(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($26, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScroll2Standup(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($28, Buffer, Length(Buffer));
end;

function TWMNewsScroll.PlayScroll2One(Pause: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Pause then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($3D, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScroll2Data(FileName: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := FileName;

  Result := TransmitCommand($41, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScroll2Mask(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($45, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetLogFile1(LogoFileName: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := LogoFileName;

  Result := TransmitCommand($34, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetLogFile2(LogoFileName: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := LogoFileName;

  Result := TransmitCommand($3B, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetGradeFile(GradeFileName: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := GradeFileName;

  Result := TransmitCommand($3A, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetColockFile(ColockFileName: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := ColockFileName;

  Result := TransmitCommand($42, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetBoxFile(BoxFileName: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := BoxFileName;

  Result := TransmitCommand($43, Buffer, Length(Buffer));
end;

function TWMNewsScroll.PlayCut: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($01);

  Result := TransmitCommand($15, Buffer, Length(Buffer));
end;

function TWMNewsScroll.StopCut: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($00);

  Result := TransmitCommand($15, Buffer, Length(Buffer));
end;

function TWMNewsScroll.SetScrollLocType(LocType: TLocType; var ScrollMoveEnabled: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ScrollMoveEnabled := False;

  case LocType of
    ltBottom: Buffer := AnsiChar($00);
    ltTop: Buffer := AnsiChar($01);
  end;

  Result := TransmitCommand($09, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    Result            := Ord(FReceivedData[2]);
    ScrollMoveEnabled := (Ord(FReceivedData[3]) and $01) > 0;
  end;
end;

function TWMNewsScroll.SetBoxLocType(LocType: TLocType): Integer;
var
  Buffer: AnsiString;
begin
  case LocType of
    ltBottom: Buffer := AnsiChar($00);
    ltTop: Buffer := AnsiChar($01);
  end;

  Result := TransmitCommand($0D, Buffer, Length(Buffer));
end;

end.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            
