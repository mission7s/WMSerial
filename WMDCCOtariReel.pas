unit WMDCCOtariReel;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, SyncObjs,
  WMSerial, WMDCCTools, WMSonyVCR;

type
  TWMDCCOtariReel = class(TWMDCCClient)
  private
    { Private declarations }
    function TransmitCommand(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
  protected
    procedure GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: AnsiString); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    // Stand By 0X90.24.01
    function StandByOn1: Integer;
    function StandByOn2: Integer;
    function StandByOn3: Integer;

    // Control 0X90.23.01
    function Stop: Integer;
    function Play: Integer;
    function Rec: Integer;
    function FastFWD: Integer;
    function Rewind: Integer;

    property LastResult;
    property LastErrorCode;
  published
    { Published declarations }
    property DCCSerial;
    property DeviceID;
  end;

implementation

{ TWMDCCOtariReel }

constructor TWMDCCOtariReel.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
end;

destructor TWMDCCOtariReel.Destroy;
begin
  inherited Destroy;
end;

function TWMDCCOtariReel.TransmitCommand(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;

  if DCCSerial <> nil then
  begin
    Buffer := AnsiChar(FDeviceID) + DataBuf;
    Result := DCCSerial.TransmitCommand($90, Cmd1, Cmd2, Buffer, Length(Buffer));
  end;  
  FLastResult := Result;
end;

procedure TWMDCCOtariReel.GenerateEvent(ACmd1, ACmd2, ACmd3: Byte; ABuffer: AnsiString);
var
  DataSize: Integer;
  DropFrame: Boolean;
  TC, UB: String;
  StatusSense: TStatusSense;
begin
  inherited;

  if ABuffer = '' then exit;

  if ACmd1 <> $90 then exit;

  FLastResult := Ord(ABuffer[1]);
  if Ord(ABuffer[1]) <> D_OK then FLastErrorCode := PAnsiCharToInt(@ABuffer[2])
  else FLastErrorCode := 0;
end;

{ Stand By }

function TWMDCCOtariReel.StandByOn1: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($00, $01, Buffer, Length(Buffer));
end;

function TWMDCCOtariReel.StandByOn2: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($00, $02, Buffer, Length(Buffer));
end;

function TWMDCCOtariReel.StandByOn3: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($00, $03, Buffer, Length(Buffer));
end;

{ Control }

function TWMDCCOtariReel.Stop: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($10, $01, Buffer, Length(Buffer));
end;

function TWMDCCOtariReel.Play: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($10, $02, Buffer, Length(Buffer));
end;

function TWMDCCOtariReel.Rec: Integer;
var
  Buffer: AnsiString;
begin
// 정의된것이 없음
{  Buffer := '';
  Result := TransmitCommand($10, $10, Buffer, Length(Buffer)); }
end;

function TWMDCCOtariReel.FastFWD: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($10, $03, Buffer, Length(Buffer));
end;

function TWMDCCOtariReel.Rewind: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($10, $04, Buffer, Length(Buffer));
end;

end.
