unit WMDCCNewsScroll;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, SyncObjs,
  WMSerial, WMDCCTools, WMNewsScroll;

type
//  TOnTimeCodeChanged = procedure(Sender: TComponent; TC: String) of object;
//  TOnStatusChanged = procedure(Sender: TComponent; PortNumber: Integer; PortStateStatus: TPortStateStatus) of object;

  TWMDCCNewsScroll = class(TWMDCCClient)
  private
    { Private declarations }
    FPortStatus: TPortStatus;
    FScrollMoveEnabled: Boolean;

    function TransmitCommand(CMD: Byte; DataBuf: String; DataSize: Integer): Integer;

    procedure PortStatusEvent(ABuffer: AnsiString);
    procedure ScrollMoveEnabledEvent(ABuffer: AnsiString);
  protected
    procedure GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: AnsiString); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    // 접속관련
    function ConnectNewsScroll: Integer;                            // 0X04, 01
    function DisconnectNewsScroll: Integer;                         // 0X04, 00
    function GetPortStatus: Integer;   // 0X04, 01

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
    function SetScrollLocType(LocType: TLocType): Integer; // 0X09
    function SetAutoScroll(Value: Boolean): Integer;                // 0X0A
    function SetAutoScrollMode(ScrollMode: TScrollMode; Minute, Count, Term: Word): Integer; // 0X0B
    function SetBox(Value: Boolean): Integer;                       // 0X0C
    function SetBoxLocType(LocType: TLocType): Integer;             // 0X0D
    function SetScrollSpeed(Speed: Byte): Integer;                  // 0X0E

    property PortStatus: TPortStatus read FPortStatus;
    property ScrollMoveEnabled: Boolean read FScrollMoveEnabled;

    property LastResult;
    property LastErrorCode;
  published
    { Published declarations }
    property DCCSerial;
    property DeviceID;
  end;

implementation

uses Math;

{ TWMDCCNewsScroll }

constructor TWMDCCNewsScroll.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
end;

destructor TWMDCCNewsScroll.Destroy;
begin
  inherited Destroy;
end;

