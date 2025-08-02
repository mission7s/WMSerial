unit WMDCCMatrox;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, SyncObjs,
  WMSerial, WMDCCTools, WMMatrox;

type
//  TOnTimeCodeChanged = procedure(Sender: TComponent; TC: String) of object;
//  TOnStatusChanged = procedure(Sender: TComponent; PortNumber: Integer; PortStateStatus: TPortStateStatus) of object;

  TWMDCCMatrox = class(TWMDCCClient)
  private
    { Private declarations }
    FPortStatus: TMtxPortStatus;
    FCurrentFrame: LongInt;
    FFrameCount: LongInt;
    function TransmitCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;

    procedure PortStatusEvent(ABuffer: AnsiString);
    procedure PositionRequestEvent(ABuffer: AnsiString);
  protected
    procedure GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: AnsiString); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    // Immdiate Commands (0X80.10)
    function Stop: Integer;                     // 0X10.00
    function Play: Integer;                     // 0X10.01
    function Rec: Integer;                      // 0X10.02
    function Pause: Integer;                    // 0X10.04

    // Preset/Select Commands (0X80.20)
    function RecordCue(FileName, DurationTC: String): Integer;                  // 0X20.00
    function PlayCue(FileName: String): Integer;                                // 0X20.01
    function RecordCueWithData(FileName, StartTC, DurationTC: String): Integer; // 0X20.02
    function PlayCueWithData(FileName, StartTC, DurationTC: String): Integer;   // 0X20.03

    // Query Control (0X80.30)
    function GetPortStatus: Integer;          // 0X30.00
    function GetPositionFrame: Integer;       // 0X30.01
    function GetFrameCount: Integer;          // 0X30.02

    property PortStatus: TMtxPortStatus read FPortStatus;
    property CurrentFrame: LongInt read FCurrentFrame;
    property FrameCount: LongInt read FFrameCount;

    property LastResult;
    property LastErrorCode;
  published
    { Published declarations }
    property DCCSerial;
    property DeviceID;
  end;

implementation

uses Math;

{ TWMDCCMatrox }

{ TWMDCCMatrox }

constructor TWMDCCMatrox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
end;

destructor TWMDCCMatrox.Destroy;
begin
  inherited Destroy;
end;

function TWMDCCMatrox.TransmitCommand(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;

  if DCCSerial <> nil then
  begin
    Buffer := AnsiChar(FDeviceID) + DataBuf;
    Result := DCCSerial.TransmitCommand($80, Cmd1, Cmd2, Buffer, Length(Buffer));
  end;
  FLastResult := Result;
end;

procedure TWMDCCMatrox.GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: AnsiString);

  function GetFrame(ABuffer: AnsiString): LongInt;
  begin
    Result := PAnsiCharToInt(@ABuffer[1]);
  end;

  function GetPortStatus(ABuffer: AnsiString): TMtxPortStatus;
  begin
    ZeroMemory(@Result, SizeOf(TMtxPortStatus));
    Result := TMtxPortStatus(Ord(ABuffer[1]));
  end;
begin
  inherited;

  if ABuffer = '' then exit;

  // Matrox Event
  if (ACmd1 = $00) and (ACmd2 = $60) then
  begin
    case ACmd3 of
      $01:  // Time Code Changed
        begin
//          TC := GetTC(ABuffer);
//          if Assigned(FOnTimeCodeChanged) then FOnTimeCodeChanged(Self, TC);
          FCurrentFrame := GetFrame(ABuffer);
        end;
      $02:  // Status Sense Changed
        begin
//          PortStateStatus := GetPortStatus(ABuffer);
//          if Assigned(FOnStatusChanged) then FOnStatusChanged(Self, FPortNumber, PortStateStatus);
          FPortStatus := GetPortStatus(ABuffer);
        end;
    end;
    exit;
  end;

  if ACmd1 <> $80 then exit;

  if (ACmd2 in [$10, $20]) and not ((ACmd2 = $00) and (ACmd3 <> $11)) then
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
end;

procedure TWMDCCMatrox.PortStatusEvent(ABuffer: AnsiString);
begin
  FPortStatus := TMtxPortStatus(Ord(ABuffer[1]));
end;

procedure TWMDCCMatrox.PositionRequestEvent(ABuffer: AnsiString);
begin
  FCurrentFrame := PAnsiCharToInt(@ABuffer[1]);
end;

{ Immediate Command 1X.XX }

function TWMDCCMatrox.Stop: Integer;
begin
  Result := TransmitCommand($10, $00, '', 0);
end;

function TWMDCCMatrox.Play: Integer;
begin
  Result := TransmitCommand($10, $01, '', 0);
end;

function TWMDCCMatrox.Rec: Integer;
begin
  Result := TransmitCommand($10, $02, '', 0);
end;

function TWMDCCMatrox.Pause: Integer;
begin
  Result := TransmitCommand($10, $04, '', 0);
end;

{ Preset/Select Commands }

function TWMDCCMatrox.RecordCue(FileName, DurationTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := AnsiChar(Length(FileName)) + FileName;

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($20, $00, Buffer, Length(Buffer));
end;

function TWMDCCMatrox.PlayCue(FileName: String): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Length(FileName)) + FileName;

  Result := TransmitCommand($20, $01, Buffer, Length(Buffer));
end;

function TWMDCCMatrox.RecordCueWithData(FileName, StartTC, DurationTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := AnsiChar(Length(FileName)) + FileName;

  DecodeTimeCode(StartTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($20, $02, Buffer, Length(Buffer));
end;

function TWMDCCMatrox.PlayCueWithData(FileName, StartTC, DurationTC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  Buffer := AnsiChar(Length(FileName)) + FileName;

  DecodeTimeCode(StartTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($20, $03, Buffer, Length(Buffer));
end;

// Query Control 0X30
function TWMDCCMatrox.GetPortStatus: Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@FPortStatus, SizeOf(TMtxPortStatus));

  Buffer := '';
  Result := TransmitCommand($30, $00, Buffer, Length(Buffer));
end;

function TWMDCCMatrox.GetPositionFrame: Integer;
var
  Buffer: AnsiString;
begin
  FCurrentFrame := 0;

  Buffer := '';
  Result := TransmitCommand($30, $01, Buffer, Length(Buffer));
end;

function TWMDCCMatrox.GetFrameCount: Integer;
var
  Buffer: AnsiString;
begin
  FFrameCount := 0;

  Buffer := '';
  Result := TransmitCommand($30, $02, Buffer, Length(Buffer));
end;

end.
