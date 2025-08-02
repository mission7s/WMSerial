unit WMVikinX;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, SyncObjs,
  WMSerial;

//const

type
  TMatrix = record
    Level: Integer;
    XptOut: Integer;
    XptIn: Integer;
  end;
  PMatrix = ^TMatrix;

  TRouterFormat = (
    rfAnalogueVideo = $000,
    rfSDSdiVideo    = $001,
    rfHDSdiVideo    = $002,
    rfAnalogueAudio = $008,
    rfAESAudio      = $009,
    rf422Ported     = $010,
    rf422Oriented   = $011
    );

  TWMVikinX = class(TWMSerial)
  private
    { Private declarations }
    FCaption: String;
    FDeviceID: Word;
    FLevelCount: Word;
    FXptOutCount: Word;
    FAudioMatrix: TList;
    FVideoMatrix: TList;
    FCriticalSection: TCriticalSection;

    function GetAudioXptInput(ALevel, AXptOut: Integer): Integer;
    function GetVideoXptInput(ALevel, AXptOut: Integer): Integer;

    procedure SetCaption(AValue: String);
    procedure SetDeviceID(AValue: Word);
    procedure SetLevelCount(AValue: Word);
    procedure SetXptOutCount(AValue: Word);

    procedure SetAudioXptInput(ALevel, AXptOut, AXptIn: Integer);
    procedure SetVideoXptInput(ALevel, AXptOut, AXptIn: Integer);

    procedure ClearAudioMatrix;
    procedure ClearVideoMatrix;

    function SendCommand(Cmd: Byte; DataBuf: String; DataSize: Integer): Integer;
  protected
    { Protected declarations }
    procedure DataEvent; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    function TransmitCommand(Cmd: Byte; DataBuf: String; DataSize: Integer): Integer;

    // Compact control
    function SetAudioXPoint(Address: Byte; var Output, Input: Byte): Integer;     // 0X9n
    function SetVideoXPoint(Address: Byte; Output, Input: Byte): Integer;         // 0XAn
    function GetXPointStatus(Address: Byte): Integer;                             // 0XCn

    // Sublime specific additions
    function GetAudioXPoint(Address: Byte; var Output, Input: Byte): Integer;                       // 0X8n
    function GetVideoXPoint(Address: Byte; var Output, Input: Byte): Integer;                       // 0XBn

    function OutputLocking(Address: Byte; Output: Byte; Ack, Request, AV: Byte; var Lock: Boolean): Integer; // 0XEn

    function RouterRequest(Address: Byte; DataType, AV: Byte; var HighInput, HighOutput, Disconnect: Byte; var Format: TRouterFormat): Integer;

    property AudioMatrix[ALevel, AXptOut: Integer]: Integer read GetAudioXptInput write SetAudioXptInput;
    property VideoMatrix[ALevel, AXptOut: Integer]: Integer read GetVideoXptInput write SetVideoXptInput;
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property DeviceID: Word read FDeviceID write SetDeviceID;
    property LevelCount: Word read FLevelCount write SetLevelCount;
    property XptOutCount: Word read FXptOutCount write SetXptOutCount;
  end;

implementation

{ TWMVikinX }

constructor TWMVikinX.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;

  FAudioMatrix := TList.Create;
  FVideoMatrix := TList.Create;

//  if SyncMode then OnDataEvent := DataEvent;
end;

destructor TWMVikinX.Destroy;
begin
  ClearAudioMatrix;
  FreeAndNil(FAudioMatrix);

  ClearVideoMatrix;
  FreeAndNil(FVideoMatrix);

  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