function TWMDCCNewsScroll.TransmitCommand(Cmd: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;

  if DCCSerial <> nil then
  begin
    Buffer := AnsiChar(FDeviceID) + DataBuf;
    Result := DCCSerial.TransmitCommand($A0, $00, Cmd, Buffer, Length(Buffer));
  end;
  FLastResult := Result;
end;

procedure TWMDCCNewsScroll.GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: AnsiString);

  function GetPortStatus(ABuffer: AnsiString): TPortStatus;
  begin
    ZeroMemory(@Result, SizeOf(TPortStatus));

    Result.Play       := (Ord(ABuffer[1]) and $01) > 0;
    Result.Scroll1    := (Ord(ABuffer[2]) and $01) > 0;
    Result.Scroll1Cue := (Ord(ABuffer[2]) and $04) > 0;
    Result.Logo1      := (Ord(ABuffer[3]) and $01) > 0;
    Result.Logo1Cue   := (Ord(ABuffer[3]) and $04) > 0;
    Result.Logo2      := (Ord(ABuffer[4]) and $01) > 0;
    Result.Logo2Cue   := (Ord(ABuffer[4]) and $04) > 0;
    Result.Clock      := (Ord(ABuffer[5]) and $01) > 0;
    Result.ClockCue   := (Ord(ABuffer[5]) and $04) > 0;
    Result.Title      := (Ord(ABuffer[6]) and $01) > 0;
    Result.TitleCue   := (Ord(ABuffer[6]) and $04) > 0;
    Result.Grtade     := (Ord(ABuffer[7]) and $01) > 0;
    Result.GrtadeCue  := (Ord(ABuffer[7]) and $04) > 0;
    Result.Cut        := (Ord(ABuffer[8]) and $01) > 0;
    Result.CutCue     := (Ord(ABuffer[8]) and $04) > 0;

    Result.AutoScroll1  := (Ord(ABuffer[10]) and $01) > 0;
    Result.Box          := (Ord(ABuffer[11]) and $01) > 0;
    Result.BoxCue       := (Ord(ABuffer[11]) and $04) > 0;

    Result.Scroll1Speed := Byte(ABuffer[13]);
    Result.AutoScroll1LoopMode    := TLoopMode(Ord(ABuffer[14]));
    Result.AutoScroll1Mode        := TScrollMode(Ord(ABuffer[15]));
    Result.AutoScroll1MinInterval := PAnsiCharToWord(@ABuffer[16]);
    Result.AutoScroll1SecInterval := Ord(ABuffer[18]);
    Result.AutoScroll1MinDelay    := PAnsiCharToWord(@ABuffer[19]);
    Result.AutoScroll1SecDelay    := Ord(ABuffer[21]);
    Result.AutoScroll1Count       := Ord(ABuffer[22]);
    Result.AutoScroll1MinTerm     := PAnsiCharToWord(@ABuffer[23]);
    Result.AutoScroll1SecTerm     := Ord(ABuffer[25]);
    Result.AutoScroll1AllMode     := TScrollMode(Ord(ABuffer[26]));
    Result.AutoScroll1AllCount    := Ord(ABuffer[27]);
    Result.AutoScroll1AllHourTerm := Ord(ABuffer[28]);
    Result.AutoScroll1AllMinTerm  := Ord(ABuffer[29]);
    Result.AutoScroll1AllSecTerm  := Ord(ABuffer[30]);
    Result.AutoScroll1AllFinish   := (Ord(ABuffer[31]) and $01) > 0;

    Result.Scheduller             := (Ord(ABuffer[32]) and $01) > 0;

    Result.Scroll2                := (Ord(ABuffer[33]) and $01) > 0;
    Result.Scroll2Cue             := (Ord(ABuffer[34]) and $04) > 0;
    Result.Scroll2Speed           := Byte(ABuffer[35]);
    Result.AutoScroll2            := (Ord(ABuffer[36]) and $01) > 0;
    Result.AutoScroll2LoopMode    := TLoopMode(Ord(ABuffer[37]));
    Result.AutoScroll2Mode        := TScrollMode(Ord(ABuffer[38]));
    Result.AutoScroll2MinInterval := PAnsiCharToWord(@ABuffer[39]);
    Result.AutoScroll2SecInterval := Ord(ABuffer[41]);
    Result.AutoScroll2MinDelay    := PAnsiCharToWord(@ABuffer[42]);
    Result.AutoScroll2SecDelay    := Ord(ABuffer[44]);
    Result.AutoScroll2Count       := Ord(ABuffer[45]);
    Result.AutoScroll2MinTerm     := PAnsiCharToWord(@ABuffer[46]);
    Result.AutoScroll2SecTerm     := Ord(ABuffer[48]);
    Result.AutoScroll2AllMode     := TScrollMode(Ord(ABuffer[49]));
    Result.AutoScroll2AllCount    := Ord(ABuffer[50]);
    Result.AutoScroll2AllHourTerm := Ord(ABuffer[51]);
    Result.AutoScroll2AllMinTerm  := Ord(ABuffer[52]);
    Result.AutoScroll2AllSecTerm  := Ord(ABuffer[53]);
    Result.AutoScroll2AllFinish   := (Ord(ABuffer[54]) and $01) > 0;

    Result.Scroll1Pause           := (Ord(ABuffer[55]) and $01) > 0;
    Result.Scroll2Pause           := (Ord(ABuffer[56]) and $01) > 0;

    Result.Scroll1Standup         := (Ord(ABuffer[57]) and $01) > 0;
    Result.Scroll2Standup         := (Ord(ABuffer[58]) and $01) > 0;

    Result.Scroll1Play1           := (Ord(ABuffer[59]) and $01) > 0;
    Result.Scroll2Play1           := (Ord(ABuffer[60]) and $01) > 0;

    Result.Scroll1Mask            := (Ord(ABuffer[61]) and $01) > 0;
    Result.Scroll2Mask            := (Ord(ABuffer[62]) and $01) > 0;

{   Result.Play   := (Ord(ABuffer[1]) and $01) > 0;
    Result.Scroll := (Ord(ABuffer[2]) and $01) > 0;
    Result.Logo   := (Ord(ABuffer[3]) and $01) > 0;
    Result.Clock  := (Ord(ABuffer[4]) and $01) > 0;

    case Ord(ABuffer[5]) of
      $00: Result.ScrollLoc := ltBottom;
      $01: Result.ScrollLoc := ltTop;
      else Result.ScrollLoc := ltBottom;
    end;

    Result.ScrollMoveEnabled  := (Ord(ABuffer[6]) and $01) > 0;
    Result.AutoScroll         := (Ord(ABuffer[7]) and $01) > 0;
    Result.Box                := (Ord(ABuffer[8]) and $01) > 0;

    case Ord(ABuffer[9]) of
      $00: Result.BoxLoc := ltBottom;
      $01: Result.BoxLoc := ltTop;
      else Result.BoxLoc := ltBottom;
    end;

    Result.ScrollSpeed := Byte(ABuffer[10]);

    case Ord(ABuffer[11]) of
      $00: Result.AutoScrollMode := smCount;
      $01: Result.AutoScrollMode := smTime;
      else Result.AutoScrollMode := smCount;
    end;

    Result.AutoScrollMin    := PAnsiCharToWordR(@ABuffer[12]);
    Result.AutoScrollCount  := PAnsiCharToWordR(@ABuffer[14]);
    Result.AutoScrollTerm   := PAnsiCharToWordR(@ABuffer[16]); }
  end;
