unit WMGVGM2100;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, SyncObjs,
  WMSerial;

const
  // Nak Received, Error Bit
  GVGM2100_NAK_UNDEFINED  = $01;
  GVGM2100_NAK_SYNTAX     = $02;
  GVGM2100_NAK_CHECKSUM   = $04;
  GVGM2100_NAK_PARITY     = $10;
  GVGM2100_NAK_OVERRUN    = $20;
  GVGM2100_NAK_FRAMING    = $40;
  GVGM2100_NAK_TIMEOUT    = $80;

  // Classification of command
  CLASS_CMD               = $01;
  CLASS_QUERY             = $02;
  CLASS_STATUS            = $03;
  CLASS_SUBSCRIPTION      = $04;

  // Crosspoint
  BREAK_NOCHANGE = $00;

  // Over Select
  OVER_CLEAROVER = $00;

  // Over Ratio
  OVER_RATIO_FULLPGM  = 0;
  OVER_RATIO_FULLOVER = 100;

type
  TNextType = (
    ntUnKnown     = $00,
    ntBackground  = $01,
    ntKey         = $02,
    ntBoth        = $03
    );

  TTriggerMod = record
    StartVideo: Boolean;
    StartAudio: Boolean;
    InhibitStartRelays: Boolean;
    ZeroPreroll: Boolean;
  end;

  TTransitionType = (
    ttUnKnown     = $00,
    ttTake        = $01,
    ttFadeFade    = $02,
    ttTakeFade    = $03,
    ttMix         = $04,
    ttFadeTake    = $05,
    ttWipe        = $06
    );

  TRateType = (
    rtRate        = $00,
    rtSlow        = $01,
    rtMidium      = $02,
    rtFast        = $03,
    rtNoRate      = $04
    );

  TVideoStatus = (
    vsUnKnown         = $00,
    vsQuiescent       = $01,
    vsPreroll         = $02,
    vsTransitional    = $03,
    vsFadingToBlack   = $04,
    vsFadingFromBlack = $05,
    vsInBlack         = $06
    );

  TAudioStatus = (
    asUnKnown           = $00,
    asQuiescent         = $01,
    asPreroll           = $02,
    asTransitional      = $03,
    asFadingToSilent    = $04,
    asFadingFromSilent  = $05,
    asInSilent          = $06
    );

  THoldType = (
    htHoldOff = $00,
    htHoldOn  = $01
    );

  TBusType = record
    ProgramBus: Boolean;
    PresetBus: Boolean;
    AudioProcessor1: Boolean;
    AudioProcessor2: Boolean;
    AudioProcessor3: Boolean;
    AudioProcessor4: Boolean;
    Aux1: Boolean;
    Aux2: Boolean;
    Aux3: Boolean;
    Aux4: Boolean;
  end;

  TBreakAway = (
    baUnKnown     = $00,
    baBreakVideo  = $01,
    baBreakAudio  = $02
    );

  TSqueezeBack = (
    sbNoChange    = $00,
    sbUpperRight  = $01,
    sbUpperLeft   = $02,
    sbLowerRight  = $03,
    sbLowerLeft   = $04
    );

  TAudioMode = (
    amNoChange    = $00,
    amStereo      = $01,
    amLeftMono    = $02,
    amRightMono   = $03
    );

  TPhaseReverse = (
    prNomal         = $00,
    prPhaseReverse  = $01
    );

  TWipePattern = (
    wpVertical    = $00,
    wpHorizental  = $10,
    wpBottom      = $04,
    wpTop         = $14
    );

  TKeyerSelect = record
    Keyer1: Boolean;
    Keyer2: Boolean;
    Keyer3: Boolean;
    Keyer4: Boolean;
    SqueezeBack: Boolean;
  end;

  TKeyerStatus = (
    ksOffAir      = $00,
    ksOnAir       = $01
    );

  TErrorCode = (
    ecNoError,
    ecCheckSumError,
    ecCommandError,
    ecBitFieldError,
    ecSelectionError,
    ecRangeError,
    ecFeatureError,
    ecInstallError,
    ecInternalError,
    ecAutoDisabled,
    ecOtherError
    );

  TExternalMode = (
    emSelf = $00,
    emExternal = $01
    );

  TVideoMode = (
    vmMatte = $00,
    vmVideo = $02
    );

  TLinearMode = (
    lmLinear = $00,
    lmLuminance = $10
    );

  TKeyModifier = record
    ExternalMode: TExternalMode;
    VideoMode: TVideoMode;
    Boder: Boolean;
    Shadow: Boolean;
    LinearMode: TLinearMode;
  end;

  TAllStopOption = record
    CutToFinal: Boolean;
    SetToBackground: Boolean;
    AllRemoved: Boolean;
    ChangeProgramAndBlack: Boolean;
  end;

  TKeyStatus = record
    Keyer1: TKeyerStatus;
    Keyer2: TKeyerStatus;
    Keyer3: TKeyerStatus;
    Keyer4: TKeyerStatus;
    SqueezeBack: TKeyerStatus;
  end;

  TOnConnectChanged = procedure(Sender: TComponent; AConnected: Boolean) of object;
//  TOnTimeCodeChanged = procedure(Sender: TComponent; ATC: String) of object;
  TOnStatusChanged = procedure(Sender: TComponent; AKeyStatus: TKeyStatus) of object;

  TStatusThread = class;

  TWMGVGM2100 = class(TWMSerial)
  private
    { Private declarations }
    FStatusThread: TStatusThread;

    FCaption: String;
    FDeviceID: Word;
    FCriticalSection: TCriticalSection;

    FKeyStatus: TKeyStatus;
    FConnected: Boolean;
    FAutoStatus: Boolean;

    FOnConnectChanged: TOnConnectChanged;
//    FOnTimeCodeChanged: TOnTimeCodeChanged;
    FOnStatusChanged: TOnStatusChanged;

    procedure SetCaption(AValue: String);
    procedure SetDeviceID(AValue: Word);
    procedure SetAutoStatus(AValue: Boolean);

    function SendCommand(CommandClass, CommandType: Byte; DataBuf: String; DataSize: Integer): Integer;
  protected
    { Protected declarations }
    procedure DataEvent; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    function CheckSum(AValue: AnsiString): Boolean;
    function TransmitStatus(CommandClass, CommandType: Byte; DataBuf: String; DataSize: Integer): Integer;
    function TransmitCommand(CommandClass, CommandType: Byte; DataBuf: String; DataSize: Integer): Integer;
    function ConvertTC(TC: String; DecementDisplay: Boolean): String;

    // Keyer control
    // Next transition
    function SetTxNext(Next: TNextType): Integer;                               // 0X01.01
    function GetTxNext(var Next: TNextType): Integer;                           // 0X02.01

    // Start transition
    function SetTxStart(Trigger: TTriggerMod): Integer;          // 0X01.02
