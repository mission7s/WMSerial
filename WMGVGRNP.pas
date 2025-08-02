unit WMGVGRNP;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, SyncObjs,
  WMSerial;

const
  // Nak Received, Error Bit
  GVGRNP_NAK_UNRECOGNIZED_COMMAND = $01;      // !E01 - Unrecognized Command
  GVGRNP_NAK_OUTPUT_BIG_INVALID_FORMAT = $02; // !E02 - Output Number too big or Invalid Format
  GVGRNP_NAK_LEVEL_BIG_INVALID_FORMAT = $04;  // !E04 - Level Number too big or Invalid Format
  GVGRNP_NAK_INPUT_BIG_INVALID_FORMAT = $07;  // !E07 - Input Number too big or Invalid Format
  GVGRNP_NAK_OUTPUT_NUMBER_REQUIRED = $12;    // !E12 - Output Number Required
  GVGRNP_NAK_INPUT_NUMBER_REQUIRED = $13;     // !E13 - Input Number Required
  GVGRNP_NAK_OUTPUT_PROTECTED = $75;          // !E75 - Output Protected from Change to a Different Input

type
  TMatrix = record
    Level: Integer;
    XptOut: Integer;
    XptIn: Integer;
    Protect: Boolean;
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

  TWMGVGRNP = class(TWMSerial)
  private
    { Private declarations }
    FCaption: String;
    FDeviceID: Word;
    FLastCmd: String;
    FLastDataSize: Integer;

    FLevelCount: Word;
    FXptOutCount: Word;
    FMatrixList: TList;
    FCriticalSection: TCriticalSection;

    function GetXptInput(ALevel, AXptOut: Integer): Integer;
    function GetProtected(ALevel, AXptOut: Integer): Boolean;

    procedure SetCaption(AValue: String);
    procedure SetDeviceID(AValue: Word);
    procedure SetLevelCount(AValue: Word);
    procedure SetXptOutCount(AValue: Word);

    procedure SetXptInput(ALevel, AXptOut, AXptIn: Integer);
    procedure SetProtected(ALevel, AXptOut: Integer; AProtected: Boolean);

    procedure ClearMatrixList;

    function SendCommand(Cmd: String; DataBuf: String; DataSize: Integer): Integer;
  protected
    { Protected declarations }
    procedure DataEvent; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    function TransmitCommand(Cmd: String; DataBuf: String; DataSize: Integer): Integer;

    // Take Input
    function TakeInput(Output, Input: Integer; Level: Integer = -1): Integer;                                       // TIN

    // Display Inputs in use
    function DisplayInputsInUse(OutputFrom: Integer = -1; OutputTo: Integer = -1; Level: Integer = -1): Integer;    // DIN

    // Protected Outputs
    function DisplayProtectedOutputs(Output: Integer = -1): Integer;                                                // DPO

    // Set Protected Outputs
    function SetProtectedOutputs(Output: Integer): Integer;                                                         // SPO

    // Clear Protected Outputs
    function ClearProtectedOutputs(Output: Integer): Integer;                                                       // CPO

    property MatrixXpt[ALevel, AXptOut: Integer]: Integer read GetXptInput write SetXptInput;
    property MatrixProtected[ALevel, AXptOut: Integer]: Boolean read GetProtected write SetProtected;
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property DeviceID: Word read FDeviceID write SetDeviceID;
    property LevelCount: Word read FLevelCount write SetLevelCount;
    property XptOutCount: Word read FXptOutCount write SetXptOutCount;
  end;

implementation

uses Math;

{ TWMGVGRNP }

constructor TWMGVGRNP.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FLastCmd := '';

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;

  FMatrixList := TList.Create;

//  if SyncMode then OnDataEvent := DataEvent;
end;

destructor TWMGVGRNP.Destroy;
begin
  ClearMatrixList;
  FreeAndNil(FMatrixList);

  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

function TWMGVGRNP.GetXptInput(ALevel, AXptOut: Integer): Integer;
var
  I: Integer;
  M: PMatrix;
begin
  Result := -1;
  for I := 0 to FMatrixList.Count - 1 do
  begin
    M := FMatrixList[I];
    if (M^.Level = ALevel) and (M^.XptOut = AXptOut) then
    begin
      Result := M^.XptIn;
      break;
    end;
  end;
end;

function TWMGVGRNP.GetProtected(ALevel, AXptOut: Integer): Boolean;
var
  I: Integer;
  M: PMatrix;
begin
  Result := False;
  for I := 0 to FMatrixList.Count - 1 do
  begin
    M := FMatrixList[I];
    if (M^.Level = ALevel) and (M^.XptOut = AXptOut) then
    begin
      Result := M^.Protect;
      break;
    end;
  end;