begin
  inherited;

  if ABuffer = '' then exit;

  // NewsScroll Event
  if (ACmd1 = $00) and (ACmd2 = $60) then
  begin
    case ACmd3 of
      $02:  // Status Sense Changed
        begin
          FPortStatus := GetPortStatus(ABuffer);
        end;
    end;
    exit;
  end;

  if ACmd1 <> $A0 then exit;

  if (ACmd2 in [$00]) and ((ACmd3 <> $04) and (ACmd3 <> $09)) then
  begin
    FLastResult := Ord(ABuffer[1]);
    if Ord(ABuffer[1]) <> 0 then FLastErrorCode := PAnsiCharToInt(@ABuffer[2])
    else FLastErrorCode := 0;
  end
  else
  begin
    FLastResult := 0;
    FLastErrorCode := 0;
  end;

  case ACmd2 of
    $00:
      case ACmd3 of
        $04: PortStatusEvent(ABuffer);
        $09: ScrollMoveEnabledEvent(ABuffer);
      end;
  end;
end;

procedure TWMDCCNewsScroll.PortStatusEvent(ABuffer: AnsiString);
begin
  ZeroMemory(@FPortStatus, SizeOf(TPortStatus));

  FPortStatus.Play       := (Ord(ABuffer[1]) and $01) > 0;
  FPortStatus.Scroll1    := (Ord(ABuffer[2]) and $01) > 0;
  FPortStatus.Scroll1Cue := (Ord(ABuffer[2]) and $04) > 0;
  FPortStatus.Logo1      := (Ord(ABuffer[3]) and $01) > 0;
  FPortStatus.Logo1Cue   := (Ord(ABuffer[3]) and $04) > 0;
  FPortStatus.Logo2      := (Ord(ABuffer[4]) and $01) > 0;
  FPortStatus.Logo2Cue   := (Ord(ABuffer[4]) and $04) > 0;
  FPortStatus.Clock      := (Ord(ABuffer[5]) and $01) > 0;
  FPortStatus.ClockCue   := (Ord(ABuffer[5]) and $04) > 0;
  FPortStatus.Title      := (Ord(ABuffer[6]) and $01) > 0;
  FPortStatus.TitleCue   := (Ord(ABuffer[6]) and $04) > 0;
  FPortStatus.Grtade     := (Ord(ABuffer[7]) and $01) > 0;
  FPortStatus.GrtadeCue  := (Ord(ABuffer[7]) and $04) > 0;
  FPortStatus.Cut        := (Ord(ABuffer[8]) and $01) > 0;
  FPortStatus.CutCue     := (Ord(ABuffer[8]) and $04) > 0;

  FPortStatus.AutoScroll1  := (Ord(ABuffer[10]) and $01) > 0;
  FPortStatus.Box          := (Ord(ABuffer[11]) and $01) > 0;
  FPortStatus.BoxCue       := (Ord(ABuffer[11]) and $04) > 0;

  FPortStatus.Scroll1Speed := Byte(ABuffer[13]);
  FPortStatus.AutoScroll1LoopMode    := TLoopMode(Ord(ABuffer[14]));
  FPortStatus.AutoScroll1Mode        := TScrollMode(Ord(ABuffer[15]));
  FPortStatus.AutoScroll1MinInterval := PAnsiCharToWord(@ABuffer[16]);
  FPortStatus.AutoScroll1SecInterval := Ord(ABuffer[18]);
  FPortStatus.AutoScroll1MinDelay    := PAnsiCharToWord(@ABuffer[19]);
  FPortStatus.AutoScroll1SecDelay    := Ord(ABuffer[21]);
  FPortStatus.AutoScroll1Count       := Ord(ABuffer[22]);
  FPortStatus.AutoScroll1MinTerm     := PAnsiCharToWord(@ABuffer[23]);
  FPortStatus.AutoScroll1SecTerm     := Ord(ABuffer[25]);
  FPortStatus.AutoScroll1AllMode     := TScrollMode(Ord(ABuffer[26]));
  FPortStatus.AutoScroll1AllCount    := Ord(ABuffer[27]);
  FPortStatus.AutoScroll1AllHourTerm := Ord(ABuffer[28]);
  FPortStatus.AutoScroll1AllMinTerm  := Ord(ABuffer[29]);
  FPortStatus.AutoScroll1AllSecTerm  := Ord(ABuffer[30]);
  FPortStatus.AutoScroll1AllFinish   := (Ord(ABuffer[31]) and $01) > 0;

  FPortStatus.Scheduller             := (Ord(ABuffer[32]) and $01) > 0;

  FPortStatus.Scroll2                := (Ord(ABuffer[33]) and $01) > 0;
  FPortStatus.Scroll2Cue             := (Ord(ABuffer[34]) and $04) > 0;
  FPortStatus.Scroll2Speed           := Byte(ABuffer[35]);
  FPortStatus.AutoScroll2            := (Ord(ABuffer[36]) and $01) > 0;
  FPortStatus.AutoScroll2LoopMode    := TLoopMode(Ord(ABuffer[37]));
  FPortStatus.AutoScroll2Mode        := TScrollMode(Ord(ABuffer[38]));
  FPortStatus.AutoScroll2MinInterval := PAnsiCharToWord(@ABuffer[39]);
  FPortStatus.AutoScroll2SecInterval := Ord(ABuffer[41]);
  FPortStatus.AutoScroll2MinDelay    := PAnsiCharToWord(@ABuffer[42]);
  FPortStatus.AutoScroll2SecDelay    := Ord(ABuffer[44]);
  FPortStatus.AutoScroll2Count       := Ord(ABuffer[45]);
  FPortStatus.AutoScroll2MinTerm     := PAnsiCharToWord(@ABuffer[46]);
  FPortStatus.AutoScroll2SecTerm     := Ord(ABuffer[48]);
  FPortStatus.AutoScroll2AllMode     := TScrollMode(Ord(ABuffer[49]));
  FPortStatus.AutoScroll2AllCount    := Ord(ABuffer[50]);
  FPortStatus.AutoScroll2AllHourTerm := Ord(ABuffer[51]);
  FPortStatus.AutoScroll2AllMinTerm  := Ord(ABuffer[52]);
  FPortStatus.AutoScroll2AllSecTerm  := Ord(ABuffer[53]);
  FPortStatus.AutoScroll2AllFinish   := (Ord(ABuffer[54]) and $01) > 0;

  FPortStatus.Scroll1Pause           := (Ord(ABuffer[55]) and $01) > 0;
  FPortStatus.Scroll2Pause           := (Ord(ABuffer[56]) and $01) > 0;

  FPortStatus.Scroll1Standup         := (Ord(ABuffer[57]) and $01) > 0;
  FPortStatus.Scroll2Standup         := (Ord(ABuffer[58]) and $01) > 0;

  FPortStatus.Scroll1Play1           := (Ord(ABuffer[59]) and $01) > 0;
  FPortStatus.Scroll2Play1           := (Ord(ABuffer[60]) and $01) > 0;

  FPortStatus.Scroll1Mask            := (Ord(ABuffer[61]) and $01) > 0;
  FPortStatus.Scroll2Mask            := (Ord(ABuffer[62]) and $01) > 0;