//    function GetTxStart(var Trigger: TTriggerMod): Integer;  // 0X02.02

    // Select transition type
    function SetTxType(Transition: TTransitionType): Integer;                                       // 0X01.03
    function GetTxType(var Transition: TTransitionType): Integer;                                   // 0X02.03

    // Select transition rate
    function SetTxRate(RateType: TRateType; Rate: Word): Integer;                                   // 0X01.04
    function GetTxRate(var RateType: TRateType; var Rate: Word): Integer;                           // 0X02.04

    // Transition status
    function GetTxStat(var VideoStatus: TVideoStatus; var AudioStatus1, AudioStatus2, AudioStatus3, AudioStatus4: TAudioStatus; var Hold: THoldType): Integer; // 0X02.05
    function GetTxStat2(var VideoStatus, KeyerStatus: TVideoStatus; var AudioStatus1, AudioStatus2, AudioStatus3, AudioStatus4: TAudioStatus; var Hold: THoldType): Integer; // 0X02.15

    // Crosspoint take
    function SetXptTake(BusType: TBusType; CrossPoint, AudioOnly: Byte): Integer;                   // 0X01.06
    function GetXptTake(var BusType: TBusType; var CrossPoint, AudioOnly: Byte): Integer;           // 0X02.06

    // Break away
    function SetBreakAway(BreakAway: TBreakAway; BusType: TBusType; CrossPoint, AudioOnly: Byte): Integer; // 0X01.07
    function GetBreakAway(var BreakAway: TBreakAway; var BusType: TBusType; var CrossPoint, AudioOnly: Byte): Integer; // 0X01.08

    // Audio over select
    function SetOverSelect(BusType: TBusType; OverSelect: Byte): Integer;                           // 0X01.08
    function GetOverSelect(var BusType: TBusType; var OverSelect: Byte): Integer;                   // 0X02.08

    // Audio over to main ratio
    function SetOverRatio(BusType: TBusType; Ratio: Byte): Integer;                                 // 0X01.09
    function GetOverRatio(var BusType: TBusType; var Ratio: Byte): Integer;                         // 0X02.09

    // Key modifier
    function SetKeyMod(KeyerSelect: TKeyerSelect; KeyMod: TKeyModifier; SqueezeBack: TSqueezeBack): Integer; // 0X01.0A
    function GetKeyMod(var KeyerSelect: TKeyerSelect; var KeyMod: TKeyModifier; var SqueezeBack: TSqueezeBack): Integer; // 0X02.0A

    // Key enable
    function SetKeyEnable(KeyerSelect: TKeyerSelect): Integer;                                      // 0X01.0B
    function GetKeyEnable(var KeyerSelect: TKeyerSelect): Integer;                                  // 0X02.0B

    // Key status
    function GetKeyStat(var KeyStatus: TKeyStatus): Integer;                                      // 0X02.0C

    // Automation enable status
    function GetAutoStat(var Enabled: Boolean): Integer;                                            // 0X02.0D

    // All stop
    function SetAllStop(AllStopOption: TAllStopOption): Integer;                                    // 0X01.0E

    // Current preroll time
    function SetPreroll(Preroll: Word): Integer;                                                    // 0X01.0F
    function GetPreroll(var Preroll: Word): Integer;                                                // 0X02.0F
    function SetConfigPreroll(CrossPoint, AudioOnly: Byte; KeyerSelect: TKeyerSelect; Preroll: Word): Integer; // 0X01.10

    // Remaining time display : TC = 'HH:MM:SS:FF'
    function SetRemainingTime(TC: String; DecementDisplay: Boolean): Integer;                       // 0X01.11

    // System status
    function GetSystemStat(var Status: Word): Integer;                                              // 0X01.12

    // System configuration
    function GetSystemConfig(var Config: DWord): Integer;                                           // 0X01.13

    // Crosspoint audio mode
    function SetXPTAudioMode(BusType: TBusType; AudioMode: TAudioMode; PhaseReverse: TPhaseReverse): Integer;            // 0X01.14
    function GetXPTAudioMode(var BusType: TBusType; var AudioMode: TAudioMode; var PhaseReverse: TPhaseReverse): Integer;    // 0X02.14

    // GPI button operation
    function SetGPI(GPI, Value: Byte): Integer;                                                     // 0X01.17
    function GetGPI(var GPI: Byte; var Value: Byte): Integer;                                       // 0X02.17

    // Wipe
    function SetWipeSel(WipePattern: TWipePattern; WipeMode: Byte; SoftValue: Word): Integer;                     // 0X01.18
    function GetWipeSel(var WipePattern: TWipePattern; var WipeMode: Byte ; var SoftValue: Word): Integer;            // 0X02.18

    // Error status
    function GetErrorStat(var ErrCode: TErrorCode; var CommandClass, CommandType: Byte;
                          var BytePos: Word; var OffendData: DWord; var Number: Byte): Integer;     // 0X02.20

    // Protocol version
    function GetProtoVer(var Major, Minor: Byte): Integer;                                          // 0X02.21

    // FCM Software version
    function GetSoftwareVer(var Major, Minor: Byte): Integer;                                       // 0X02.22

    // Subscription service
    function SetSubscribe(SubscriptBits: DWord): Integer;                                           // 0X01.16
    function GetSubscribe(var SubscriptBits: DWord): Integer;                                       // 0X02.16

    property KeyStatus: TKeyStatus read FKeyStatus;
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property DeviceID: Word read FDeviceID write SetDeviceID;

    property AutoStatus: Boolean read FAutoStatus write SetAutoStatus;

    property OnConnectChanged: TOnConnectChanged read FOnConnectChanged write FOnConnectChanged;
//    property OnTimeCodeChanged: TOnTimeCodeChanged read FOnTimeCodeChanged write FOnTimeCodeChanged;
    property OnStatusChanged: TOnStatusChanged read FOnStatusChanged write FOnStatusChanged;
  end;

  TStatusThread = class(TThread)
  private
    FGVG2100: TWMGVGM2100;
    FExecuteEvent: THandle;
    FCompleteEvent: THandle;
    FSaveConnected: Boolean;
    FSaveStatus: TKeyStatus;

    procedure DoStatus;
    procedure DoControl;
  protected
    procedure Execute; override;
  public
    constructor Create(ALouth: TWMGVGM2100);
    destructor Destroy; override;
  end;

implementation

{ TWMGVGM2100 }

constructor TWMGVGM2100.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;
//  if SyncMode then OnDataEvent := DataEvent;

  ZeroMemory(@FKeyStatus, SizeOf(TKeyStatus));

  FConnected  := False;
  FAutoStatus := False;
end;

destructor TWMGVGM2100.Destroy;
begin
  if Assigned(FStatusThread) then
  begin
    FStatusThread.Terminate;
    FreeAndNil(FStatusThread);
  end;

  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