end;

procedure TWMGVGRNP.SetXptInput(ALevel, AXptOut, AXptIn: Integer);
var
  I: Integer;
  M: PMatrix;
begin
  M := nil;
  for I := 0 to FMatrixList.Count - 1 do
  begin
    M := FMatrixList[I];
    if (M^.Level = ALevel) and (M^.XptOut = AXptOut) then
    begin
      M^.XptIn := AXptIn;
      break;
    end;
  end;
end;

procedure TWMGVGRNP.SetProtected(ALevel, AXptOut: Integer; AProtected: Boolean);
var
  I: Integer;
  M: PMatrix;
begin
  M := nil;
  for I := 0 to FMatrixList.Count - 1 do
  begin
    M := FMatrixList[I];
    if (M^.Level = ALevel) and (M^.XptOut = AXptOut) then
    begin
      M^.Protect := AProtected;
      break;
    end;
  end;
end;

procedure TWMGVGRNP.ClearMatrixList;
var
  I: Integer;
begin
  for I := 0 to FMatrixList.Count - 1 do
    Dispose(FMatrixList[I]);
  FMatrixList.Clear;
end;

procedure TWMGVGRNP.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMGVGRNP.SetDeviceID(AValue: Word);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

procedure TWMGVGRNP.SetLevelCount(AValue: Word);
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
      M^.Level    := I;
      M^.XptOut   := J;
      M^.XptIn    := -1;
      M^.Protect  := False;
      FMatrixList.Add(M);
    end;
  end;
end;

procedure TWMGVGRNP.SetXptOutCount(AValue: Word);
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
      M^.Level    := I;
      M^.XptOut   := J;
      M^.XptIn    := -1;
      M^.Protect  := False;
      FMatrixList.Add(M);
    end;
  end;
end;