{ FPortStatus.Play   := (Ord(ABuffer[1]) and $01) > 0;
  FPortStatus.Scroll := (Ord(ABuffer[2]) and $01) > 0;
  FPortStatus.Logo   := (Ord(ABuffer[3]) and $01) > 0;
  FPortStatus.Clock  := (Ord(ABuffer[4]) and $01) > 0;

  case Ord(ABuffer[5]) of
    $00: FPortStatus.ScrollLoc := ltBottom;
    $01: FPortStatus.ScrollLoc := ltTop;
    else FPortStatus.ScrollLoc := ltBottom;
  end;

  FPortStatus.ScrollMoveEnabled  := (Ord(ABuffer[6]) and $01) > 0;
  FPortStatus.AutoScroll         := (Ord(ABuffer[7]) and $01) > 0;
  FPortStatus.Box                := (Ord(ABuffer[8]) and $01) > 0;

  case Ord(ABuffer[9]) of
    $00: FPortStatus.BoxLoc := ltBottom;
    $01: FPortStatus.BoxLoc := ltTop;
    else FPortStatus.BoxLoc := ltBottom;
  end;

  FPortStatus.ScrollSpeed := Byte(ABuffer[10]);

  case Ord(ABuffer[11]) of
    $00: FPortStatus.AutoScrollMode := smCount;
    $01: FPortStatus.AutoScrollMode := smTime;
    else FPortStatus.AutoScrollMode := smCount;
  end;

  FPortStatus.AutoScrollMin    := PAnsiCharToWordR(@ABuffer[12]);
  FPortStatus.AutoScrollCount  := PAnsiCharToWordR(@ABuffer[14]);
  FPortStatus.AutoScrollTerm   := PAnsiCharToWordR(@ABuffer[16]); }