{procedure TWMVikinX.SetPortNumber(AValue: Integer);
begin
  if not (Abs(AValue) in [0..127]) then
  begin
    MessageDlg('Device ID must between 0 and 127 or between -127 and -1', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FPortNumber then FPortNumber := AValue;
end; }

function TWMVikinX.GetAudioXptInput(ALevel, AXptOut: Integer): Integer;
var
  I: Integer;
  M: PMatrix;
begin
  Result := -1;
  for I := 0 to FAudioMatrix.Count - 1 do
  begin
    M := FAudioMatrix[I];
    if (M^.Level = ALevel) and (M^.XptOut = AXptOut) then
    begin
      Result := M^.XptIn;
      break;
    end;
  end;
end;

function TWMVikinX.GetVideoXptInput(ALevel, AXptOut: Integer): Integer;
var
  I: Integer;
  M: PMatrix;
begin
  Result := -1;
  for I := 0 to FVideoMatrix.Count - 1 do
  begin
    M := FVideoMatrix[I];
    if (M^.Level = ALevel) and (M^.XptOut = AXptOut) then
    begin
      Result := M^.XptIn;
      break;
    end;
  end;
end;

procedure TWMVikinX.SetAudioXptInput(ALevel, AXptOut, AXptIn: Integer);
var
  I: Integer;
  M: PMatrix;
begin
  M := nil;
  for I := 0 to FAudioMatrix.Count - 1 do
  begin
    M := FAudioMatrix[I];
    if (M^.Level = ALevel) and (M^.XptOut = AXptOut) then
    begin
      M^.XptIn := AXptIn;
      break;
    end;
  end;
end;

procedure TWMVikinX.SetVideoXptInput(ALevel, AXptOut, AXptIn: Integer);
var
  I: Integer;
  M: PMatrix;
begin
  M := nil;
  for I := 0 to FVideoMatrix.Count - 1 do
  begin
    M := FVideoMatrix[I];
    if (M^.Level = ALevel) and (M^.XptOut = AXptOut) then
    begin
      M^.XptIn := AXptIn;
      break;
    end;
  end;
end;

procedure TWMVikinX.ClearAudioMatrix;
var
  I: Integer;
begin
  for I := 0 to FAudioMatrix.Count - 1 do
    Dispose(FAudioMatrix[I]);
  FAudioMatrix.Clear;
end;

procedure TWMVikinX.ClearVideoMatrix;
var
  I: Integer;
begin
  for I := 0 to FVideoMatrix.Count - 1 do
    Dispose(FVideoMatrix[I]);
  FVideoMatrix.Clear;
end;

procedure TWMVikinX.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMVikinX.SetDeviceID(AValue: Word);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

procedure TWMVikinX.SetLevelCount(AValue: Word);
var
  I, J: Integer;
  M: PMatrix;
begin
  FLevelCount := Avalue;

  for I := 0 to FLevelCount - 1 do
  begin
    for J := 0 to XptOutCount - 1 do
    begin
      M := New(PMatrix);
      M^.Level  := I;
      M^.XptOut := J;
      M^.XptIn  := -1;
      FAudioMatrix.Add(M);

      M := New(PMatrix);
      M^.Level  := I;
      M^.XptOut := J;
      M^.XptIn  := -1;
      FVideoMatrix.Add(M);
    end;
  end;
end;

procedure TWMVikinX.SetXptOutCount(AValue: Word);
var
  I, J: Integer;
  M: PMatrix;
begin
  FXptOutCount := Avalue;

  for I := 0 to LevelCount - 1 do
  begin
    for J := 0 to FXptOutCount - 1 do
    begin
      M := New(PMatrix);
      M^.Level  := I;
      M^.XptOut := J;
      M^.XptIn  := -1;
      FAudioMatrix.Add(M);

      M := New(PMatrix);
      M^.Level  := I;
      M^.XptOut := J;
      M^.XptIn  := -1;
      FVideoMatrix.Add(M);
    end;
  end;
end;

function TWMVikinX.SendCommand(Cmd: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: AnsiString;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  Buffer := Chr(Cmd) + DataBuf;

  ErrCnt := 0;
  while ErrCnt < MAX_RETRY do
  begin
    if SendData(Pointer(Buffer), DataSize + 1) = D_FALSE then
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

function TWMVikinX.TransmitCommand(Cmd: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  ResetEvent(FSyncMsgEvent);
  FReceivedBuffer := '';
  FReceivedData := '';

  FCriticalSection.Enter;
  try
    if SendCommand(Cmd, DataBuf, DataSize) = D_OK then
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

procedure TWMVikinX.DataEvent;
var
  I, Level, XptOut, XptIn: Integer;
  ByteCount: Integer;
begin
  inherited;
  FLastResult := D_FALSE;

  Level  := -1;
  XptOut := -1;
  XptIn  := -1;

  if Length(FReceivedBuffer) < 1 then exit;

  // Invalid header
  if (Ord(FReceivedBuffer[1]) and $F0) < $80 then exit;

  if ((Ord(FReceivedBuffer[1]) and $F0) = $90) or   // SetAudioXPoint
     ((Ord(FReceivedBuffer[1]) and $F0) = $A0) then // SetVideoXPoint
    ByteCount := 6
  else if ((Ord(FReceivedBuffer[1]) and $F0) = $80) or   // GetAudioXPoint
          ((Ord(FReceivedBuffer[1]) and $F0) = $B0) then // GetVideoXPoint
         ByteCount := 3
  else if ((Ord(FReceivedBuffer[1]) and $F0) = $C0) then // GetXPointStatus
  begin
    ByteCount := (XptOutCount * 3) + 2;
  end;

  if Length(FReceivedBuffer) < ByteCount then exit;

  if ((Ord(FReceivedBuffer[1]) and $F0) = $90) or   // SetAudioXPoint
     ((Ord(FReceivedBuffer[1]) and $F0) = $A0) then // SetVideoXPoint
  begin
    if ((Ord(FReceivedBuffer[4]) and $F0) = $80) or
       ((Ord(FReceivedBuffer[4]) and $F0) = $B0) then
    begin
      Level  := Ord(FReceivedBuffer[4]) and $0F;
      XptOut := Ord(FReceivedBuffer[5]) and $7F;
      XptIn  := Ord(FReceivedBuffer[6]) and $7F;

      if (Level >= 0) and (Level <= LevelCount - 1) and
         (XptOut >= 0) and (XptOut <= XptOutCount - 1) and (XptIn >= 0) then
      begin
        if ((Ord(FReceivedBuffer[1]) and $F0) = $90) or   // Audio
           ((Ord(FReceivedBuffer[1]) and $F0) = $80) then
          AudioMatrix[Level, XptOut] := XptIn
        else if ((Ord(FReceivedBuffer[1]) and $F0) = $A0) or   // Audio
                ((Ord(FReceivedBuffer[1]) and $F0) = $B0) then
          VideoMatrix[Level, XptOut] := XptIn;
      end;
    end
    else
    begin
      FReceivedBuffer := '';
      exit;
    end;
  end
  else
  begin
    if ((Ord(FReceivedBuffer[1]) and $F0) = $C0) then
      FReceivedBuffer := System.Copy(FReceivedBuffer, 3, Length(FReceivedBuffer));
    for I := 0 to (Length(FReceivedBuffer) div 3) - 1 do
    begin
      if ((Ord(FReceivedBuffer[I * 3 + 1]) and $F0) = $80) or
         ((Ord(FReceivedBuffer[I * 3 + 1]) and $F0) = $B0) then // GetVideoXPoint
      begin
        Level  := Ord(FReceivedBuffer[I * 3 + 1]) and $0F;
        XptOut := Ord(FReceivedBuffer[I * 3 + 2]) and $7F;
        XptIn  := Ord(FReceivedBuffer[I * 3 + 3]) and $7F;

        if (Level >= 0) and (Level <= LevelCount - 1) and
           (XptOut >= 0) and (XptOut <= XptOutCount - 1) and (XptIn >= 0) then
        begin
          if ((Ord(FReceivedBuffer[I * 3 + 1]) and $F0) = $90) or   // Audio
             ((Ord(FReceivedBuffer[I * 3 + 1]) and $F0) = $80) then
            AudioMatrix[Level, XptOut] := XptIn
          else if ((Ord(FReceivedBuffer[I * 3 + 1]) and $F0) = $A0) or   // Audio
                  ((Ord(FReceivedBuffer[I * 3 + 1]) and $F0) = $B0) then
            VideoMatrix[Level, XptOut] := XptIn;
        end;
      end;
    end;
  end;
  FReceivedData := System.Copy(FReceivedBuffer, 1, ByteCount);
  FLastResult := D_OK;

  SetEvent(FSyncMsgEvent);
  FReceivedBuffer := '';
end;

// Compact control
function TWMVikinX.SetAudioXPoint(Address: Byte; var Output, Input: Byte): Integer;
var
  Command: Byte;
  Buffer: AnsiString;
begin
  Command := $90 or (Address and $F);
  Buffer  := Chr(OutPut and $7F) + Chr(Input and $7F);
  Result := TransmitCommand(Command, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Output := Ord(FReceivedData[2]) and $7F;
    Input  := Ord(FReceivedData[3]) and $7F;
  end;
end;

function TWMVikinX.SetVideoXPoint(Address: Byte; Output, Input: Byte): Integer;
var
  Command: Byte;
  Buffer: AnsiString;
begin
  Command := $A0 or (Address and $F);
  Buffer  := Chr(OutPut and $7F) + Chr(Input and $7F);
  Result  := TransmitCommand(Command, Buffer, Length(Buffer));
end;

function TWMVikinX.GetXPointStatus(Address: Byte): Integer;
var
  Command: Byte;
  Buffer: AnsiString;
begin
  Command := $C0 or (Address and $F);
  Buffer  := Chr($00);
  Result := TransmitCommand(Command, Buffer, Length(Buffer));
end;

// Sublime specific additions
function TWMVikinX.GetAudioXPoint(Address: Byte; var Output, Input: Byte): Integer;
var
  Command: Byte;
  Buffer: AnsiString;
begin
  Command := $80 or (Address and $F);
  Buffer  := Chr(OutPut and $7F) + Chr(Input and $7F);
  Result := TransmitCommand(Command, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Output := Ord(FReceivedData[2]) and $7F;
    Input  := Ord(FReceivedData[3]) and $7F;
  end;
end;

function TWMVikinX.GetVideoXPoint(Address: Byte; var Output, Input: Byte): Integer;
var
  Command: Byte;
  Buffer: AnsiString;
begin
  Command := $B0 or (Address and $F);
  Buffer  := Chr(OutPut and $7F) + Chr(Input and $7F);
  Result := TransmitCommand(Command, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Output := Ord(FReceivedData[2]) and $7F;
    Input  := Ord(FReceivedData[3]) and $7F;
  end;
end;

function TWMVikinX.OutputLocking(Address: Byte; Output: Byte; Ack, Request, AV: Byte; var Lock: Boolean): Integer;
var
  Command: Byte;
  Data: Byte;
  Buffer: AnsiString;
begin
  Command := $E0 or (Address and $F);

  Data    := $00;
  Data    := Data or ((Ack and $01) shl 6) or
                     ((Request and $01) shl 5) or
                     ((AV and $01) shl 4);
  if Lock then Data := Data or $01;

  Buffer  := Chr(OutPut and $7F) + Chr(Data);

  Result := TransmitCommand(Command, Buffer, Length(Buffer));
  if (Result = D_OK) and (Ack = $01) then
  begin
    Lock := (Ord(FReceivedData[3]) and $01) = $01;
  end;
end;

function TWMVikinX.RouterRequest(Address: Byte; DataType, AV: Byte; var HighInput, HighOutput, Disconnect: Byte; var Format: TRouterFormat): Integer;
var
  Command: Byte;
  Data: Byte;
  Buffer: AnsiString;
begin
  Command := $DF;

  Data    := $00;
  Data    := Data or ((DataType and $03) shl 5) or
                     ((AV and $01) shl 4) or
                     (Address and $F);

  Buffer  := Chr(Data) + Chr($00);

  Result := TransmitCommand(Command, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    HighInput   := Ord(FReceivedData[3]);
    HighOutput  := Ord(FReceivedData[6]);
    Disconnect  := (Ord(FReceivedData[9]) shr 6) and $01;
    Format      := TRouterFormat(Ord(FReceivedData[9]) and $3F);
  end;
end;

end.
