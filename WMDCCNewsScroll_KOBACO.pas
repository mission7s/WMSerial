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

    procedure PortStatusEvent(ABuffer: String);
    procedure ScrollMoveEnabledEvent(ABuffer: String);
  protected
    procedure GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: String); override;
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
  Buffer: String;
begin
  Result := D_FALSE;

  if DCCSerial <> nil then
  begin
    Buffer := Chr(FDeviceID) + DataBuf;
    Result := DCCSerial.TransmitCommand($A0, $00, Cmd, Buffer, Length(Buffer));
  end;
  FLastResult := Result;
end;

procedure TWMDCCNewsScroll.GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: String);

  function GetPortStatus(ABuffer: String): TPortStatus;
  begin
    ZeroMemory(@Result, SizeOf(TPortStatus));

    Result.Play   := (Ord(ABuffer[1]) and $01) > 0;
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

    Result.AutoScrollMin    := PCharToWordR(@ABuffer[12]);
    Result.AutoScrollCount  := PCharToWordR(@ABuffer[14]);
    Result.AutoScrollTerm   := PCharToWordR(@ABuffer[16]);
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
    if Ord(ABuffer[1]) <> 0 then FLastErrorCode := PCharToInt(@ABuffer[2])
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

procedure TWMDCCNewsScroll.PortStatusEvent(ABuffer: String);
begin
  ZeroMemory(@FPortStatus, SizeOf(TPortStatus));

  FPortStatus.Play   := (Ord(ABuffer[1]) and $01) > 0;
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

  FPortStatus.AutoScrollMin    := PCharToWordR(@ABuffer[12]);
  FPortStatus.AutoScrollCount  := PCharToWordR(@ABuffer[14]);
  FPortStatus.AutoScrollTerm   := PCharToWordR(@ABuffer[16]);
end;

procedure TWMDCCNewsScroll.ScrollMoveEnabledEvent(ABuffer: String);
begin
  FLastErrorCode      := Ord(ABuffer[1]);
  FScrollMoveEnabled  := (Ord(ABuffer[2]) and $01) > 0;
end;

{ 접속관련 }

function TWMDCCNewsScroll.ConnectNewsScroll: Integer;
var
  Buffer: String;
begin
  Buffer := Chr($01);
  Result := TransmitCommand($04, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.DisconnectNewsScroll: Integer;
var
  Buffer: String;
begin
  Buffer := Chr($00);
  Result := TransmitCommand($04, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.GetPortStatus: Integer;
var
  Buffer: String;
begin
  ZeroMemory(@FPortStatus, SizeOf(TPortStatus));

  Buffer := Chr($01);
  Result := TransmitCommand($04, Buffer, Length(Buffer));
end;

{ 템플릿 데이터 관련 }

function TWMDCCNewsScroll.SetTempleteName(TempleteName: String): Integer;
var
  Buffer: String;
begin
  Buffer := TempleteName;
  Result := TransmitCommand($20, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetTempleteData(TempleteData: String): Integer;
var
  Buffer: String;
begin
  Buffer := TempleteData;
  Result := TransmitCommand($21, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetPage(PageNumber: Integer): Integer;
var
  Buffer: String;
begin
  // Page Number range of 0..127
  Buffer := Chr(PageNumber + 128);
  Result := TransmitCommand($22, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.OpenTemplete: Integer;
var
  Buffer: String;
begin
  Buffer := Chr($01);
  Result := TransmitCommand($23, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.CloseTemplete: Integer;
var
  Buffer: String;
begin
  Buffer := Chr($00);
  Result := TransmitCommand($23, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.ContinueTempleteData(TempleteData: String): Integer;
var
  Buffer: String;
begin
  Buffer := TempleteData;
  Result := TransmitCommand($24, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.FinishTempleteData(TempleteData: String): Integer;
var
  Buffer: String;
begin
  Buffer := TempleteData;
  Result := TransmitCommand($25, Buffer, Length(Buffer));
end;

{ 송출 제어 관련 }

function TWMDCCNewsScroll.PlayScroll(Scroll, Logo, Clock: Boolean): Integer;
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

function TWMDCCNewsScroll.StopScroll(Scroll, Logo, Clock: Boolean): Integer;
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

function TWMDCCNewsScroll.PlayCut: Integer;
var
  Buffer: String;
begin
  Buffer := Chr($01);

  Result := TransmitCommand($10, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.StopCut: Integer;
var
  Buffer: String;
begin
  Buffer := Chr($00);

  Result := TransmitCommand($10, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.PlayCutAll: Integer;
var
  Buffer: String;
begin
  Buffer := Chr($01);

  Result := TransmitCommand($12, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetScroll(Value: Boolean): Integer;
var
  Buffer: String;
begin
  if Value then Buffer := Chr($01)
  else Buffer := Chr($00);

  Result := TransmitCommand($06, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetLogo(Value: Boolean): Integer;
var
  Buffer: String;
begin
  if Value then Buffer := Chr($01)
  else Buffer := Chr($00);

  Result := TransmitCommand($07, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetColck(Value: Boolean): Integer;
var
  Buffer: String;
begin
  if Value then Buffer := Chr($01)
  else Buffer := Chr($00);

  Result := TransmitCommand($08, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetScrollLocType(LocType: TLocType): Integer;
var
  Buffer: String;
begin
  FScrollMoveEnabled := False;

  case LocType of
    ltBottom: Buffer := Chr($00);
    ltTop: Buffer := Chr($01);
  end;

  Result := TransmitCommand($09, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetAutoScroll(Value: Boolean): Integer;
var
  Buffer: String;
begin
  if Value then Buffer := Chr($01)
  else Buffer := Chr($00);

  Result := TransmitCommand($0A, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetAutoScrollMode(ScrollMode: TScrollMode; Minute, Count, Term: Word): Integer;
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

function TWMDCCNewsScroll.SetBox(Value: Boolean): Integer;
var
  Buffer: String;
begin
  if Value then Buffer := Chr($01)
  else Buffer := Chr($00);

  Result := TransmitCommand($0C, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetBoxLocType(LocType: TLocType): Integer;
var
  Buffer: String;
begin
  case LocType of
    ltBottom: Buffer := Chr($00);
    ltTop: Buffer := Chr($01);
  end;

  Result := TransmitCommand($0D, Buffer, Length(Buffer));
end;

function TWMDCCNewsScroll.SetScrollSpeed(Speed: Byte): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Speed);

  Result := TransmitCommand($0E, Buffer, Length(Buffer));
end;

end.