end;

procedure TWMDCCNewsScroll.ScrollMoveEnabledEvent(ABuffer: AnsiString);
begin
  FLastErrorCode      := Ord(ABuffer[1]);
  FScrollMoveEnabled  := (Ord(ABuffer[2]) and $01) > 0;
end;

{ 접속관련 }

function TWMDCCNewsScroll.ConnectNewsScroll: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($01);
  Result := TransmitCommand($04, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.DisconnectNewsScroll: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($00);
  Result := TransmitCommand($04, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.GetPortStatus: Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FPortStatus, SizeOf(TPortStatus));

  Buffer := AnsiChar($01);
  Result := TransmitCommand($04, Buffer, Length(Buffer));
end;

{ 템플릿 데이터 관련 }

function TWMDCCNewsScroll.SetTempleteName(TempleteName: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := TempleteName;
  Result := TransmitCommand($20, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetTempleteData(TempleteData: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := TempleteData;
  Result := TransmitCommand($21, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetPage(PageNumber: Integer): Integer;
var
  Buffer: AnsiString;
begin
  // Page Number range of 0..127
  Buffer := AnsiChar(PageNumber + 128);
  Result := TransmitCommand($22, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.OpenTemplete: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($01);
  Result := TransmitCommand($23, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.CloseTemplete: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($00);
  Result := TransmitCommand($23, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.ContinueTempleteData(TempleteData: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := TempleteData;
  Result := TransmitCommand($24, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.FinishTempleteData(TempleteData: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := TempleteData;
  Result := TransmitCommand($25, Buffer, Length(Buffer));
end;

{ 송출 제어 관련 }

function TWMDCCNewsScroll.PlayScroll(Scroll, Logo, Clock: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($01);

  if Scroll then Buffer := Buffer + AnsiChar($01)
  else Buffer := Buffer + AnsiChar($00);
  if Logo then Buffer := Buffer + AnsiChar($01)
  else Buffer := Buffer + AnsiChar($00);
  if Clock then Buffer := Buffer + AnsiChar($01)
  else Buffer := Buffer + AnsiChar($00);

  Result := TransmitCommand($05, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.StopScroll(Scroll, Logo, Clock: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($00);

  if Scroll then Buffer := Buffer + AnsiChar($01)
  else Buffer := Buffer + AnsiChar($00);
  if Logo then Buffer := Buffer + AnsiChar($01)
  else Buffer := Buffer + AnsiChar($00);
  if Clock then Buffer := Buffer + AnsiChar($01)
  else Buffer := Buffer + AnsiChar($00);

  Result := TransmitCommand($05, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.PlayCut: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($01);

  Result := TransmitCommand($10, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.StopCut: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($00);

  Result := TransmitCommand($10, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.PlayCutAll: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar($01);

  Result := TransmitCommand($12, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetScroll(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($06, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetLogo(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($07, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetColck(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($08, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetScrollLocType(LocType: TLocType): Integer;
var
  Buffer: AnsiString;
begin
  FScrollMoveEnabled := False;

  case LocType of
    ltBottom: Buffer := AnsiChar($00);
    ltTop: Buffer := AnsiChar($01);
  end;

  Result := TransmitCommand($09, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetAutoScroll(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($0A, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetAutoScrollMode(ScrollMode: TScrollMode; Minute, Count, Term: Word): Integer;
var
  Buffer: AnsiString;
begin
  case ScrollMode of
    smCount: Buffer := AnsiChar($00);
    smTime: Buffer := AnsiChar($01);
    else Buffer := AnsiChar($00);
  end;

  Buffer := Buffer + WordToAnsiStringR(Minute) + WordToAnsiStringR(Count) + WordToAnsiStringR(Term);

  Result := TransmitCommand($B, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetBox(Value: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  if Value then Buffer := AnsiChar($01)
  else Buffer := AnsiChar($00);

  Result := TransmitCommand($0C, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetBoxLocType(LocType: TLocType): Integer;
var
  Buffer: AnsiString;
begin
  case LocType of
    ltBottom: Buffer := AnsiChar($00);
    ltTop: Buffer := AnsiChar($01);
  end;

  Result := TransmitCommand($0D, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetScrollSpeed(Speed: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Speed);

  Result := TransmitCommand($0E, Buffer, Length(Buffer));
end;

end.