function TWMGVGRNP.SendCommand(Cmd: String; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: AnsiString;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  Buffer := Cmd + DataBuf + Chr($0D);

  ErrCnt := 0;
  while ErrCnt < MAX_RETRY do
  begin
    if SendData(Pointer(Buffer), DataSize + Length(Cmd) + 1) = D_FALSE then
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

function TWMGVGRNP.TransmitCommand(Cmd: String; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  ResetEvent(FSyncMsgEvent);
  FReceivedBuffer := '';
  FReceivedData := '';

  FLastCmd := Cmd;
  FLastDataSize := DataSize + Length(Cmd) + 1;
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

procedure TWMGVGRNP.DataEvent;
var
  I, J, N, Level, XptOut, XptIn: Integer;
  ByteCount: Integer;
  ReceivedStrings, SubStrings: TStrings;
  ErrorString: String;
begin
  inherited;
  FLastResult := D_FALSE;

  Level  := -1;
  XptOut := -1;
  XptIn  := -1;

  if Length(FReceivedBuffer) < 1 then exit;

  FReceivedData := System.Copy(FReceivedBuffer, FLastDataSize + 1, Length(FReceivedBuffer) - FLastDataSize - 1);
  if Ord(FReceivedData[2]) = $21 then
  begin
    ErrorString := System.Copy(FReceivedData, 3, 2);
    if ErrorString = 'E01' then FLastResult := GVGRNP_NAK_UNRECOGNIZED_COMMAND
    else if ErrorString = 'E02' then FLastResult := GVGRNP_NAK_OUTPUT_BIG_INVALID_FORMAT
    else if ErrorString = 'E04' then FLastResult := GVGRNP_NAK_LEVEL_BIG_INVALID_FORMAT
    else if ErrorString = 'E07' then FLastResult := GVGRNP_NAK_INPUT_BIG_INVALID_FORMAT
    else if ErrorString = 'E12' then FLastResult := GVGRNP_NAK_OUTPUT_NUMBER_REQUIRED
    else if ErrorString = 'E13' then FLastResult := GVGRNP_NAK_INPUT_NUMBER_REQUIRED
    else if ErrorString = 'E75' then FLastResult := GVGRNP_NAK_OUTPUT_PROTECTED
    else FLastResult := E_NAK_IGNORED;
//    ShowMessage(ErrorString);
  end
  else
  begin
    ReceivedStrings := TStringList.Create;
    try
      ExtractStrings([Chr($0A)], [' '], PChar(FReceivedData), ReceivedStrings);
  //      ShowMessage(FReceivedBuffer);
  //      ShowMessage(IntToStr(ReceivedStrings.Count));
      for I := 0 to ReceivedStrings.Count - 1 do
      begin
  //        ShowMessage(ReceivedStrings[I]);
        SubStrings := TStringList.Create;
        try
          ExtractStrings([' '], [' '], PChar(ReceivedStrings[I]), SubStrings);
  //          ShowMessage(IntToStr(SubStrings.Count));

          Level   := -1;
          XptOut  := -1;
          XptIn   := -1;
          for J := 0 to SubStrings.Count - 1 do
          begin
  //            Form1.Memo1.Lines.Add(SubStrings[J]);
  //            ShowMessage(SubStrings[J]);
            if J = 0 then
              try
                XptOut := StrToInt(Copy(SubStrings[J], 1, 3));
              except
              end
            else
            begin
              if (Uppercase(FLastCmd) = 'DIN') or
                 (Uppercase(FLastCmd) = 'TIN') then
              begin
                // Description Display Inputs in use.
                Level := J - 1;
                try
                  XptIn := StrToInt(SubStrings[J]);
                except
                end;

                if (Level >= 0) and (Level < LevelCount) and
                  (XptOut >= 0) and (XptOut < XptOutCount) then
                  MatrixXpt[Level, XptOut] := XptIn;
              end
              else if (Uppercase(FLastCmd) = 'DPO') or
                      (Uppercase(FLastCmd) = 'SPO') then
              begin
                for N := 1 to Length(SubStrings[J]) do
                begin
                  Level := N - 1;
  //            ShowMessage(IntToStr(Level));
                if (Level >= 0) and (Level < LevelCount) and
                   (XptOut >= 0) and (XptOut < XptOutCount) then
                    MatrixProtected[Level, XptOut] := (SubStrings[J][N] = '1');
                end;
              end;
            end;
          end;
        finally
          FreeAndNil(SubStrings);
        end;
      end;
    finally
      FreeAndNil(ReceivedStrings);
    end;

  {  for I := 0 to LevelCount - 1 do
    begin
      for J := 0 to XptOutCount - 1 do
      begin
        ShowMessage(Format('Level = %d, OutPut = %d, InPut = %d', [I, J, MatrixXpt[I, J]]));//, MatrixProtected[I, J]]));
      end;
    end; }
    FLastResult := D_OK;
  end;
  SetEvent(FSyncMsgEvent);
  FReceivedBuffer := '';
  exit;
{    if FLast

  // Invalid header
//  if (Ord(FReceivedBuffer[1]) and $F0) < $80 then exit;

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
          MatrixList[Level, XptOut] := XptIn;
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
            MatrixList[Level, XptOut] := XptIn;
        end;
      end;
    end;
  end; }
  FReceivedData := System.Copy(FReceivedBuffer, 1, 3);//ByteCount);
  FLastResult := D_OK;

  SetEvent(FSyncMsgEvent);
  FReceivedBuffer := '';
end;

// Take Input
function TWMGVGRNP.TakeInput(Output, Input: Integer; Level: Integer = -1): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := Format('%d,%d,', [OutPut, InPut]);
  if Level >= 0 then Buffer := Buffer + Format('%d', [Level]);

  Result := TransmitCommand('TIN', Buffer, Length(Buffer));
end;

// Display Inputs in use
function TWMGVGRNP.DisplayInputsInUse(OutputFrom: Integer = -1; OutputTo: Integer = -1; Level: Integer = -1): Integer;
var
  Buffer: AnsiString;
begin
  if OutputFrom >= 0 then Buffer := Format('%d,', [OutputFrom])
  else Buffer := ',';
  if OutputTo >= 0 then Buffer := Buffer + Format('%d,', [OutputTo])
  else Buffer := Buffer + ',';

  if Level >= 0 then Buffer := Buffer + Format('%d', [Level]);

  Result := TransmitCommand('DIN', Buffer, Length(Buffer));
end;

// Protected Outputs
function TWMGVGRNP.DisplayProtectedOutputs(Output: Integer = -1): Integer;
var
  Buffer: AnsiString;
begin
  if Output >= 0 then Buffer := Format('%d', [Output]);

  Result := TransmitCommand('DPO', Buffer, Length(Buffer));
end;

// Set Protected Outputs
function TWMGVGRNP.SetProtectedOutputs(Output: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := Format('%d', [Output]);

  Result := TransmitCommand('SPO', Buffer, Length(Buffer));
end;

// Clear Protected Outputs
function TWMGVGRNP.ClearProtectedOutputs(Output: Integer): Integer;                                                      
var
  Buffer: AnsiString;
begin
  Buffer := Format('%d', [Output]);

  Result := TransmitCommand('CPO', Buffer, Length(Buffer));
end;

end.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            