{procedure TWMGVGM2100.SetPortNumber(AValue: Integer);
begin
  if not (Abs(AValue) in [0..127]) then
  begin
    MessageDlg('Device ID must between 0 and 127 or between -127 and -1', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FPortNumber then FPortNumber := AValue;
end; }

procedure TWMGVGM2100.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMGVGM2100.SetDeviceID(AValue: Word);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

procedure TWMGVGM2100.SetAutoStatus(AValue: Boolean);
begin
  if FAutoStatus <> AValue then
  begin
    FAutoStatus := AValue;
    if FAutoStatus then
    begin
      FStatusThread := TStatusThread.Create(Self);
      FStatusThread.Resume;
    end
    else if Assigned(FStatusThread) then
    begin
      FStatusThread.Terminate;
      FreeAndNil(FStatusThread);
    end;
  end;
end;

function TWMGVGM2100.CheckSum(AValue: AnsiString): Boolean;
var
  I, Len: Integer;
  CRC: Byte;
begin
  Result := False;

  Len := Length(AValue);
  CRC := 0;
  for I := 2 to Len - 1 do
    CRC := CRC + Ord(AValue[I]);
  CRC := not (CRC) + 1;

  Result := (CRC = Ord(AValue[Len]));
end;

function TWMGVGM2100.SendCommand(CommandClass, CommandType: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: AnsiString;
  ByteCount0, ByteCount1: Word;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  ByteCount1 := DataSize + 1;
  if ByteCount1 <= 127 then ByteCount0 := ByteCount1 + 2
  else ByteCount0 := ByteCount1 + 3;

  Buffer := AnsiChar($02);

  if ByteCount0 <= 127 then
    Buffer := Buffer + AnsiChar(ByteCount0 or $80) + AnsiChar(CommandClass)
  else Buffer := Buffer + WordToAnsiStringR(ByteCount0) + AnsiChar(CommandClass);

  if ByteCount1 <= 127 then
    Buffer := Buffer + AnsiChar(ByteCount1 or $80) + AnsiChar(CommandType)
  else Buffer := Buffer + WordToAnsiStringR(ByteCount1) + AnsiChar(CommandType);

  Buffer := Buffer + DataBuf;

{  ByteCount0 := (DataSize + 4);
  ByteCount1 := (DataSize + 1);

  Buffer := #2 + WordToAnsiStringR(ByteCount0) + AnsiChar(CommandClass) +
                 WordToAnsiStringR(ByteCount1) + AnsiChar(CommandType) + DataBuf;
}
  CheckSum := 0;
  for I := 2 to Length(Buffer) do
    CheckSum := CheckSum + Ord(Buffer[I]);

  CheckSum := 0 - CheckSum;
  Buffer := Buffer + AnsiChar(CheckSum);

  ErrCnt := 0;
  while ErrCnt < MAX_RETRY do
  begin
    if SendData(Pointer(Buffer), Length(Buffer)) = D_FALSE then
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

function TWMGVGM2100.TransmitStatus(CommandClass, CommandType: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

    ResetEvent(FSyncMsgEvent);
    FReceivedBuffer := '';
    FReceivedData := '';

    FCriticalSection.Enter;
    try
      if SendCommand(CommandClass, CommandType, DataBuf, DataSize) = D_OK then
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

function TWMGVGM2100.TransmitCommand(CommandClass, CommandType: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  if Assigned(FStatusThread) then ResetEvent(FStatusThread.FExecuteEvent);
  try
    if Assigned(FStatusThread) then R := WaitForSingleObject(FStatusThread.FCompleteEvent, INFINITE);

    ResetEvent(FSyncMsgEvent);
    FReceivedBuffer := '';
    FReceivedData := '';

    FCriticalSection.Enter;
    try
      if SendCommand(CommandClass, CommandType, DataBuf, DataSize) = D_OK then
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
  finally
    if Assigned(FStatusThread) then SetEvent(FStatusThread.FExecuteEvent);
  end;
end;

function TWMGVGM2100.ConvertTC(TC: String; DecementDisplay: Boolean): String;
var
  I: Integer;
  Data: Byte;
begin
  Result := '';
  for I := 0 to 3 do
  begin
    Data := ((Ord(TC[3 * I + 1]) - $30) shl 4) + Ord(TC[3 * I + 2]) - $30;

    if (I = 0) and DecementDisplay then Data := Data or $80;
    Result := Result + AnsiChar(Data);
  end;
end;

procedure TWMGVGM2100.DataEvent;
var
  ByteCount: Integer;
begin
  inherited;
  if Length(FReceivedBuffer) < 1 then exit;
  case FReceivedBuffer[1] of
    #5: // NAK
      begin
{        if Length(FReceivedBuffer) < 2 then exit;
        if (Ord(FReceivedBuffer[2]) and GVGM2100_NAK_UNDEFINED) > 0 then FLastResult := E_NAK_UNDEFINED
        else if (Ord(FReceivedBuffer[2]) and GVGM2100_NAK_SYNTAX) > 0 then FLastResult := E_NAK_SYNTAX
        else if (Ord(FReceivedBuffer[2]) and GVGM2100_NAK_CHECKSUM) > 0 then FLastResult := E_NAK_CHECKSUM
        else if (Ord(FReceivedBuffer[2]) and GVGM2100_NAK_PARITY) > 0 then FLastResult := E_NAK_PARITY
        else if (Ord(FReceivedBuffer[2]) and GVGM2100_NAK_OVERRUN) > 0 then FLastResult := E_NAK_OVERRUN
        else if (Ord(FReceivedBuffer[2]) and GVGM2100_NAK_FRAMING) > 0 then FLastResult := E_NAK_FRAMING
        else if (Ord(FReceivedBuffer[2]) and GVGM2100_NAK_TIMEOUT) > 0 then FLastResult := E_NAK_TIMEOUT
        else }FLastResult := E_NAK_IGNORED;
        SetEvent(FSyncMsgEvent);
        FReceivedBuffer := '';
      end;
    #4: // ACK
      begin
        FLastResult := D_OK;
        SetEvent(FSyncMsgEvent);
        FReceivedBuffer := '';
      end;
    #2:
      begin
        if Length(FReceivedBuffer) < 2 then exit;

        // 패킷의 전체 길이를 구함
        if (Ord(FReceivedBuffer[2]) and $80) > 0 then // Byte count0 size = 1byte
          ByteCount := (Ord(FReceivedBuffer[2]) and $7F) + 3
        else
        begin                                         // Byte count0 size = 2byte
          if Length(FReceivedBuffer) < 3 then exit;
          ByteCount := ((Ord(FReceivedBuffer[2]) shl 8) or Ord(FReceivedBuffer[3])) + 4;
        end;

        if Length(FReceivedBuffer) >= ByteCount then
        begin
          if CheckSum(FReceivedBuffer) then
          begin
            if (Ord(FReceivedBuffer[2]) and $80) > 0 then // Byte count0 size = 1byte
            begin
              if (Ord(FReceivedBuffer[4]) and $80) > 0 then // Byte count1 size = 1byte
              begin
                ByteCount := (Ord(FReceivedBuffer[4]) and $7F);
                FReceivedData := System.Copy(FReceivedBuffer, 6, ByteCount);
              end
              else
              begin                                         // Byte count1 size = 2byte
                ByteCount := ((Ord(FReceivedBuffer[4]) shl 8) or Ord(FReceivedBuffer[5]));
                FReceivedData := System.Copy(FReceivedBuffer, 7, ByteCount);
              end;
            end
            else                                          // Byte count0 size = 2byte
            begin
              if (Ord(FReceivedBuffer[5]) and $80) > 0 then // Byte count1 size = 1byte
              begin
                ByteCount := (Ord(FReceivedBuffer[5]) and $7F);
                FReceivedData := System.Copy(FReceivedBuffer, 7, ByteCount);
              end
              else                                          // Byte count1 size = 2byte
              begin
                ByteCount := ((Ord(FReceivedBuffer[5]) shl 8) or Ord(FReceivedBuffer[6]));
                FReceivedData := System.Copy(FReceivedBuffer, 8, ByteCount);
              end;
            end;
//            FReceivedData := System.Copy(FReceivedBuffer, 3, ByteCount);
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

// Next transition
function TWMGVGM2100.SetTxNext(Next: TNextType): Integer;                            // 0X01.01
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Ord(Next));
  Result := TransmitCommand(CLASS_CMD, $01, Buffer, Length(Buffer));
end;

function TWMGVGM2100.GetTxNext(var Next: TNextType): Integer;
begin
  Next := ntUnKnown;

  Result := TransmitCommand(CLASS_QUERY, $01, '', 0);
  if Result = D_OK then
  begin
    Next := TNextType(Ord(FReceivedData[1]));
  end;
end;

// Start transition
function TWMGVGM2100.SetTxStart(Trigger: TTriggerMod): Integer;
var
  Buffer: AnsiString;
  Data: Byte;
begin
  Data := 0;
  with Trigger do
  begin
    if StartVideo then Data := Data or $01;
    if StartAudio then Data := Data or $02;
    if InhibitStartRelays then Data := Data or $04;
    if ZeroPreroll then Data := Data or $08;
  end;

  Buffer := AnsiChar(Data);
  Result := TransmitCommand(CLASS_CMD, $02, Buffer, Length(Buffer));
end;

{function TWMGVGM2100.GetTxStart(var Trigger: TTriggerMod): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@Trigger, SizeOf(TTriggerMod));

  Result := TransmitCommand(CLASS_QUERY, $02, '', 0);
  if Result = D_OK then
  begin
    with Trigger do
    begin
      StartVideo          := (Ord(FReceivedData[1]) and $01) > 0;
      StartAudio          := (Ord(FReceivedData[1]) and $02) > 0;
      InhibitStartRelays  := (Ord(FReceivedData[1]) and $04) > 0;
      ZeroPreroll         := (Ord(FReceivedData[1]) and $08) > 0;
    end;
  end;
end; }

// Select transition type
function TWMGVGM2100.SetTxType(Transition: TTransitionType): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Ord(Transition));
  Result := TransmitCommand(CLASS_CMD, $03, Buffer, Length(Buffer));
end;

function TWMGVGM2100.GetTxType(var Transition: TTransitionType): Integer;
begin
  Transition := ttUnKnown;

  Result := TransmitCommand(CLASS_QUERY, $03, '', 0);
  if Result = D_OK then
  begin
    Transition := TTransitionType(Ord(FReceivedData[1]));
  end;
end;

// Select transition rate
function TWMGVGM2100.SetTxRate(RateType: TRateType; Rate: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Ord(RateType)) + WordToAnsiStringR(Rate);
  Result := TransmitCommand(CLASS_CMD, $04, Buffer, Length(Buffer));
end;

function TWMGVGM2100.GetTxRate(var RateType: TRateType; var Rate: Word): Integer;
begin
  RateType := rtRate;
  Rate := 0;

  Result := TransmitCommand(CLASS_QUERY, $04, '', 0);
  if Result = D_OK then
  begin
    if Length(FReceivedData) >= 1 then RateType := TRateType(Ord(FReceivedData[1]));
    if Length(FReceivedData) >= 3 then Rate     := PAnsiCharToWordR(@FReceivedData[2]);
  end;
end;

// Transition status
function TWMGVGM2100.GetTxStat(var VideoStatus: TVideoStatus; var AudioStatus1, AudioStatus2, AudioStatus3, AudioStatus4: TAudioStatus; var Hold: THoldType): Integer;
begin
  VideoStatus  := vsUnKnown;
  AudioStatus1 := asUnKnown;
  AudioStatus2 := asUnKnown;
  AudioStatus3 := asUnKnown;
  AudioStatus4 := asUnKnown;

  Result := TransmitCommand(CLASS_QUERY, $05, '', 0);
  if Result = D_OK then
  begin
    if Length(FReceivedData) >= 1 then VideoStatus  := TVideoStatus(Ord(FReceivedData[1]));
    if Length(FReceivedData) >= 2 then AudioStatus1 := TAudioStatus(Ord(FReceivedData[2]));
    if Length(FReceivedData) >= 3 then AudioStatus2 := TAudioStatus(Ord(FReceivedData[3]));
    if Length(FReceivedData) >= 4 then AudioStatus3 := TAudioStatus(Ord(FReceivedData[4]));
    if Length(FReceivedData) >= 5 then AudioStatus4 := TAudioStatus(Ord(FReceivedData[5]));
    if Length(FReceivedData) >= 6 then Hold         := THoldType(Ord(FReceivedData[6]));
  end;
end;

function TWMGVGM2100.GetTxStat2(var VideoStatus, KeyerStatus: TVideoStatus; var AudioStatus1, AudioStatus2, AudioStatus3, AudioStatus4: TAudioStatus; var Hold: THoldType): Integer; // 0X02.15
begin
  VideoStatus  := vsUnKnown;
  KeyerStatus  := vsUnKnown;
  AudioStatus1 := asUnKnown;
  AudioStatus2 := asUnKnown;
  AudioStatus3 := asUnKnown;
  AudioStatus4 := asUnKnown;

  Result := TransmitCommand(CLASS_QUERY, $15, '', 0);
  if Result = D_OK then
  begin
    if Length(FReceivedData) >= 1 then VideoStatus  := TVideoStatus(Ord(FReceivedData[1]));
    if Length(FReceivedData) >= 2 then KeyerStatus  := TVideoStatus(Ord(FReceivedData[2]));
    if Length(FReceivedData) >= 3 then AudioStatus1 := TAudioStatus(Ord(FReceivedData[3]));
    if Length(FReceivedData) >= 4 then AudioStatus2 := TAudioStatus(Ord(FReceivedData[4]));
    if Length(FReceivedData) >= 5 then AudioStatus3 := TAudioStatus(Ord(FReceivedData[5]));
    if Length(FReceivedData) >= 6 then AudioStatus4 := TAudioStatus(Ord(FReceivedData[6]));
    if Length(FReceivedData) >= 7 then Hold         := THoldType(Ord(FReceivedData[7]));
  end;
end;

// Crosspoint take
function TWMGVGM2100.SetXptTake(BusType: TBusType; CrossPoint, AudioOnly: Byte): Integer;
var
  Buffer: AnsiString;
  Data: Word;
begin
  Data := 0;
  with BusType do
  begin
    if ProgramBus then Data := Data or $0001;
    if PresetBus then Data := Data or $0002;
    if AudioProcessor1 then Data := Data or $0004;
    if AudioProcessor2 then Data := Data or $0008;
    if AudioProcessor3 then Data := Data or $0010;
    if AudioProcessor4 then Data := Data or $0020;
    if Aux1 then Data := Data or $0040;
    if Aux2 then Data := Data or $0080;
    if Aux3 then Data := Data or $0100;
    if Aux4 then Data := Data or $0200;
  end;

  Buffer := WordToAnsiStringR(Data) + AnsiChar(CrossPoint) + AnsiChar(AudioOnly);
  Result := TransmitCommand(CLASS_CMD, $06, Buffer, Length(Buffer));
end;

function TWMGVGM2100.GetXptTake(var BusType: TBusType; var CrossPoint, AudioOnly: Byte): Integer;
var
  Buffer: AnsiString;
  Data: Word;
begin
  Data := 0;
  with BusType do
  begin
    if ProgramBus then Data := Data or $0001;
    if PresetBus then Data := Data or $0002;
    if AudioProcessor1 then Data := Data or $0004;
    if AudioProcessor2 then Data := Data or $0008;
    if AudioProcessor3 then Data := Data or $0010;
    if AudioProcessor4 then Data := Data or $0020;
    if Aux1 then Data := Data or $0040;
    if Aux2 then Data := Data or $0080;
    if Aux3 then Data := Data or $0100;
    if Aux4 then Data := Data or $0200;
  end;

  CrossPoint := 0;
  AudioOnly  := 0;

  Buffer := WordToAnsiStringR(Data);
  Result := TransmitCommand(CLASS_QUERY, $06, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) >= 2 then
    begin
      with BusType do
      begin
        ProgramBus      := (PAnsiCharToWordR(@FReceivedData[1]) and $0001) = $0001;
        PresetBus       := (PAnsiCharToWordR(@FReceivedData[1]) and $0002) = $0002;
        AudioProcessor1 := (PAnsiCharToWordR(@FReceivedData[1]) and $0004) = $0004;
        AudioProcessor2 := (PAnsiCharToWordR(@FReceivedData[1]) and $0008) = $0008;
        AudioProcessor3 := (PAnsiCharToWordR(@FReceivedData[1]) and $0010) = $0010;
        AudioProcessor4 := (PAnsiCharToWordR(@FReceivedData[1]) and $0020) = $0020;
        Aux1            := (PAnsiCharToWordR(@FReceivedData[1]) and $0040) = $0040;
        Aux2            := (PAnsiCharToWordR(@FReceivedData[1]) and $0080) = $0080;
        Aux3            := (PAnsiCharToWordR(@FReceivedData[1]) and $0100) = $0100;
        Aux4            := (PAnsiCharToWordR(@FReceivedData[1]) and $0200) = $0200;
      end;
    end;

    if Length(FReceivedData) >= 3 then CrossPoint  := Ord(FReceivedData[3]);
    if Length(FReceivedData) >= 4 then AudioOnly   := Ord(FReceivedData[4]);
  end;
end;

// Break away
function TWMGVGM2100.SetBreakAway(BreakAway: TBreakAway; BusType: TBusType; CrossPoint, AudioOnly: Byte): Integer;
var
  Buffer: AnsiString;
  Data: Word;
begin
  Data := 0;
  with BusType do
  begin
    if ProgramBus then Data := Data or $0001;
    if PresetBus then Data := Data or $0002;
    if AudioProcessor1 then Data := Data or $0004;
    if AudioProcessor2 then Data := Data or $0008;
    if AudioProcessor3 then Data := Data or $0010;
    if AudioProcessor4 then Data := Data or $0020;
    if Aux1 then Data := Data or $0040;
    if Aux2 then Data := Data or $0080;
    if Aux3 then Data := Data or $0100;
    if Aux4 then Data := Data or $0200;
  end;

  Buffer := AnsiChar(Ord(BreakAway)) +
            WordToAnsiStringR(Data) + AnsiChar(CrossPoint) + AnsiChar(AudioOnly);
  Result := TransmitCommand(CLASS_CMD, $07, Buffer, Length(Buffer));
end;

function TWMGVGM2100.GetBreakAway(var BreakAway: TBreakAway; var BusType: TBusType; var CrossPoint, AudioOnly: Byte): Integer;
var
  Buffer: AnsiString;
  Data: Word;
begin
  Data := 0;
  with BusType do
  begin
    if ProgramBus then Data := Data or $0001;
    if PresetBus then Data := Data or $0002;
    if AudioProcessor1 then Data := Data or $0004;
    if AudioProcessor2 then Data := Data or $0008;
    if AudioProcessor3 then Data := Data or $0010;
    if AudioProcessor4 then Data := Data or $0020;
    if Aux1 then Data := Data or $0040;
    if Aux2 then Data := Data or $0080;
    if Aux3 then Data := Data or $0100;
    if Aux4 then Data := Data or $0200;
  end;

  CrossPoint  := 0;
  AudioOnly   := 0;

  Buffer := AnsiChar(Ord(BreakAway)) +
            WordToAnsiStringR(Data);

  Result := TransmitCommand(CLASS_QUERY, $07, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) >= 1 then BreakAway   := TBreakAway(Ord(FReceivedData[1]));
    if Length(FReceivedData) >= 3 then
    begin
      with BusType do
      begin
        ProgramBus      := (PAnsiCharToWordR(@FReceivedData[2]) and $0001) = $0001;
        PresetBus       := (PAnsiCharToWordR(@FReceivedData[2]) and $0002) = $0002;
        AudioProcessor1 := (PAnsiCharToWordR(@FReceivedData[2]) and $0004) = $0004;
        AudioProcessor2 := (PAnsiCharToWordR(@FReceivedData[2]) and $0008) = $0008;
        AudioProcessor3 := (PAnsiCharToWordR(@FReceivedData[2]) and $0010) = $0010;
        AudioProcessor4 := (PAnsiCharToWordR(@FReceivedData[2]) and $0020) = $0020;
        Aux1            := (PAnsiCharToWordR(@FReceivedData[2]) and $0040) = $0040;
        Aux2            := (PAnsiCharToWordR(@FReceivedData[2]) and $0080) = $0080;
        Aux3            := (PAnsiCharToWordR(@FReceivedData[2]) and $0100) = $0100;
        Aux4            := (PAnsiCharToWordR(@FReceivedData[2]) and $0200) = $0200;
      end;
    end;

    if Length(FReceivedData) >= 4 then CrossPoint  := Ord(FReceivedData[4]);
    if Length(FReceivedData) >= 5 then AudioOnly   := Ord(FReceivedData[5]);
  end;
end;

// Audio over select
function TWMGVGM2100.SetOverSelect(BusType: TBusType; OverSelect: Byte): Integer;
var
  Buffer: AnsiString;
  Data: Word;
begin
  Data := 0;
  with BusType do
  begin
    if ProgramBus then Data := Data or $0001;
    if PresetBus then Data := Data or $0002;
    if AudioProcessor1 then Data := Data or $0004;
    if AudioProcessor2 then Data := Data or $0008;
    if AudioProcessor3 then Data := Data or $0010;
    if AudioProcessor4 then Data := Data or $0020;
    if Aux1 then Data := Data or $0040;
    if Aux2 then Data := Data or $0080;
    if Aux3 then Data := Data or $0100;
    if Aux4 then Data := Data or $0200;
  end;

  Buffer := WordToAnsiStringR(Data) + AnsiChar(OverSelect);
  Result := TransmitCommand(CLASS_CMD, $08, Buffer, Length(Buffer));
end;

function TWMGVGM2100.GetOverSelect(var BusType: TBusType; var OverSelect: Byte): Integer;
var
  Buffer: AnsiString;
  Data: Word;
begin
  Data := 0;
  with BusType do
  begin
    if ProgramBus then Data := Data or $0001;
    if PresetBus then Data := Data or $0002;
    if AudioProcessor1 then Data := Data or $0004;
    if AudioProcessor2 then Data := Data or $0008;
    if AudioProcessor3 then Data := Data or $0010;
    if AudioProcessor4 then Data := Data or $0020;
    if Aux1 then Data := Data or $0040;
    if Aux2 then Data := Data or $0080;
    if Aux3 then Data := Data or $0100;
    if Aux4 then Data := Data or $0200;
  end;

  Buffer := WordToAnsiStringR(Data);

  Result := TransmitCommand(CLASS_QUERY, $08, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) >= 2 then
    begin
      with BusType do
      begin
        ProgramBus      := (PAnsiCharToWordR(@FReceivedData[1]) and $0001) = $0001;
        PresetBus       := (PAnsiCharToWordR(@FReceivedData[1]) and $0002) = $0002;
        AudioProcessor1 := (PAnsiCharToWordR(@FReceivedData[1]) and $0004) = $0004;
        AudioProcessor2 := (PAnsiCharToWordR(@FReceivedData[1]) and $0008) = $0008;
        AudioProcessor3 := (PAnsiCharToWordR(@FReceivedData[1]) and $0010) = $0010;
        AudioProcessor4 := (PAnsiCharToWordR(@FReceivedData[1]) and $0020) = $0020;
        Aux1            := (PAnsiCharToWordR(@FReceivedData[1]) and $0040) = $0040;
        Aux2            := (PAnsiCharToWordR(@FReceivedData[1]) and $0080) = $0080;
        Aux3            := (PAnsiCharToWordR(@FReceivedData[1]) and $0100) = $0100;
        Aux4            := (PAnsiCharToWordR(@FReceivedData[1]) and $0200) = $0200;
      end;
    end;

    if Length(FReceivedData) >= 3 then OverSelect  := Ord(FReceivedData[3]);
  end;
end;

// Audio over to main ratio
function TWMGVGM2100.SetOverRatio(BusType: TBusType; Ratio: Byte): Integer;
var
  Buffer: AnsiString;
  Data: Word;
begin
  Data := 0;
  with BusType do
  begin
    if ProgramBus then Data := Data or $0001;
    if PresetBus then Data := Data or $0002;
    if AudioProcessor1 then Data := Data or $0004;
    if AudioProcessor2 then Data := Data or $0008;
    if AudioProcessor3 then Data := Data or $0010;
    if AudioProcessor4 then Data := Data or $0020;
    if Aux1 then Data := Data or $0040;
    if Aux2 then Data := Data or $0080;
    if Aux3 then Data := Data or $0100;
    if Aux4 then Data := Data or $0200;
  end;

  Buffer := WordToAnsiStringR(Data) + AnsiChar(Ratio);
  Result := TransmitCommand(CLASS_CMD, $09, Buffer, Length(Buffer));
end;

function TWMGVGM2100.GetOverRatio(var BusType: TBusType; var Ratio: Byte): Integer;
var
  Buffer: AnsiString;
  Data: Word;
begin
  Data := 0;
  with BusType do
  begin
    if ProgramBus then Data := Data or $0001;
    if PresetBus then Data := Data or $0002;
    if AudioProcessor1 then Data := Data or $0004;
    if AudioProcessor2 then Data := Data or $0008;
    if AudioProcessor3 then Data := Data or $0010;
    if AudioProcessor4 then Data := Data or $0020;
    if Aux1 then Data := Data or $0040;
    if Aux2 then Data := Data or $0080;
    if Aux3 then Data := Data or $0100;
    if Aux4 then Data := Data or $0200;
  end;

  Buffer := WordToAnsiStringR(Data);

  Result := TransmitCommand(CLASS_QUERY, $09, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) >= 2 then
    begin
      with BusType do
      begin
        ProgramBus      := (PAnsiCharToWordR(@FReceivedData[1]) and $0001) = $0001;
        PresetBus       := (PAnsiCharToWordR(@FReceivedData[1]) and $0002) = $0002;
        AudioProcessor1 := (PAnsiCharToWordR(@FReceivedData[1]) and $0004) = $0004;
        AudioProcessor2 := (PAnsiCharToWordR(@FReceivedData[1]) and $0008) = $0008;
        AudioProcessor3 := (PAnsiCharToWordR(@FReceivedData[1]) and $0010) = $0010;
        AudioProcessor4 := (PAnsiCharToWordR(@FReceivedData[1]) and $0020) = $0020;
        Aux1            := (PAnsiCharToWordR(@FReceivedData[1]) and $0040) = $0040;
        Aux2            := (PAnsiCharToWordR(@FReceivedData[1]) and $0080) = $0080;
        Aux3            := (PAnsiCharToWordR(@FReceivedData[1]) and $0100) = $0100;
        Aux4            := (PAnsiCharToWordR(@FReceivedData[1]) and $0200) = $0200;
      end;
    end;

    if Length(FReceivedData) >= 3 then Ratio   := Ord(FReceivedData[3]);
  end;
end;

// Key modifier
function TWMGVGM2100.SetKeyMod(KeyerSelect: TKeyerSelect; KeyMod: TKeyModifier; SqueezeBack: TSqueezeBack): Integer;
var
  Buffer: AnsiString;
  Data0, Data1: Byte;
begin
  Data0 := 0;
  Data1 := 0;
  with KeyerSelect do
  begin
    if Keyer1 then Data0 := Data0 or $01;
    if Keyer2 then Data0 := Data0 or $02;
    if Keyer3 then Data0 := Data0 or $04;
    if Keyer4 then Data0 := Data0 or $08;
    if SqueezeBack then Data0 := Data0 or $10;
  end;

  with KeyMod do
  begin
    Data1 := Data1 or Ord(ExternalMode);
    Data1 := Data1 or Ord(VideoMode);
    if Boder then Data1 := Data1 or $04;
    if Shadow then Data1 := Data1 or $08;
    Data1 := Data1 or Ord(LinearMode);
  end;

  Buffer := AnsiChar(Data0) + AnsiChar(Data1) + AnsiChar(Ord(SqueezeBack));
  Result := TransmitCommand(CLASS_CMD, $0A, Buffer, Length(Buffer));
end;

function TWMGVGM2100.GetKeyMod(var KeyerSelect: TKeyerSelect; var KeyMod: TKeyModifier; var SqueezeBack: TSqueezeBack): Integer;
var
  Buffer: AnsiString;
  Data: Byte;
begin
  Data := 0;
  with KeyerSelect do
  begin
    if Keyer1 then Data := Data or $01;
    if Keyer2 then Data := Data or $02;
    if Keyer3 then Data := Data or $04;
    if Keyer4 then Data := Data or $08;
    if SqueezeBack then Data := Data or $10;
  end;

  Buffer := AnsiChar(Data);

  Result := TransmitCommand(CLASS_QUERY, $0A, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) >= 1 then
    begin
      with KeyerSelect do
      begin
        Keyer1 := (Ord(FReceivedData[1]) and $01) > 0;
        Keyer2 := (Ord(FReceivedData[1]) and $02) > 0;
        Keyer3 := (Ord(FReceivedData[1]) and $04) > 0;
        Keyer4 := (Ord(FReceivedData[1]) and $08) > 0;
        SqueezeBack := (Ord(FReceivedData[2]) and $10) > 0;
      end;
    end;

    if Length(FReceivedData) >= 2 then
    begin
      with KeyMod do
      begin
        ExternalMode  := TExternalMode(Ord(FReceivedData[2]) and $01);
        VideoMode     := TVideoMode(Ord(FReceivedData[2]) and $02);
        Boder         := (Ord(FReceivedData[2]) and $04) > 0;
        Shadow        := (Ord(FReceivedData[2]) and $08) > 0;
        LinearMode    := TLinearMode(Ord(FReceivedData[2]) and $10);
      end;
    end;

    if Length(FReceivedData) >= 3 then SqueezeBack := TSqueezeBack(Ord(FReceivedData[3]));
  end;
end;

// Key enable
function TWMGVGM2100.SetKeyEnable(KeyerSelect: TKeyerSelect): Integer;
var
  Buffer: AnsiString;
  Data: Byte;
begin
  Data := 0;
  with KeyerSelect do
  begin
    if Keyer1 then Data := Data or $01;
    if Keyer2 then Data := Data or $02;
    if Keyer3 then Data := Data or $04;
    if Keyer4 then Data := Data or $08;
    if SqueezeBack then Data := Data or $10;
  end;

  Buffer := AnsiChar(Data);
  Result := TransmitCommand(CLASS_CMD, $0B, Buffer, Length(Buffer));
end;

function TWMGVGM2100.GetKeyEnable(var KeyerSelect: TKeyerSelect): Integer;
begin
  Result := TransmitCommand(CLASS_QUERY, $0B, '', 0);
  if Result = D_OK then
  begin
    if Length(FReceivedData) >= 1 then
    begin
      with KeyerSelect do
      begin
        Keyer1 := (Ord(FReceivedData[1]) and $01) > 0;
        Keyer2 := (Ord(FReceivedData[1]) and $02) > 0;
        Keyer3 := (Ord(FReceivedData[1]) and $04) > 0;
        Keyer4 := (Ord(FReceivedData[1]) and $08) > 0;
        SqueezeBack := (Ord(FReceivedData[2]) and $10) > 0;
      end;
    end;
  end;
end;

// Key status
function TWMGVGM2100.GetKeyStat(var KeyStatus: TKeyStatus): Integer;
begin
  ZeroMemory(@KeyStatus, SizeOf(TKeyStatus));

  Result := TransmitCommand(CLASS_QUERY, $0C, '', 0);
  if Result = D_OK then
  begin
    with KeyStatus do
    begin
      Keyer1      := TKeyerStatus((Ord(FReceivedData[1]) and $01) = $01);
      Keyer2      := TKeyerStatus((Ord(FReceivedData[1]) and $02) = $02);
      Keyer3      := TKeyerStatus((Ord(FReceivedData[1]) and $04) = $04);
      Keyer4      := TKeyerStatus((Ord(FReceivedData[1]) and $08) = $08);
      SqueezeBack := TKeyerStatus((Ord(FReceivedData[1]) and $10) = $10);
    end
  end;
end;

// Automation enable status
function TWMGVGM2100.GetAutoStat(var Enabled: Boolean): Integer;
begin
  Result := TransmitCommand(CLASS_QUERY, $0D, '', 0);
  if Result = D_OK then
  begin
    Enabled := Ord(FReceivedData[1]) = 1;
  end;
end;

// All stop
function TWMGVGM2100.SetAllStop(AllStopOption: TAllStopOption): Integer;
var
  Buffer: AnsiString;
  Data: Byte;
begin
  Data := 0;
  with AllStopOption do
  begin
    if CutToFinal then Data := Data or $01;
    if SetToBackground then Data := Data or $04;
    if AllRemoved then Data := Data or $08;
    if ChangeProgramAndBlack then Data := Data or $10;
  end;

  Buffer := AnsiChar(Data);
  Result := TransmitCommand(CLASS_CMD, $0E, Buffer, Length(Buffer));
end;

// Current preroll time
function TWMGVGM2100.SetPreroll(Preroll: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := WordToAnsiStringR(Preroll);
  Result := TransmitCommand(CLASS_CMD, $0F, Buffer, Length(Buffer));
end;

function TWMGVGM2100.GetPreroll(var Preroll : Word): Integer;
begin
  Result := TransmitCommand(CLASS_QUERY, $0F, '', 0);
  if Result = D_OK then
  begin
    Preroll := PAnsiCharToWordR(@FReceivedData[1]);
  end;
end;

function TWMGVGM2100.SetConfigPreroll(CrossPoint, AudioOnly: Byte; KeyerSelect: TKeyerSelect; Preroll: Word): Integer;
var
  Buffer: AnsiString;
  Data: Byte;
begin
  Data := 0;
  with KeyerSelect do
  begin
    if Keyer1 then Data := Data or $01;
    if Keyer2 then Data := Data or $02;
    if Keyer3 then Data := Data or $04;
    if Keyer4 then Data := Data or $08;
    if SqueezeBack then Data := Data or $10;
  end;

  Buffer := AnsiChar(CrossPoint) + AnsiChar(AudioOnly) + AnsiChar(Data) + WordToAnsiStringR(Preroll);
  Result := TransmitCommand(CLASS_CMD, $10, Buffer, Length(Buffer));
end;

// Remaining time display : TC = 'HH:MM:SS:FF'
function TWMGVGM2100.SetRemainingTime(TC: String; DecementDisplay: Boolean): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := ConvertTC(TC, DecementDisplay);
  Result := TransmitCommand(CLASS_CMD, $11, Buffer, Length(Buffer));
end;

// System status
function TWMGVGM2100.GetSystemStat(var Status: Word): Integer;
begin
  Result := TransmitCommand(CLASS_QUERY, $12, '', 0);
  if Result = D_OK then
  begin
    Status := PAnsiCharToWordR(@FReceivedData[1]);
  end;
end;

// System configuration
function TWMGVGM2100.GetSystemConfig(var Config: DWord): Integer;
begin
  Result := TransmitCommand(CLASS_QUERY, $13, '', 0);
  if Result = D_OK then
  begin
    Config := PAnsiCharToIntR3(@FReceivedData[1]);
  end;
end;

// Crosspoint audio mode
function TWMGVGM2100.SetXPTAudioMode(BusType: TBusType; AudioMode: TAudioMode; PhaseReverse: TPhaseReverse): Integer;
var
  Buffer: AnsiString;
  Data: Word;
begin
  Data := 0;
  with BusType do
  begin
    if ProgramBus then Data := Data or $0001;
    if PresetBus then Data := Data or $0002;
    if AudioProcessor1 then Data := Data or $0004;
    if AudioProcessor2 then Data := Data or $0008;
    if AudioProcessor3 then Data := Data or $0010;
    if AudioProcessor4 then Data := Data or $0020;
    if Aux1 then Data := Data or $0040;
    if Aux2 then Data := Data or $0080;
    if Aux3 then Data := Data or $0100;
    if Aux4 then Data := Data or $0200;
  end;

  Buffer := WordToAnsiStringR(Data) + AnsiChar(Ord(AudioMode)) + AnsiChar(Ord(PhaseReverse));
  Result := TransmitCommand(CLASS_CMD, $14, Buffer, Length(Buffer));
end;

function TWMGVGM2100.GetXPTAudioMode(var BusType: TBusType; var AudioMode: TAudioMode; var PhaseReverse: TPhaseReverse): Integer;
var
  Buffer: AnsiString;
  Data: Word;
begin
  Data := 0;
  with BusType do
  begin
    if ProgramBus then Data := Data or $0001;
    if PresetBus then Data := Data or $0002;
    if AudioProcessor1 then Data := Data or $0004;
    if AudioProcessor2 then Data := Data or $0008;
    if AudioProcessor3 then Data := Data or $0010;
    if AudioProcessor4 then Data := Data or $0020;
    if Aux1 then Data := Data or $0040;
    if Aux2 then Data := Data or $0080;
    if Aux3 then Data := Data or $0100;
    if Aux4 then Data := Data or $0200;
  end;

  Buffer := WordToAnsiStringR(Data);
  Result := TransmitCommand(CLASS_QUERY, $14, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) >= 2 then
    begin
      with BusType do
      begin
        ProgramBus      := (PAnsiCharToWordR(@FReceivedData[1]) and $0001) = $0001;
        PresetBus       := (PAnsiCharToWordR(@FReceivedData[1]) and $0002) = $0002;
        AudioProcessor1 := (PAnsiCharToWordR(@FReceivedData[1]) and $0004) = $0004;
        AudioProcessor2 := (PAnsiCharToWordR(@FReceivedData[1]) and $0008) = $0008;
        AudioProcessor3 := (PAnsiCharToWordR(@FReceivedData[1]) and $0010) = $0010;
        AudioProcessor4 := (PAnsiCharToWordR(@FReceivedData[1]) and $0020) = $0020;
        Aux1            := (PAnsiCharToWordR(@FReceivedData[1]) and $0040) = $0040;
        Aux2            := (PAnsiCharToWordR(@FReceivedData[1]) and $0080) = $0080;
        Aux3            := (PAnsiCharToWordR(@FReceivedData[1]) and $0100) = $0100;
        Aux4            := (PAnsiCharToWordR(@FReceivedData[1]) and $0200) = $0200;
      end;
    end;

    if Length(FReceivedData) >= 3 then AudioMode     := TAudioMode(Ord(FReceivedData[3]));
    if Length(FReceivedData) >= 4 then PhaseReverse  := TPhaseReverse(Ord(FReceivedData[4]));
  end;
end;

// GPI button operation
function TWMGVGM2100.SetGPI(GPI, Value: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(GPI) + AnsiChar(Value);
  Result := TransmitCommand(CLASS_CMD, $17, Buffer, Length(Buffer));
end;

function TWMGVGM2100.GetGPI(var GPI: Byte; var Value: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(GPI);
  Result := TransmitCommand(CLASS_QUERY, $17, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    GPI   := Ord(FReceivedData[1]);
    Value := Ord(FReceivedData[2]);
  end;
end;

// Wipe
function TWMGVGM2100.SetWipeSel(WipePattern:TWipePattern; WipeMode: Byte; SoftValue: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Ord(WipePattern)) + AnsiChar(WipeMode) + WordToAnsiStringR(SoftValue);
  Result := TransmitCommand(CLASS_CMD, $18, Buffer, Length(Buffer));
end;

function TWMGVGM2100.GetWipeSel(var WipePattern: TWipePattern; var WipeMode: Byte ; var SoftValue: Word): Integer;
begin
  Result := TransmitCommand(CLASS_QUERY, $18, '', 0);
  if Result = D_OK then
  begin
    WipePattern := TWipePattern(Ord(FReceivedData[1]));
    WipeMode    := Ord(FReceivedData[2]);
    SoftValue   := PAnsiCharToWordR(@FReceivedData[3]);
  end;
end;

// Error status
function TWMGVGM2100.GetErrorStat(var ErrCode: TErrorCode; var CommandClass, CommandType: Byte;
                                  var BytePos: Word; var OffendData: DWord; var Number: Byte): Integer;
begin
  Result := TransmitCommand(CLASS_QUERY, $20, '', 0);
  if Result = D_OK then
  begin
    ErrCode := TErrorCode(Ord(FReceivedData[1]));
    CommandClass  := Ord(FReceivedData[2]);
    CommandType   := Ord(FReceivedData[3]);
    BytePos       := PAnsiCharToWordR(@FReceivedData[4]);
    OffendData    := PAnsiCharToIntR(@FReceivedData[6]);
    Number        := Ord(FReceivedData[10]);
  end;
end;

// Protocol version
function TWMGVGM2100.GetProtoVer(var Major, Minor: Byte): Integer;
begin
  Result := TransmitCommand(CLASS_QUERY, $21, '', 0);
  if Result = D_OK then
  begin
    Major := Ord(FReceivedData[1]);
    Minor := Ord(FReceivedData[2]);
  end;
end;

// FCM Software version
function TWMGVGM2100.GetSoftwareVer(var Major, Minor: Byte): Integer;
begin
  Result := TransmitCommand(CLASS_QUERY, $22, '', 0);
  if Result = D_OK then
  begin
    Major := Ord(FReceivedData[1]);
    Minor := Ord(FReceivedData[2]);
  end;
end;

// Subscription service
function TWMGVGM2100.SetSubscribe(SubscriptBits: DWord): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := IntToAnsiStringR(SubscriptBits);
  Result := TransmitCommand(CLASS_CMD, $16, Buffer, Length(Buffer));
end;

function TWMGVGM2100.GetSubscribe(var SubscriptBits: DWord): Integer;
begin
  Result := TransmitCommand(CLASS_QUERY, $16, '', 0);
  if Result = D_OK then
  begin
    SubscriptBits := PAnsiCharToIntR(@FReceivedData[1]);
  end;
end;

{ TStatusThread }

constructor TStatusThread.Create(ALouth: TWMGVGM2100);
begin
  FGVG2100 := ALouth;
  FreeOnTerminate := False;
  inherited Create(False);
end;

destructor TStatusThread.Destroy;
begin
  inherited Destroy;
end;

procedure TStatusThread.DoStatus;
var
  R: Integer;

  function GetStatus(var AKeyStatus: TKeyStatus): Integer;
  var
    Buffer: AnsiString;
  begin
    Result := D_FALSE;
    ZeroMemory(@AKeyStatus, SizeOf(TKeyStatus));

    with FGVG2100 do
    begin
      Buffer := '';
      Result := TransmitStatus(CLASS_CMD, $0C, Buffer, Length(Buffer));

      if Result = D_OK then
      begin
        if Length(FReceivedData) < 1 then exit;
        AKeyStatus.Keyer1      := TKeyerStatus(Ord(FReceivedData[1]) and $01);

        if Length(FReceivedData) < 2 then exit;
        AKeyStatus.Keyer2      := TKeyerStatus(Ord(FReceivedData[1]) and $02);

        if Length(FReceivedData) < 3 then exit;
        AKeyStatus.Keyer3      := TKeyerStatus(Ord(FReceivedData[1]) and $04);

        if Length(FReceivedData) < 4 then exit;
        AKeyStatus.Keyer4      := TKeyerStatus(Ord(FReceivedData[1]) and $08);

        if Length(FReceivedData) < 5 then exit;
        AKeyStatus.SqueezeBack := TKeyerStatus(Ord(FReceivedData[1]) and $10);
      end;
    end;
  end;

begin
  inherited;
  if not FGVG2100.Connected then exit;

  with FGVG2100 do
  begin
    ResetEvent(FCompleteEvent);
    try
      FSaveConnected     := FConnected;
      FSaveStatus        := FKeyStatus;

      R := GetStatus(FKeyStatus);
      if R = D_OK then FConnected := True
      else FConnected := False;

      Sleep(30);
    finally
      SetEvent(FCompleteEvent);
    end;
  end;
end;

procedure TStatusThread.DoControl;
begin
  inherited;
  if not FGVG2100.Connected then exit;

  with FGVG2100 do
  begin
    if Assigned(FOnStatusChanged) then
      if (FSaveStatus.Keyer1 <> FKeyStatus.Keyer1) or
         (FSaveStatus.Keyer2 <> FKeyStatus.Keyer2) or
         (FSaveStatus.Keyer3 <> FKeyStatus.Keyer3) or
         (FSaveStatus.Keyer4 <> FKeyStatus.Keyer4) or
         (FSaveStatus.SqueezeBack <> FKeyStatus.SqueezeBack)  then
        FOnStatusChanged(FGVG2100, FKeyStatus);

    if Assigned(FOnConnectChanged) then
      if FSaveConnected <> FConnected then
        FOnConnectChanged(FGVG2100, FConnected);
  end;
end;

procedure TStatusThread.Execute;
var
  R: Integer;
begin
  FExecuteEvent := CreateEvent(nil, True, True, nil);
  FCompleteEvent := CreateEvent(nil, True, True, nil);
  while not Terminated do
  begin
    if WaitForSingleObject(FExecuteEvent, INFINITE) = WAIT_OBJECT_0 then
    begin
      DoStatus;
//      DoControl;
      Synchronize(DoControl);
    end;
    Sleep(30);
  end;
  CloseHandle(FCompleteEvent);
  CloseHandle(FExecuteEvent);
end;

end.
