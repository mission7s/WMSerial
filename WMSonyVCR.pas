unit WMSonyVCR;

interface

uses
  Vcl.Forms, Windows, Messages, SysUtils, Classes, WMSerial, SyncObjs,
  Vcl.Dialogs;

const
  // Nak Received, Error Bit
  SONY_VCR_NAK_UNDEFINED = $01;
  SONY_VCR_NAK_SYNTAX    = $02;
  SONY_VCR_NAK_CHECKSUM  = $04;
  SONY_VCR_NAK_PARITY    = $10;
  SONY_VCR_NAK_OVERRUN   = $20;
  SONY_VCR_NAK_FRAMING   = $40;
  SONY_VCR_NAK_TIMEOUT   = $80;

  ACKCMD1 = $10;
  ACKCMD2 = $01;
  NAKCMD1 = $11;
  NAKCMD2 = $12;

  // VTR TC Type
  tcLTC   = $01;
  tcTimer = $04;

  {Device Type}
  NTSC  = 0;
  PAL_M = 0;
  PAL   = 1;
  SECAM = 1;

  {Tape Speed}
  STILL = $00;

  {TC Gen Data Sense}
  GENTC   = $01;
  GENUB   = $10;
  GENTCUB = $11;

  {Time Code Type}
  NONDROPFRM  = 0;
  DROPFRM     = 1;

  NONCOLORFRM = 0;
  COLORFRM    = 1;

  {Timer Mode}
  TIMECODE = $00;
  TIMER1   = $01;

  {Common}
  DEPEENDSONDEVICE = $FF;

  {TAPE/AUTO , Server Reference}
  AUTO   = $00;
  TAPE   = $01;
  EXTERN = $01;
  INPUT  = $02;

  {Head}
  RPHEAD   = $00;
  PLAYHEAD = $01;

  {COLOR FRAME}
  FIELD2 = $01;
  FIELD4 = $02;
  FIELD8 = $03;

  {input Check}
  RELEASEEEMODE = $00;
  FORCEDEEMODE  = $01;

  {PB Filed/Frame Sel}
  FIELD = $00;
  FRAME = $01;

  {Edit Field, Freeze Mode}
  FIELD_1_2 = $00;
  FIELD_1   = $01;
  FIELD_2   = $02;
  FRAME_1_2 = $03;
  FRAME_2_1 = $04;

  {Pre Read Mode}
  DISABLE = $00;
  ENABLE  = $01;

  {DA Input}
  DIGITALAUDIO = $00;
  ANALOGAUDIO  = $01;
  NOCHANGE     = $10;

  {DA Sys Emphasis}
  DAOFF = $0000;
  DAON  = $000F;

  {Extended DA Input Select}
  ANALOG      = $00;
  AES_EBU     = $01;
  SDI         = $02;
  SDTI        = $03;
  INTERNAL_SG = $0E;
  NO_CHANGE   = $0F;

  {VITC Bypass}
  RECORDLTC  = $00;
  RECORDVITC = $01;

  {Record LTC}
  GENERATELTC = $00;
  EXTERNALLTC = $01;

  {Video Input Source}
  ANALOG_COMPOSITE   = $0101;
  ANALOG_COMPONENT   = $0102;
  SDI_INP            = $0202;
  DUB_INP            = $0208;
  SDTI_INP           = $0802;
  INTERNAL_GENERATOR = $0800;

  {extended output video level control, Video Control Data}
  COMPOSITE = $10;
  YPbPr     = $20;
  GBR       = $40;
  HDYPbPr   = $A0;

  {Superimpose}
  SUPERIMPOSEOFF = $00;
  SUPERIMPOSEON  = $01;

  {supported Signal Sense}
  AUDIO = $01;
  VIDEO = $02;

type
  TTimerMode = (tmTimecode, tmTimer1);
  TTapeDirection = (tdFWD, tdREV);
  TDTTraceMode = (dtField, dtFrame);

  TStatusSense = record
    // Data 0
    Local: Boolean;
    HeadError: Boolean;
    TapeTrouble: Boolean;
    RefVdMissing: Boolean;
    CassetteOut: Boolean;
    // Data 1
    Play: Boolean;
    Rec: Boolean;
    FastFoward: Boolean;
    Rewind: Boolean;
    Eject: Boolean;
    Stop: Boolean;
    TensionRelease: Boolean;
    StandBy: Boolean;
    // Data 2
    CueUpComplete: Boolean;
    Still: Boolean;
    TapeDirection: TTapeDirection;
    VarMode: Boolean;
    Jog: Boolean;
    Shuttle: Boolean;
    TsoMode: Boolean;
    ServoLock: Boolean;
    // Data 3
    InMode: Boolean;
    OutMode: Boolean;
    AudioIn: Boolean;
    AudioOut: Boolean;
    CFMode: Boolean;
    FreezeOn: Boolean;
    AutoMode: Boolean;
    // Data 4
    PrerollOrCueUp: Boolean;
    Preview: Boolean;
    AutoEdit: Boolean;
    Review: Boolean;
    Edit: Boolean;
    FullEEOn: Boolean;
    SelectEEOn: Boolean;
    // Data 5
    A1Cue: Boolean;
    A2Cue: Boolean;
    TimeCodeLTC: Boolean;
    Video: Boolean;
    Assemble: Boolean;
    Insert: Boolean;
    // Data 6
    LampREV: Boolean;
    LampFWD: Boolean;
    LampStill: Boolean;
    // Data 7
    InOutStatus: Boolean;
    SyncActive: Boolean;
    AudioSplit: Boolean;
    VarMemoryActive: Boolean;
    VarMemoryMode: Boolean;
    // Data 8
    RecInhibit: Boolean;
    SystemAlarm: Boolean;
    ServoAlarm: Boolean;
    ColorFrameLock: Boolean;
    EndOfTape: Boolean;
    NearEndOfTape: Boolean;
    LostLock: Boolean;
    BuzzerOn: Boolean;
    // Data 9
    VideoLack: Boolean;
    FunctionAbort: Boolean;
    // Data A
    FeedMode: Boolean;
    FeedReady: Boolean;
    FeedExecute: Boolean;
    // Data B
    DTTraceMode: TDTTraceMode;
    // Data C
    DA1: Boolean;
    DA2: Boolean;
    DA3: Boolean;
    DA4: Boolean;
    DA5: Boolean;
    DA6: Boolean;
    DA7: Boolean;
    DA8: Boolean;
    // Data D
    Thread: Boolean;
    TapeEnd: Boolean;
    TapeTop: Boolean;
    // Data E
    DA9: Boolean;
    DA10: Boolean;
    DA11: Boolean;
    DA12: Boolean;
  end;

  TOnConnectChanged = procedure(Sender: TComponent; AConnected: Boolean) of object;
  TOnTimeCodeChanged = procedure(Sender: TComponent; ADropFrame: Boolean; ATC, AUB: String) of object;
  TOnTimerModeChanged = procedure(Sender: TComponent; ATimerMode: TTimerMode) of object;
  TOnStatusChanged = procedure(Sender: TComponent; AStatusSense: TStatusSense) of object;

  TStatusThread = class;

  TWMSonyVCR = class(TWMSerial)
  private
    FStatusThread: TStatusThread;

    FCaption: String;
    FDeviceID: Word;
    FCriticalSection: TCriticalSection;

    FStatusSense: TStatusSense;
    FCurrentTC: String;
    FCurrentUB: String;
    FCurrentDropFrame: Boolean;
    FCurrentTimerMode: TTimerMode;
    FConnected: Boolean;
    FAutoStatus: Boolean;

    FOnConnectChanged: TOnConnectChanged;
    FOnTimeCodeChanged: TOnTimeCodeChanged;
    FOnTimerModeChanged: TOnTimerModeChanged;
    FOnStatusChanged: TOnStatusChanged;

    procedure SetCaption(AValue: String);
    procedure SetDeviceID(AValue: Word);
    procedure SetAutoStatus(AValue: Boolean);

    function SendCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;
  protected
    { Protected declarations }
    procedure DataEvent; override;
  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    function CheckSum(AValue: AnsiString): Boolean;
    function TransmitStatus(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
    function TransmitCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;
    function TransmitResponse(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;
    function TransmitAck: Integer;
    function TransmitNak(AResult: Byte): Integer;

    // System Control
    function LocalDisable: Integer;
    function DeviceTypeRequest(var DeviceType: Word): Integer;
    function LocalEnable: Integer;

    // Transport Control
    function Stop: Integer;
    function Play: Integer;
    function Rec: Integer;
    function StandByOFF: Integer;
    function StandByON: Integer;
    function DMCStart: Integer;
    function Eject: Integer;
    function FastFWD: Integer;
    function Rewind: Integer;
    function JogFWD(Data1: Byte; Data2: Byte = 0): Integer;
    function VarFWD(Data1: Byte; Data2: Byte = 0): Integer;
    function ShuttleFWD(Data1: Byte; Data2: Byte = 0): Integer;
    function JogREV(Data1: Byte; Data2: Byte = 0): Integer;
    function VarREV(Data1: Byte; Data2: Byte = 0): Integer;
    function ShuttleREV(Data1: Byte; Data2: Byte = 0): Integer;
    function Preroll: Integer;
    function CueUpwithData(TC: String): Integer;
    function SyncPlay: Integer;
    function ProgramPlayPlus(Data: Byte): Integer;
    function ProgramPlayMinus(Data: Byte): Integer;
    function DMCPreroll: Integer;
    function Preview: Integer;
    function Review: Integer;
    function AutoEdit: Integer;
    function DMCRun: Integer;
    function DMCPreview: Integer;
    function TensionRelease: Integer;
    function AntiCLogTimerDisable: Integer;
    function AntiCLogTimerEnable: Integer;
    function DMCSetFWD(Data1: Byte; Data2: Byte = 0): Integer;
    function DMCSetREV(Data1: Byte; Data2: Byte = 0): Integer;
    function FullEEOff: Integer;
    function FullEEOn: Integer;
    function SelectEEOn: Integer;
    function EditOff: Integer;
    function EditOn: Integer;
    function FreezeOff: Integer;
    function FreezeOn: Integer;

    // Preset & Select Control
    function Timer1Preset(TC: String; DropFrame: Boolean = False): Integer;
    function TimeCodePreset(TC: String; ColorFraming: Boolean; DropFrame: Boolean = False): Integer;
    function UsersBitPreset(UB: String): Integer;
    function UsersBitWithFlagPreset(UB: String; Flag: Byte): Integer;
    function Timer1Reset: Integer;
    function InEntry: Integer;
    function OutEntry: Integer;
    function AInEntry: Integer;
    function AOutEntry: Integer;
    function InDataPreset(TC: String): Integer;
    function OutDataPreset(TC: String): Integer;
    function AInDataPreset(TC : String): Integer;
    function AOutDataPreset(TC : String): Integer;
    function InShiftPlus: Integer;
    function InShiftMinus: Integer;
    function OutShiftPlus: Integer;
    function OutShiftMinus: Integer;
    function AInShiftPlus: Integer;
    function AInShiftMinus: Integer;
    function AOutShiftPlus: Integer;
    function AOutShiftMinus: Integer;
    function InReset: Integer;
    function OutReset: Integer;
    function AInReset: Integer;
    function AOutReset: Integer;
    function InRecall: Integer;
    function OutRecall: Integer;
    function AInRecall: Integer;
    function AOutRecall: Integer;
    function LostLockReset: Integer;
    function EditPreset(Data1, Data2: Byte): Integer; // 추가 분석 필요
    function PrerollTimePreset(TC: String): Integer;
    function TapeAutoSelect(Data: Byte): Integer;
    function ServoReferenceSelect(Data: Byte): Integer;
    function HeadSelect(Data: Byte): Integer;
    function ColorFrameSelect(Data: Byte): Integer;
    function TimerModeSelect(Data: Byte): Integer;
    function InputCheck(Data: Byte): Integer;
    function PBFieldFrameSel(Data: Byte): Integer;
    function EditFieldSelect(Data: Byte): Integer;
    function FreezeModeSelect(Data: Byte): Integer;
    function PostRollTime(TC: String): Integer;
    function PreReadModeSelect(Data: Byte): Integer;
    function RecINHPreset(Data: Byte): Integer;
    function DeltaTPlayPreset(FeedPlay: Boolean; Data2: Byte; Data3: Byte = 0): Integer;
    function AutoModeOff: Integer;
    function AutoModeOn: Integer;
    function AudioSplitOff: Integer;
    function AudioSplitOn: Integer;
    function VarMemOff: Integer;
    function VarMemOn: Integer;
    function VideoReferenceDisableOff: Integer;
    function VideoReferenceDisableOn: Integer;
    function DAInputSelect(Data1, Data2: Byte): Integer; // 추가 분석 필요
    function DASysEmphasisPreset(Data1, Data2: Byte): Integer; // 추가 분석 필요
    function ExtendedDAInputSelect(Data1, Data2: Byte): Integer; // 추가 분석 필요
    function VITCByPass(Data: Byte): Integer;
    function LTCGeneratorModeSelect(Data1, Data2: Byte): Integer;
    function RecordLTCSelect(Data: Byte): Integer;
    function VideoInputSelect(Data: Word): Integer;
    function OutputVideoLevel(Flag: Boolean; Data: Word): Integer;
    function OutputSetupLevel(Flag: Boolean; Data: Byte = 0): Integer;
    function OutputChromaLevel(Flag: Boolean; Data: Word = 0): Integer;
    function ExtendedOutputVideoLevelControl(DataType: Byte; Data23, Data45, Data67: Word): Integer;
    function OutputHPhase(Flag: Boolean; Data: Byte = 0): Integer;
    function OutputSCPhase(Flag: Boolean; Data: Word = 0): Integer;
    function OutputVideoHue(Flag: Boolean; Data: Byte = 0): Integer;
    function OutputSystemPhase(Data: Integer): Integer;
    function SuperImpose(Data: Byte): Integer;
    function VideoControlDataSet: Integer; // 추가 분석 필요
    function AudioInputLevel(DataType: Byte; DA1, DA2, DA3, DA4: Word): Integer;
    function AudioOutputLevel(DataType: Byte; DA1, DA2, DA3, DA4: Word): Integer;
    function ExtendedAudioInputLevel(AuxAudioChannel, MainAudioChannel: Byte; Data: Integer): Integer;
    function ExtendedAudioOutputLevel(AuxAudioChannel, MainAudioChannel: Byte; Data: Integer): Integer;
    function AudioOutputPhase(DataType, Data: Integer): Integer;
    function CrossFadeTimePreset(DataType: Byte; Data23, Data45, Data67, Data89: Word): Integer;
    function AudioMonitorChannelSelect(AuxAudioLeftChannel, AuxAudioRightChannel, MainAudioLeftChannel, MainAudioRightChannel: Byte): Integer;
    function AudioControlDataSet: Integer;//?
    function LocalKeyMapControl(TTP: Boolean; Data2, Data3: Byte): Integer;
    function StillOffTime(Minute, Second: Word): Integer;
    function StandByOffTime(Minute, Second: Word): Integer;

    // Sense Request Control
    function GetTCGenDataSense(DataType: Byte; var DropFrame: Boolean; var TC, UB: String): Integer;
    function GetCurrentTimeSense(DataType: Byte; var DropFrame: Boolean; var TC, UB: String): Integer;
    function GetInDataSense(var DropFrame: Boolean; var TC: String): Integer;
    function GetOutDataSense(var DropFrame: Boolean; var TC: String): Integer;
    function GetAInDataSense(var DropFrame: Boolean; var TC: String): Integer;
    function GetAOutDataSense(var DropFrame: Boolean; var TC: String): Integer;
    function GetStatusSense(var StatusSense: TStatusSense): Integer;
//    function ExtendedServoStatus(var TapeSpeed: Integer; var TapeDirection: TTapeDirection): Integer;
//    function ExtendedErrorStatus(var ErrorLevel: Byte; var DataErrorLevel: Byte): Integer;
    function GetExtendedVTRStatusSense(Block: Byte; var ExtendedVTRStatusData: String): Integer;
    function GetSignalControlDataSense(VideoSet: Byte; AudioSet: Byte; var SignalControlData: String): Integer;
    function GetSupportedSignalSense(Block: Byte; var SupportedSignalData: String): Integer;
    function GetVideoControlDataSense(Block: Byte; DataNo: Byte; var VideoControlData: String): Integer;
    function GetAudioControlDataSense(Block: Byte; DataNo: Byte; var AudioControlData: String): Integer;
    function GetLocalKeyMapSense: Integer; // 추가 분석 필요
    function GetHMDataSense(DataType: Byte; var HMData: String): Integer;
    function GetRemainTimeSense(var DropFrame: Boolean; var TC: String; var DT: Word): Integer;
    function GetCommandSpeedSense(var CommandSpeedData1, CommandSpeedData2: Byte): Integer;
    function GetVariableMemorySpeedSense(var VariableMemorySpeedData1, VariableMemorySpeedData2: Byte): Integer;
    function GetEditPresetSense(Block: Byte; var EditPresetData: String): Integer;
    function GetPrerollTimeSense(var DropFrame: Boolean; var TC: String): Integer;
    function GetTapeAutoSense(var TapeAutoData: Byte): Integer;
    function GetServoREFSense(var ServoREFData: Byte): Integer;
    function GetTimerModeSense(var TimerMode: TTimerMode): Integer;
    function GetPostrollTimeSense(var DropFrame: Boolean; var TC: String): Integer;
    function GetRecordInhibitSense(var RecordInhibitData1, RecordInhibitData2: Byte): Integer;
    function GetDeltaTPlayPresetSense(var DeltaTPlayPresetStatus: Byte; var DeltaTPlayPresetSpeed1, DeltaTPlayPresetSpeed2: Byte): Integer;
    function GetDAInputSense(var DAInputStatus: Byte): Integer;
    function GetDASysEmphasisSense(var DASysEmphasisStatus: Byte): Integer;
    function GetDAInpEmphasisSense(var DAInpEmphasisStatus: Byte): Integer;
    function GetDAPBEmphasisSense(var DAPBEmphasisStatus: Byte): Integer;
    function GetExtendedDAInputSense(Channel: Byte; ExtendedDAInputData: String): Integer;
    function GetDASamplingFreqSense(var DASamplingFreq: Byte): Integer;
    function GetVITCBypassSense(var VITCBypassData: Byte): Integer;
    function GetLTCGeneratorModeSense(var LTCGeneratorModeData1, LTCGeneratorModeData2: Byte): Integer;
    function GetVITCGeneratorModeSense(var VITCGeneratorModeData1, VITCGeneratorModeData2: Byte): Integer;
    function GetRecordLTCSense(var RecordLTCData: Byte): Integer;
    function GetVideoInputSense(var VideoInputData1, VideoInputData2: Byte): Integer;
    function GetSuperImposeSense(var SuperImposeData: Byte): Integer;
    function GetAudioMonitorChannelSense(var AudioMonitorChannelData: String): Integer;

    function SetBeforeFrame: Integer;
    function SetAfterFrame: Integer;

    property StatusSense: TStatusSense read FStatusSense;
    property CurrentTC: String read FCurrentTC;
    property CurrentUB: String read FCurrentUB;
    property CurrentDropFrame: Boolean read FCurrentDropFrame;
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property DeviceID: Word read FDeviceID write SetDeviceID;

    property AutoStatus: Boolean read FAutoStatus write SetAutoStatus;

    property OnConnectChanged: TOnConnectChanged read FOnConnectChanged write FOnConnectChanged;
    property OnTimeCodeChanged: TOnTimeCodeChanged read FOnTimeCodeChanged write FOnTimeCodeChanged;
    property OnTimerModeChanged: TOnTimerModeChanged read FOnTimerModeChanged write FOnTimerModeChanged;
    property OnStatusChanged: TOnStatusChanged read FOnStatusChanged write FOnStatusChanged;
  end;

  TStatusThread = class(TThread)
  private
    FSonyVCR: TWMSonyVCR;
    FExecuteEvent: THandle;
    FCompleteEvent: THandle;
    FSaveConnected: Boolean;
    FSaveStatusSense: TStatusSense;
    FSaveTC: String;
    FSaveUB: String;
    FSaveDropFrame: Boolean;
    FSaveTimerMode: TTimerMode;

    procedure DoStatus;
    procedure DoControl;
  protected
    procedure Execute; override;
  public
    constructor Create(ASonyVCR: TWMSonyVCR);
    destructor Destroy; override;
  end;

function PAnsiCharToTC(Buffer: PAnsiChar; var DropFrame: Boolean): String;
function PAnsiCharToUB(Buffer: PAnsiChar): String;

implementation

function PAnsiCharToTC(Buffer: PAnsiChar; var DropFrame: Boolean): String;
var
  Data: Word;
  Hour, Minute, Second, Frame: Word;
begin
  try
    Data := Ord(Buffer[0]);
    // Color Frmae Check
    if (Ord(Buffer[0]) and $80) > 0 then Data := Data and $7F;
    if (Ord(Buffer[0]) and $40) > 0 then
    begin
      Data := Data and $BF;
      DropFrame := True;  // DropFrame
    end
    else DropFrame := False; // NoneDropFrame
    Frame  := BCDToInt(Data);
  except
    DropFrame := False;
    Frame  := 0;
  end;

//  Frame  := BCDToInt(Data);
  try
    Second := BCDToInt(Ord(Buffer[1]));
  except
    Second  := 0;
  end;

  try
    Minute := BCDToInt(Ord(Buffer[2]));
  except
    Minute  := 0;
  end;

  try
    Hour   := BCDToInt(Ord(Buffer[3]));
  except
    Hour  := 0;
  end;

  Result := EncodeTimeCode(Hour, Minute, Second, Frame);
end;

function PAnsiCharToUB(Buffer: PAnsiChar): String;
var
  Hour, Minute, Second, Frame: Word;
begin
  try
    Frame  := Ord(Buffer[0]);
  except
    Frame  := 0;
  end;

  try
    Second := Ord(Buffer[1]);
  except
    Second  := 0;
  end;

  try
    Minute := Ord(Buffer[2]);
  except
    Minute  := 0;
  end;

  try
    Hour   := Ord(Buffer[3]);
  except
    Hour  := 0;
  end;

  Result := EncodeTimeCode(Hour, Minute, Second, Frame);
end;

{ TWMSonyVCR }

constructor TWMSonyVCR.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;
//  if SyncMode then OnDataEvent := DataEvent;

  ZeroMemory(@FStatusSense, SizeOf(TStatusSense));
  FCurrentTC := IDLE_TIMECODE;
  FCurrentUB := IDLE_TIMECODE;
  FCurrentDropFrame := False;
  FCurrentTimerMode := tmTimecode;

  FConnected  := False;
  FAutoStatus := False;
end;

destructor TWMSonyVCR.Destroy;
begin
  if Assigned(FStatusThread) then
  begin
    FStatusThread.Terminate;
    FStatusThread.WaitFor;
    FreeAndNil(FStatusThread);
  end;

  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

procedure TWMSonyVCR.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMSonyVCR.SetDeviceID(AValue: Word);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

procedure TWMSonyVCR.SetAutoStatus(AValue: Boolean);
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
      FStatusThread.WaitFor;
      FreeAndNil(FStatusThread);
    end;
  end;
end;

function TWMSonyVCR.CheckSum(AValue: AnsiString): Boolean;
var
  I, Len: Integer;
  CRC: Byte;
begin
  Result := False;

  Len := Length(AValue);
  CRC := 0;
  for I := 1 to Len - 1 do
    CRC := CRC + Ord(AValue[I]);

  Result := (CRC = Ord(AValue[Len]));
end;

procedure TWMSonyVCR.DataEvent;
var
  ByteCount: Integer;
label
  Remain;
begin
  inherited;
//  Remain:
//  if FReceivedBuffer = '' then exit;
  if Length(FReceivedBuffer) < 1 then exit;

  ByteCount := Ord(FReceivedBuffer[1]) and $0F;
  if Length(FReceivedBuffer) = (ByteCount + 3) then
  begin
    if Copy(FReceivedBuffer, 1, 2) = #$10#$01 then // Ack
    begin
      if CheckSum(FReceivedBuffer) then FLastResult := D_OK
      else FLastResult := E_NAK_CHECKSUM;
    end
    else if Copy(FReceivedBuffer, 1, 2) = #$11#$12 then // Nak
    begin
      if CheckSum(FReceivedBuffer) then
      begin
        if (Ord(FReceivedBuffer[3]) and SONY_VCR_NAK_UNDEFINED) > 0 then FLastResult := E_NAK_UNDEFINED
        else if (Ord(FReceivedBuffer[3]) and SONY_VCR_NAK_SYNTAX) > 0 then FLastResult := E_NAK_SYNTAX
        else if (Ord(FReceivedBuffer[3]) and SONY_VCR_NAK_CHECKSUM) > 0 then FLastResult := E_NAK_CHECKSUM
        else if (Ord(FReceivedBuffer[3]) and SONY_VCR_NAK_PARITY) > 0 then FLastResult := E_NAK_PARITY
        else if (Ord(FReceivedBuffer[3]) and SONY_VCR_NAK_OVERRUN) > 0 then FLastResult := E_NAK_OVERRUN
        else if (Ord(FReceivedBuffer[3]) and SONY_VCR_NAK_FRAMING) > 0 then FLastResult := E_NAK_FRAMING
        else if (Ord(FReceivedBuffer[3]) and SONY_VCR_NAK_TIMEOUT) > 0 then FLastResult := E_NAK_TIMEOUT
        else FLastResult := E_NAK_IGNORED;
      end
      else FLastResult := E_NAK_CHECKSUM;
    end
    else // Data
    begin
      if CheckSum(FReceivedBuffer) then
      begin
        // Checksum을 제외한 데이타
//            SetLength(FReceivedData, ByteCount + 2);
//            CopyMemory(PAnsiChar(FReceivedData), @FReceivedBuffer[1], ByteCount + 2);

        FReceivedData := System.Copy(FReceivedBuffer, 1, ByteCount + 2);
        FLastResult := D_OK;
      end
      else FLastResult := E_NAK_CHECKSUM;
    end;
    SetEvent(FSyncMsgEvent);
    FReceivedBuffer := '';
  end
  else if (ByteCount <= 0) or (Length(FReceivedBuffer) > (ByteCount + 3)) then
  begin
    FLastResult := D_FALSE;
    SetEvent(FSyncMsgEvent);
    FReceivedBuffer := '';
  end;
end;

function TWMSonyVCR.SendCommand(CMD1, CMD2: BYTE; DataBuf: String; DataSize: Integer): Integer;
var
  Buffer: PByte;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  Buffer := GetMemory(DataSize + 3);
  try
    Buffer[0] := CMD1;
    Buffer[1] := CMD2;
    for I := 2 to DataSize + 1 do
      Buffer[I] := Ord(DataBuf[I - 1]);

    CheckSum := CMD1 + CMD2;
    for I := 1 to DataSize do
      CheckSum := CheckSum + Ord(DataBuf[I]);

    Buffer[DataSize + 2] := CheckSum;

    ErrCnt := 0;
    while ErrCnt < MAX_RETRY do
    begin
      if SendData(Pointer(Buffer), DataSize + 3) = D_FALSE then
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
  finally
    FreeMemory(Buffer);
  end;
end;

function TWMSonyVCR.TransmitStatus(Cmd1, Cmd2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  FReceivedBuffer := '';
  FReceivedData := '';

  FCriticalSection.Enter;
  try
    if SendCommand(Cmd1, Cmd2, DataBuf, DataSize) = D_OK then
    begin
      ResetEvent(FSyncMsgEvent);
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

function TWMSonyVCR.TransmitCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  if Assigned(FStatusThread) then ResetEvent(FStatusThread.FExecuteEvent);
  try
    if Assigned(FStatusThread) then R := WaitForSingleObject(FStatusThread.FCompleteEvent, INFINITE);

    FReceivedBuffer := '';
    FReceivedData := '';

    FCriticalSection.Enter;
    try
      if SendCommand(CMD1, CMD2, DataBuf, DataSize) = D_OK then
      begin
        ResetEvent(FSyncMsgEvent);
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

function TWMSonyVCR.TransmitResponse(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;
begin
  Result := SendCommand(CMD1, CMD2, DataBuf, DataSize);
end;

function TWMSonyVCR.TransmitAck: Integer;
begin
  Result := SendString(AnsiChar($10) + AnsiChar($01));
end;

function TWMSonyVCR.TransmitNak(AResult: Byte): Integer;
begin
  Result := SendString(AnsiChar($11) + AnsiChar($12) + AnsiChar(AResult));
end;

{ System Control }

function TWMSonyVCR.LocalDisable: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($00, $0C, Buffer, Length(Buffer));
end;

function TWMSonyVCR.DeviceTypeRequest(var DeviceType: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($00, $11, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    DeviceType := PAnsiCharToWord(@FReceivedData[1]);
  end;
end;

function TWMSonyVCR.LocalEnable: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($00, $1D, Buffer, Length(Buffer));
end;

{ Transport Control }

function TWMSonyVCR.Stop: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $00, Buffer, Length(Buffer));
end;

function TWMSonyVCR.Play: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $01, Buffer, Length(Buffer));
end;

function TWMSonyVCR.Rec: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $02, Buffer, Length(Buffer));
end;

function TWMSonyVCR.StandbyOFF: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $04, Buffer, Length(Buffer));
end;

function TWMSonyVCR.StandByON: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $05, Buffer, Length(Buffer));
end;

function TWMSonyVCR.DMCStart: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $0D, Buffer, Length(Buffer));
end;

function TWMSonyVCR.Eject: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $0F, Buffer, Length(Buffer));
end;

function TWMSonyVCR.FastFWD: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $10, Buffer, Length(Buffer));
end;

function TWMSonyVCR.Rewind: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $20, Buffer, Length(Buffer));
end;

function TWMSonyVCR.JogFWD(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $11, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $11, Buffer, Length(Buffer));
  end
end;

function TWMSonyVCR.VarFWD(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $12, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $12, Buffer, Length(Buffer));
  end
end;

function TWMSonyVCR.ShuttleFWD(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $13, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $13, Buffer, Length(Buffer));
  end
end;

function TWMSonyVCR.JogREV(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $21, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $21, Buffer, Length(Buffer));
  end
end;

function TWMSonyVCR.VarREV(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $22, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $22, Buffer, Length(Buffer));
  end
end;

function TWMSonyVCR.ShuttleREV(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $23, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $23, Buffer, Length(Buffer));
  end
end;

function TWMSonyVCR.Preroll: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $30, Buffer, Length(Buffer));
end;

function TWMSonyVCR.CueUpwithData(TC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);
  Buffer := AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));
  Result := TransmitCommand($24, $31, Buffer, Length(Buffer));
end;

function TWMSonyVCR.SyncPlay: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $34, Buffer, Length(Buffer));
end;

function TWMSonyVCR.ProgramPlayPlus(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($21, $38, Buffer, Length(Buffer));
end;

function TWMSonyVCR.ProgramPlayMinus(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($21, $39, Buffer, Length(Buffer));
end;

function TWMSonyVCR.DMCPreroll: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $3C, Buffer, Length(Buffer));
end;

function TWMSonyVCR.Preview: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $40, Buffer, Length(Buffer));
end;

function TWMSonyVCR.Review: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $41, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AutoEdit: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $42, Buffer, Length(Buffer));
end;

function TWMSonyVCR.DMCRun: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $4B, Buffer, Length(Buffer));
end;

function TWMSonyVCR.DMCPreview: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $4C, Buffer, Length(Buffer));
end;

function TWMSonyVCR.TensionRelease: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $52, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AntiCLogTimerDisable: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $54, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AntiCLogTimerEnable: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $55, Buffer, Length(Buffer));
end;

function TWMSonyVCR.DMCSetFWD(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $5C, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $5C, Buffer, Length(Buffer));
  end
end;

function TWMSonyVCR.DMCSetREV(Data1: Byte; Data2: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if Data2 = 0 then
  begin
    Buffer := AnsiChar(Data1);
    Result := TransmitCommand($21, $5D, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data1) + AnsiChar(Data2);
    Result := TransmitCommand($22, $5D, Buffer, Length(Buffer));
  end
end;

function TWMSonyVCR.FullEEOff: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $60, Buffer, Length(Buffer));
end;

function TWMSonyVCR.FullEEOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $61, Buffer, Length(Buffer));
end;

function TWMSonyVCR.SelectEEOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $63, Buffer, Length(Buffer));
end;

function TWMSonyVCR.EditOff: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $64, Buffer, Length(Buffer));
end;

function TWMSonyVCR.EditOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $65, Buffer, Length(Buffer));
end;

function TWMSonyVCR.FreezeOff: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $6A, Buffer, Length(Buffer));
end;

function TWMSonyVCR.FreezeOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($20, $6B, Buffer, Length(Buffer));
end;

{ Preset & Select Control }

function TWMSonyVCR.Timer1Preset(TC: String; DropFrame: Boolean = False): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
  Data1: Byte;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);
  Data1 := Ord(IntToBCD(Frame));

  if DropFrame then Data1 := Data1 or $40;

  Buffer := AnsiChar(Data1) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($44, $00, Buffer, Length(Buffer));
end;

function TWMSonyVCR.TimeCodePreset(TC: String; ColorFraming: Boolean; DropFrame: Boolean = False): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
  Data1: Byte;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);
  Data1 := Ord(IntToBCD(Frame));

  if ColorFraming then Data1 := Data1 or $80;
  if DropFrame then Data1 := Data1 or $40;

  Buffer := AnsiChar(Data1) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($44, $04, Buffer, Length(Buffer));
end;

function TWMSonyVCR.UsersBitPreset(UB: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(UB, Hour, Minute, Second, Frame);

  Buffer := AnsiChar(Frame) +
            AnsiChar(Second) +
            AnsiChar(Minute) +
            AnsiChar(Hour);

  Result := TransmitCommand($44, $05, Buffer, Length(Buffer));
end;

function TWMSonyVCR.UsersBitWithFlagPreset(UB: String; Flag: Byte): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(UB, Hour, Minute, Second, Frame);

  Buffer := AnsiChar(Frame) +
            AnsiChar(Second) +
            AnsiChar(Minute) +
            AnsiChar(Hour) +
            AnsiChar(Flag);

  Result := TransmitCommand($45, $05, Buffer, Length(Buffer));
end;

{function TWMSonyVCR.UsersBitPreset(Value: array of Char): Integer;
var
  Buffer: AnsiString;
  I, C: Integer;
begin
  C := 0;
  for I := Low(Value) to High(Value) do
  begin
    if C > 3 then break;
    Buffer := Buffer + Value[I];
    Inc(C);
  end;

  Result := TransmitCommand($44, $05, Buffer, Length(Buffer));
end;

function TWMSonyVCR.UsersBitWithFlagPreset(Value: array of Char; Flag: Byte): Integer;
var
  Buffer: AnsiString;
  I, C: Integer;
begin
  C := 0;
  for I := Low(Value) to High(Value) do
  begin
    if C > 3 then break;
    Buffer := Buffer + Value[I];
    Inc(C);
  end;
  Buffer := Buffer + AnsiChar(Flag);

  Result := TransmitCommand($45, $05, Buffer, Length(Buffer));
end; }

function TWMSonyVCR.Timer1Reset: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $08, Buffer, Length(Buffer));
end;

function TWMSonyVCR.InEntry: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $10, Buffer, Length(Buffer));
end;

function TWMSonyVCR.OutEntry: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $11, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AInEntry: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $12, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AOutEntry: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $13, Buffer, Length(Buffer));
end;

function TWMSonyVCR.InDataPreset(TC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);

  Buffer := AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($44, $14, Buffer, Length(Buffer));
end;

function TWMSonyVCR.OutDataPreset(TC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);

  Buffer := AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($44, $15, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AInDataPreset(TC : String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);

  Buffer := AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($44, $16, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AOutDataPreset(TC : String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);

  Buffer := AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($44, $17, Buffer, Length(Buffer));
end;

function TWMSonyVCR.InShiftPlus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $18, Buffer, Length(Buffer));
end;

function TWMSonyVCR.InShiftMinus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $19, Buffer, Length(Buffer));
end;

function TWMSonyVCR.OutShiftPlus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $1A, Buffer, Length(Buffer));
end;

function TWMSonyVCR.OutShiftMinus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $1B, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AInShiftPlus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $1C, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AInShiftMinus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $1D, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AOutShiftPlus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $1E, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AOutShiftMinus: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $1F, Buffer, Length(Buffer));
end;

function TWMSonyVCR.InReset: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $20, Buffer, Length(Buffer));
end;

function TWMSonyVCR.OutReset: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $21, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AInReset: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $22, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AOutReset: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $23, Buffer, Length(Buffer));
end;

function TWMSonyVCR.InRecall: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $24, Buffer, Length(Buffer));
end;

function TWMSonyVCR.OutRecall: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $25, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AInRecall: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $26, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AOutRecall: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $27, Buffer, Length(Buffer));
end;

function TWMSonyVCR.LostLockReset: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $2D, Buffer, Length(Buffer));
end;

function TWMSonyVCR.EditPreset(Data1, Data2: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data1) + AnsiChar(Data2);
  Result := TransmitCommand($42, $30, Buffer, Length(Buffer));
end;

function TWMSonyVCR.PrerollTimePreset(TC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);

  Buffer := AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));

  Result := TransmitCommand($44, $31, Buffer, Length(Buffer));
end;

function TWMSonyVCR.TapeAutoSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $32, Buffer, Length(Buffer));
end;

function TWMSonyVCR.ServoReferenceSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $33, Buffer, Length(Buffer));
end;

function TWMSonyVCR.HeadSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $34, Buffer, Length(Buffer));
end;

function TWMSonyVCR.ColorFrameSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $35, Buffer, Length(Buffer));
end;

function TWMSonyVCR.TimerModeSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $36, Buffer, Length(Buffer));
end;

function TWMSonyVCR.InputCheck(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $37, Buffer, Length(Buffer));
end;

function TWMSonyVCR.PBFieldFrameSel(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $38, Buffer, Length(Buffer));
end;

function TWMSonyVCR.EditFieldSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $3A, Buffer, Length(Buffer));
end;

function TWMSonyVCR.FreezeModeSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $3B, Buffer, Length(Buffer));
end;

function TWMSonyVCR.PostRollTime(TC: String): Integer;
var
  Buffer: AnsiString;
  Hour, Minute, Second, Frame: Integer;
begin
  DecodeTimeCode(TC, Hour, Minute, Second, Frame);
  Buffer := AnsiChar(IntToBCD(Frame)) +
            AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute)) +
            AnsiChar(IntToBCD(Hour));
  Result := TransmitCommand($44, $3C, Buffer, Length(Buffer));
end;

function TWMSonyVCR.PreReadModeSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $3D, Buffer, Length(Buffer));
end;

function TWMSonyVCR.RecINHPreset(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $3E, Buffer, Length(Buffer));
end;

function TWMSonyVCR.DeltaTPlayPreset(FeedPlay: Boolean; Data2: Byte; Data3: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if FeedPlay then Buffer := AnsiChar($04);

  if Data3 = 0 then
  begin
    Buffer := AnsiChar(Data2);
    Result := TransmitCommand($42, $3F, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data2) + AnsiChar(Data3);
    Result := TransmitCommand($43, $3F, Buffer, Length(Buffer));
  end
end;

function TWMSonyVCR.AutoModeOff: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $40, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AutoModeOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $41, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AudioSplitOff: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $44, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AudioSplitOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $45, Buffer, Length(Buffer));
end;

function TWMSonyVCR.VarMemOff: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $46, Buffer, Length(Buffer));
end;

function TWMSonyVCR.VarMemOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $47, Buffer, Length(Buffer));
end;

function TWMSonyVCR.VideoReferenceDisableOff: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $48, Buffer, Length(Buffer));
end;

function TWMSonyVCR.VideoReferenceDisableOn: Integer;
var
  Buffer: AnsiString;
begin
  Buffer := '';
  Result := TransmitCommand($40, $49, Buffer, Length(Buffer));
end;

function TWMSonyVCR.DAInputSelect(Data1, Data2: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data1) + AnsiChar(Data2);
  Result := TransmitCommand($42, $50, Buffer, Length(Buffer));
end;

function TWMSonyVCR.DASysEmphasisPreset(Data1, Data2: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data1) + AnsiChar(Data2);
  Result := TransmitCommand($42, $51, Buffer, Length(Buffer));
end;

function TWMSonyVCR.ExtendedDAInputSelect(Data1, Data2: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data1) + AnsiChar(Data2);
  Result := TransmitCommand($42, $54, Buffer, Length(Buffer));
end;

function TWMSonyVCR.VITCByPass(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $60, Buffer, Length(Buffer));
end;

function TWMSonyVCR.LTCGeneratorModeSelect(Data1, Data2: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data1) + AnsiChar(Data2);
  Result := TransmitCommand($42, $61, Buffer, Length(Buffer));
end;

function TWMSonyVCR.RecordLTCSelect(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $63, Buffer, Length(Buffer));
end;

function TWMSonyVCR.VideoInputSelect(Data: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := WordToAnsiString(Data);
  Result := TransmitCommand($42, $70, Buffer, Length(Buffer));
end;

function TWMSonyVCR.OutputVideoLevel(Flag: Boolean; Data: Word): Integer;
var
  Buffer: AnsiString;
begin
  if not Flag then
  begin
    Buffer := '';
    Result := TransmitCommand($40, $91, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := WordToAnsiStringR(Data);
    Result := TransmitCommand($42, $91, Buffer, Length(Buffer));
  end
end;

function TWMSonyVCR.OutputSetupLevel(Flag: Boolean; Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  if not Flag then
  begin
    Buffer := '';
    Result := TransmitCommand($40, $92, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data);
    Result := TransmitCommand($41, $92, Buffer, Length(Buffer));
  end
end;

function TWMSonyVCR.OutputChromaLevel(Flag: Boolean; Data: Word = 0): Integer;
var
  Buffer: AnsiString;
begin
  if not Flag then
  begin
    Buffer := '';
    Result := TransmitCommand($40, $93, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := WordToAnsiStringR(Data);
    Result := TransmitCommand($42, $93, Buffer, Length(Buffer));
  end
end;

{예) (YPbPr, Y값, Pb 또는 Cb 값, Pr 또는 Cr 값)}
function TWMSonyVCR.ExtendedOutputVideoLevelControl(DataType: Byte; Data23, Data45, Data67: Word): Integer;
var
  Buffer: AnsiString;
begin
  if Data23 <> 0 then DataType := DataType or $01;
  if Data45 <> 0 then DataType := DataType or $02;
  if Data67 <> 0 then DataType := DataType or $04;

  Buffer := AnsiChar(DataType) +
            WordToAnsiStringR(Data23) +
            WordToAnsiStringR(Data45) +
            WordToAnsiStringR(Data67);
  Result := TransmitCommand($47, $95, Buffer, Length(Buffer));
end;

function TWMSonyVCR.OutputHPhase(Flag: Boolean; Data: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if not Flag then
  begin
    Buffer := '';
    Result := TransmitCommand($40, $98, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data);
    Result := TransmitCommand($41, $98, Buffer, Length(Buffer));
  end
end;

function TWMSonyVCR.OutputSCPhase(Flag: Boolean; Data: Word = 0): Integer;
var
  Buffer: AnsiString;
begin
  if not Flag then
  begin
    Buffer := '';
    Result := TransmitCommand($40, $99, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := WordToAnsiStringR(Data);
    Result := TransmitCommand($42, $99, Buffer, Length(Buffer));
  end
end;

function TWMSonyVCR.OutputVideoHue(Flag: Boolean; Data: Byte = 0): Integer;
var
  Buffer: AnsiString;
begin
  if not Flag then
  begin
    Buffer := '';
    Result := TransmitCommand($40, $9A, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Data);
    Result := TransmitCommand($41, $9A, Buffer, Length(Buffer));
  end
end;

function TWMSonyVCR.OutputSystemPhase(Data: Integer): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := IntToAnsiString(Data);
  Result := TransmitCommand($44, $9C, Buffer, Length(Buffer));
end;

function TWMSonyVCR.SuperImpose(Data: Byte): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(Data);
  Result := TransmitCommand($41, $9E, Buffer, Length(Buffer));
end;


function TWMSonyVCR.VideoControlDataSet: Integer;
begin
  //
end;

function TWMSonyVCR.AudioInputLevel(DataType: Byte; DA1, DA2, DA3, DA4: Word): Integer;
var
  Buffer: AnsiString;
  Size: Integer;
begin
  Buffer := AnsiChar(DataType);
  Size := 0;
  if (DataType and $01) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA1);
  end;
  if (DataType and $02) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA2);
  end;
  if (DataType and $04) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA3);
  end;
  if (DataType and $08) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA4);
  end;

  Result := TransmitCommand($40 + Size, $A0, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AudioOutputLevel(DataType: Byte; DA1, DA2, DA3, DA4: Word): Integer;
var
  Buffer: AnsiString;
  Size: Integer;
begin
  Buffer := AnsiChar(DataType);
  Size := 0;
  if (DataType and $01) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA1);
  end;
  if (DataType and $02) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA2);
  end;
  if (DataType and $04) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA3);
  end;
  if (DataType and $08) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(DA4);
  end;

  Result := TransmitCommand($40 + Size, $A1, Buffer, Length(Buffer));
end;

function TWMSonyVCR.ExtendedAudioInputLevel(AuxAudioChannel, MainAudioChannel: Byte; Data: Integer): Integer;
var
  Buffer: AnsiString;
begin
  // SRW Series except
  Buffer := AnsiChar(AuxAudioChannel) + AnsiChar(MainAudioChannel) + IntToAnsiStringR3(Data);
  Result := TransmitCommand($45, $A3, Buffer, Length(Buffer));
end;

function TWMSonyVCR.ExtendedAudioOutputLevel(AuxAudioChannel, MainAudioChannel: Byte; Data: Integer): Integer;
var
  Buffer: AnsiString;
begin
  // SRW Series except
  Buffer := AnsiChar(AuxAudioChannel) + AnsiChar(MainAudioChannel) + IntToAnsiStringR3(Data);
  Result := TransmitCommand($45, $A4, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AudioOutputPhase(DataType, Data: Integer): Integer;
var
  Buffer: AnsiString;
begin
  case DataType of
    0:
      begin
        Buffer := '';
        Result := TransmitCommand($40, $A8, Buffer, Length(Buffer));
      end;
    1:
      begin
        Buffer := IntToAnsiStringR2(Data);
        Result := TransmitCommand($42, $A8, Buffer, Length(Buffer));
      end;
    2:
      begin
        Buffer := IntToAnsiStringR3(Data);
        Result := TransmitCommand($43, $A8, Buffer, Length(Buffer));
      end;
    else Result := D_FALSE;
  end;
end;

function TWMSonyVCR.CrossFadeTimePreset(DataType: Byte; Data23, Data45, Data67, Data89: Word): Integer;
var
  Buffer: AnsiString;
  Size: Integer;
begin
  Buffer := AnsiChar(DataType);
  Size := 0;
  if (DataType and $01) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(Data23);
  end;
  if (DataType and $02) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(Data45);
  end;
  if (DataType and $04) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(Data67);
  end;
  if (DataType and $08) > 0 then
  begin
    Inc(Size);
    Buffer := Buffer + WordToAnsiStringR(Data89);
  end;

  Result := TransmitCommand($40 + Size, $AA, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AudioMonitorChannelSelect(AuxAudioLeftChannel, AuxAudioRightChannel, MainAudioLeftChannel, MainAudioRightChannel: Byte): Integer;
var
  Buffer: AnsiString;
begin
  // SRW Series except
  Buffer := AnsiChar(AuxAudioLeftChannel) + AnsiChar(AuxAudioRightChannel) +
            AnsiChar(MainAudioLeftChannel) + AnsiChar(MainAudioRightChannel);
  Result := TransmitCommand($44, $AE, Buffer, Length(Buffer));
end;

function TWMSonyVCR.AudioControlDataSet: Integer;
begin
  //
end;

function TWMSonyVCR.LocalKeyMapControl(TTP: Boolean; Data2, Data3: Byte): Integer;
var
  Buffer: AnsiString;
begin
  if not TTP then
  begin
    Buffer := AnsiChar($00);
    Result := TransmitCommand($41, $B8, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar($01) + AnsiChar(Data2) + AnsiChar(Data3);
    Result := TransmitCommand($43, $B8, Buffer, Length(Buffer));
  end
end;

function TWMSonyVCR.StillOffTime(Minute, Second: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute));
  Result := TransmitCommand($42, $F8, Buffer, Length(Buffer));
end;

function TWMSonyVCR.StandByOffTime(Minute, Second: Word): Integer;
var
  Buffer: AnsiString;
begin
  Buffer := AnsiChar(IntToBCD(Second)) +
            AnsiChar(IntToBCD(Minute));
  Result := TransmitCommand($42, $FA, Buffer, Length(Buffer));
end;

{ Sense Request Control }

function TWMSonyVCR.GetTCGenDataSense(DataType: Byte; var DropFrame: Boolean; var TC, UB: String): Integer;
var
  Buffer: AnsiString;
begin
  if (DataType and $01) = $01 then TC := IDLE_TIMECODE;
  if (DataType and $10) = $10 then UB := IDLE_TIMECODE;

  Buffer := AnsiChar(DataType);
  Result := TransmitCommand($61, $0A, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 1 then exit;
    case Ord(FReceivedData[1]) of
      $74:
        begin
          if Length(FReceivedData) < 6 then exit;
          case Ord(FReceivedData[2]) of
            $08: TC := PAnsiCharToTC(@FReceivedData[3], DropFrame);
            $09: UB := PAnsiCharToUB(@FReceivedData[3]);
          end;
        end;
      $78:
        begin
          if Length(FReceivedData) < 10 then exit;
          case Ord(FReceivedData[2]) of
            $08:
              begin
                TC := PAnsiCharToTC(@FReceivedData[3], DropFrame);
                UB := PAnsiCharToUB(@FReceivedData[7]);
              end;
          end;
        end;
    end;          
  end;
end;

function TWMSonyVCR.GetCurrentTimeSense(DataType: Byte; var DropFrame: Boolean; var TC, UB: String): Integer;
var
  Buffer: AnsiString;
begin
  if (DataType and $07) > 0 then TC := IDLE_TIMECODE;
  if (DataType and $30) > 0 then UB := IDLE_TIMECODE;

  Buffer := AnsiChar(DataType);
  Result := TransmitCommand($61, $0C, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $74:
        begin
          if Length(FReceivedData) < 6 then exit;
          case Ord(FReceivedData[2]) of
            $05, $07: UB := PAnsiCharToUB(@FReceivedData[3]);
            $00, $04, $06, $14, $16: TC := PAnsiCharToTC(@FReceivedData[3], DropFrame);
          end;
        end;
      $78:
        begin
          if Length(FReceivedData) < 10 then exit;
          case Ord(FReceivedData[2]) of
            $04, $06, $14, $16:
              begin
                TC := PAnsiCharToTC(@FReceivedData[3], DropFrame);
                UB := PAnsiCharToUB(@FReceivedData[7]);
              end;
          end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetInDataSense(var DropFrame: Boolean; var TC: String): Integer;
var
  Buffer: AnsiString;
begin
  TC := IDLE_TIMECODE;

  Buffer := '';
  Result := TransmitCommand($60, $10, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 1 then exit;
    case Ord(FReceivedData[1]) of
      $74:
        begin
          if Length(FReceivedData) < 6 then exit;
          case Ord(FReceivedData[2]) of
            $10: PAnsiCharToTC(@FReceivedData[3], DropFrame);
          end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetOutDataSense(var DropFrame: Boolean; var TC: String): Integer;
var
  Buffer: AnsiString;
begin
  TC := IDLE_TIMECODE;

  Buffer := '';
  Result := TransmitCommand($60, $11, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 1 then exit;
    case Ord(FReceivedData[1]) of
      $74:
        begin
          if Length(FReceivedData) < 6 then exit;
          case Ord(FReceivedData[2]) of
            $11: PAnsiCharToTC(@FReceivedData[3], DropFrame);
          end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetAInDataSense(var DropFrame: Boolean; var TC: String): Integer;
var
  Buffer: AnsiString;
begin
  TC := IDLE_TIMECODE;

  Buffer := '';
  Result := TransmitCommand($60, $12, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 1 then exit;
    case Ord(FReceivedData[1]) of
      $74:
        begin
          if Length(FReceivedData) < 6 then exit;
          case Ord(FReceivedData[2]) of
            $12: PAnsiCharToTC(@FReceivedData[3], DropFrame);
          end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetAOutDataSense(var DropFrame: Boolean; var TC: String): Integer;
var
  Buffer: AnsiString;
begin
  TC := IDLE_TIMECODE;

  Buffer := '';
  Result := TransmitCommand($60, $13, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 1 then exit;
    case Ord(FReceivedData[1]) of
      $74:
        begin
          if Length(FReceivedData) < 6 then exit;
          case Ord(FReceivedData[2]) of
            $13: PAnsiCharToTC(@FReceivedData[3], DropFrame);
          end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetStatusSense(var StatusSense: TStatusSense): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@StatusSense, SizeOf(TStatusSense));

  Buffer := AnsiChar($0F);
  Result := TransmitCommand($61, $20, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $7F:
        case Ord(FReceivedData[2]) of
          $20:
            begin
              // Data 0
              if Length(FReceivedData) < 3 then exit;
              StatusSense.Local           := (Ord(FReceivedData[3]) and $01) > 0;
              StatusSense.HeadError       := (Ord(FReceivedData[3]) and $04) > 0;
              StatusSense.TapeTrouble     := (Ord(FReceivedData[3]) and $08) > 0;
              StatusSense.RefVdMissing    := (Ord(FReceivedData[3]) and $10) > 0;
              StatusSense.CassetteOut     := (Ord(FReceivedData[3]) and $20) > 0;

              // Data 1
              if Length(FReceivedData) < 4 then exit;
              StatusSense.Play            := (Ord(FReceivedData[4]) and $01) > 0;
              StatusSense.Rec             := (Ord(FReceivedData[4]) and $02) > 0;
              StatusSense.FastFoward      := (Ord(FReceivedData[4]) and $04) > 0;
              StatusSense.Rewind          := (Ord(FReceivedData[4]) and $08) > 0;
              StatusSense.Eject           := (Ord(FReceivedData[4]) and $10) > 0;
              StatusSense.Stop            := (Ord(FReceivedData[4]) and $20) > 0;
              StatusSense.TensionRelease  := (Ord(FReceivedData[4]) and $40) > 0;
              StatusSense.StandBy         := (Ord(FReceivedData[4]) and $80) > 0;

              // Data 2
              if Length(FReceivedData) < 5 then exit;
              StatusSense.CueUpComplete   := (Ord(FReceivedData[5]) and $01) > 0;
              StatusSense.Still           := (Ord(FReceivedData[5]) and $02) > 0;
              if (Ord(FReceivedData[5]) and $04) > 0 then
                StatusSense.TapeDirection := tdREV
              else StatusSense.TapeDirection := tdFWD;
              StatusSense.VarMode         := (Ord(FReceivedData[5]) and $04) > 0;
              StatusSense.Jog             := (Ord(FReceivedData[5]) and $10) > 0;
              StatusSense.Shuttle         := (Ord(FReceivedData[5]) and $20) > 0;
              StatusSense.TsoMode         := (Ord(FReceivedData[5]) and $40) > 0;
              StatusSense.ServoLock       := (Ord(FReceivedData[5]) and $80) > 0;

              // Data 3
              if Length(FReceivedData) < 6 then exit;
              StatusSense.InMode          := (Ord(FReceivedData[6]) and $01) > 0;
              StatusSense.OutMode         := (Ord(FReceivedData[6]) and $02) > 0;
              StatusSense.AudioIn         := (Ord(FReceivedData[6]) and $04) > 0;
              StatusSense.AudioOut        := (Ord(FReceivedData[6]) and $08) > 0;
              StatusSense.CFMode          := (Ord(FReceivedData[6]) and $10) > 0;
              StatusSense.FreezeOn        := (Ord(FReceivedData[6]) and $40) > 0;
              StatusSense.AutoMode        := (Ord(FReceivedData[6]) and $80) > 0;

              // Data 4
              if Length(FReceivedData) < 7 then exit;
              StatusSense.PrerollOrCueUp  := (Ord(FReceivedData[7]) and $01) > 0;
              StatusSense.Preview         := (Ord(FReceivedData[7]) and $02) > 0;
              StatusSense.AutoEdit        := (Ord(FReceivedData[7]) and $04) > 0;
              StatusSense.Review          := (Ord(FReceivedData[7]) and $08) > 0;
              StatusSense.Edit            := (Ord(FReceivedData[7]) and $10) > 0;
              StatusSense.FullEEOn        := (Ord(FReceivedData[7]) and $40) > 0;
              StatusSense.SelectEEOn      := (Ord(FReceivedData[7]) and $80) > 0;

              // Data 5
              if Length(FReceivedData) < 8 then exit;
              StatusSense.A1Cue           := (Ord(FReceivedData[8]) and $01) > 0;
              StatusSense.A2Cue           := (Ord(FReceivedData[8]) and $02) > 0;
              StatusSense.TimeCodeLTC     := (Ord(FReceivedData[8]) and $04) > 0;
              StatusSense.Video           := (Ord(FReceivedData[8]) and $10) > 0;
              StatusSense.Assemble        := (Ord(FReceivedData[8]) and $20) > 0;
              StatusSense.Insert          := (Ord(FReceivedData[8]) and $40) > 0;

              // Data 6
              if Length(FReceivedData) < 9 then exit;
              StatusSense.LampREV         := (Ord(FReceivedData[9]) and $10) > 0;
              StatusSense.LampFWD         := (Ord(FReceivedData[9]) and $20) > 0;
              StatusSense.LampStill       := (Ord(FReceivedData[9]) and $40) > 0;

              // Data 7
              if Length(FReceivedData) < 10 then exit;
              StatusSense.InOutStatus     := (Ord(FReceivedData[10]) and $01) > 0;
              StatusSense.SyncActive      := (Ord(FReceivedData[10]) and $10) > 0;
              StatusSense.AudioSplit      := (Ord(FReceivedData[10]) and $20) > 0;
              StatusSense.VarMemoryActive := (Ord(FReceivedData[10]) and $40) > 0;
              StatusSense.VarMemoryMode   := (Ord(FReceivedData[10]) and $80) > 0;

              // Data 8
              if Length(FReceivedData) < 11 then exit;
              StatusSense.RecInhibit      := (Ord(FReceivedData[11]) and $01) > 0;
              StatusSense.SystemAlarm     := (Ord(FReceivedData[11]) and $02) > 0;
              StatusSense.ServoAlarm      := (Ord(FReceivedData[11]) and $04) > 0;
              StatusSense.ColorFrameLock  := (Ord(FReceivedData[11]) and $08) > 0;
              StatusSense.EndOfTape       := (Ord(FReceivedData[11]) and $10) > 0;
              StatusSense.NearEndOfTape   := (Ord(FReceivedData[11]) and $20) > 0;
              StatusSense.LostLock        := (Ord(FReceivedData[11]) and $40) > 0;
              StatusSense.BuzzerOn        := (Ord(FReceivedData[11]) and $80) > 0;

              // Data 9
              if Length(FReceivedData) < 12 then exit;
              StatusSense.VideoLack       := (Ord(FReceivedData[12]) and $10) > 0;
              StatusSense.FunctionAbort   := (Ord(FReceivedData[12]) and $80) > 0;

              // Data A
              if Length(FReceivedData) < 13 then exit;
              StatusSense.FeedMode        := (Ord(FReceivedData[13]) and $04) > 0;
              StatusSense.FeedReady       := (Ord(FReceivedData[13]) and $08) > 0;
              StatusSense.FeedExecute     := (Ord(FReceivedData[13]) and $20) > 0;

              // Data B
              if Length(FReceivedData) < 14 then exit;
              if (Ord(FReceivedData[14]) and $20) > 0 then
                StatusSense.DTTraceMode := dtFrame
              else StatusSense.DTTraceMode := dtField;

              // Data C
              if Length(FReceivedData) < 15 then exit;
              StatusSense.DA1             := (Ord(FReceivedData[15]) and $01) > 0;
              StatusSense.DA2             := (Ord(FReceivedData[15]) and $02) > 0;
              StatusSense.DA3             := (Ord(FReceivedData[15]) and $04) > 0;
              StatusSense.DA4             := (Ord(FReceivedData[15]) and $08) > 0;
              StatusSense.DA5             := (Ord(FReceivedData[15]) and $10) > 0;
              StatusSense.DA6             := (Ord(FReceivedData[15]) and $20) > 0;
              StatusSense.DA7             := (Ord(FReceivedData[15]) and $40) > 0;
              StatusSense.DA8             := (Ord(FReceivedData[15]) and $80) > 0;

              // Data D
              if Length(FReceivedData) < 16 then exit;
              StatusSense.Thread          := (Ord(FReceivedData[16]) and $20) > 0;
              StatusSense.TapeEnd         := (Ord(FReceivedData[16]) and $40) > 0;
              StatusSense.TapeTop         := (Ord(FReceivedData[16]) and $80) > 0;

              // Data E
              if Length(FReceivedData) < 17 then exit;
              StatusSense.DA9             := (Ord(FReceivedData[17]) and $01) > 0;
              StatusSense.DA10            := (Ord(FReceivedData[17]) and $02) > 0;
              StatusSense.DA11            := (Ord(FReceivedData[17]) and $04) > 0;
              StatusSense.DA12            := (Ord(FReceivedData[17]) and $08) > 0;
            end;
        end;
    end;
  end;
end;

{function TWMSonyVCR.ExtendedServoStatus(var TapeSpeed: Integer; var TapeDirection: TTapeDirection): Integer;
var
  Buffer: AnsiString;
  SpeedData: String;
begin
  Buffer := AnsiChar($01);
  Result := TransmitCommand($61, $21, Buffer, Length(Buffer));

  TapeSpeed := 0;
  TapeDirection := tdFWD;
  if Result = D_OK then
  begin
    case Ord(FReceivedData[1]) of
      $74:
        case Ord(FReceivedData[2]) of
          $21:
            begin
              SpeedData := AnsiChar(Ord(FReceivedData[3]) and $7F) +
                           FReceivedData[4];
              TapeSpeed := PAnsiCharToSmallInt(@SpeedData);
              if (Ord(FReceivedData[3]) and $80) > 0 then
                TapeDirection := tdREV
              else TapeDirection := tdFWD;
        end;
    end;
  end;
end;

function ExtendedErrorStatus(var ErrorLevel: Byte; var DataErrorLevel: Byte): Integer;
var
  Buffer: AnsiString;
  SpeedData: String;
begin
  Buffer := AnsiChar($02);
  Result := TransmitCommand($61, $21, Buffer, Length(Buffer));

  TapeSpeed := 0;
  TapeDirection := tdFWD;
  if Result = D_OK then
  begin
    case Ord(FReceivedData[1]) of
      $74:
        case Ord(FReceivedData[2]) of
          $21:
            begin
              ErrorLevel := FReceivedData[5];
              DataErrorLevel := FReceivedData[6];
            end;
        end;
    end;
  end;
end;
}

function TWMSonyVCR.GetExtendedVTRStatusSense(Block: Byte; var ExtendedVTRStatusData: String): Integer;
var
  Buffer: AnsiString;
  DataSize: Integer;
begin
  ExtendedVTRStatusData := '';

  Buffer := AnsiChar(Block);
  Result := TransmitCommand($61, $21, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 4 then exit;
    if ((Ord(FReceivedData[1]) and $70) = $70) and
       (Ord(FReceivedData[2]) = $21) and
       (FReceivedData[3] = AnsiChar(Block)) then
    begin
      DataSize := Ord(FReceivedData[1]) and $0F;
      ExtendedVTRStatusData := Copy(FReceivedData, 4, DataSize);
    end;
  end;
end;

function TWMSonyVCR.GetSignalControlDataSense(VideoSet: Byte; AudioSet: Byte; var SignalControlData: String): Integer;
var
  Buffer: AnsiString;
  DataSize: Integer;
begin
  SignalControlData := '';

  Buffer := AnsiChar(VideoSet) + AnsiChar(AudioSet);
  Result := TransmitCommand($62, $23, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 4 then exit;
    if ((Ord(FReceivedData[1]) and $70) = $70) and
       (Ord(FReceivedData[2]) = $23) and
       (FReceivedData[3] = AnsiChar(VideoSet)) and (FReceivedData[4] = AnsiChar(AudioSet)) then
    begin
      DataSize := Ord(FReceivedData[1]) and $0F;
      SignalControlData := Copy(FReceivedData, 5, DataSize);
    end;
  end;
end;

function TWMSonyVCR.GetSupportedSignalSense(Block: Byte; var SupportedSignalData: String): Integer;
var
  Buffer: AnsiString;
  DataSize: Integer;
begin
  SupportedSignalData := '';

  Buffer := AnsiChar(Block);
  Result := TransmitCommand($61, $24, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    if ((Ord(FReceivedData[1]) and $70) = $70) and
       (Ord(FReceivedData[2]) = $24) then
    begin
      DataSize := Ord(FReceivedData[1]) and $0F;
      SupportedSignalData := Copy(FReceivedData, 3, DataSize);
    end;
  end;
end;

function TWMSonyVCR.GetVideoControlDataSense(Block: Byte; DataNo: Byte; var VideoControlData: String): Integer;
var
  Buffer: AnsiString;
  DataSize: Integer;
begin
  VideoControlData := '';

  Buffer := AnsiChar(Block) + AnsiChar(DataNo);
  Result := TransmitCommand($62, $25, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    if ((Ord(FReceivedData[1]) and $70) = $70) and
       (Ord(FReceivedData[2]) = $25) then
    begin
      DataSize := Ord(FReceivedData[1]) and $0F;
      VideoControlData := Copy(FReceivedData, 3, DataSize);
    end;
  end;
end;

function TWMSonyVCR.GetAudioControlDataSense(Block: Byte; DataNo: Byte; var AudioControlData: String): Integer;
var
  Buffer: AnsiString;
  DataSize: Integer;
begin
  AudioControlData := '';

  Buffer := AnsiChar(Block) + AnsiChar(DataNo);
  Result := TransmitCommand($62, $26, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    if ((Ord(FReceivedData[1]) and $70) = $70) and
       (Ord(FReceivedData[2]) = $26) then
    begin
      DataSize := Ord(FReceivedData[1]) and $0F;
      AudioControlData := Copy(FReceivedData, 3, DataSize);
    end;
  end;
end;

function TWMSonyVCR.GetLocalKeyMapSense: Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
end;

function TWMSonyVCR.GetHMDataSense(DataType: Byte; var HMData: String): Integer;
var
  Buffer: AnsiString;
  DataSize: Integer;
begin
  HMData := '';

  Buffer := AnsiChar(DataType);
  Result := TransmitCommand($61, $2A, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    if ((Ord(FReceivedData[1]) and $70) = $70) and
       (Ord(FReceivedData[2]) = $2A) then
    begin
      DataSize := Ord(FReceivedData[1]) and $0F;
      HMData := Copy(FReceivedData, 3, DataSize);
    end;
  end;
end;

function TWMSonyVCR.GetRemainTimeSense(var DropFrame: Boolean; var TC: String; var DT: Word): Integer;
var
  Buffer: AnsiString;
begin
  TC := IDLE_TIMECODE;
  DT := 0;

  Buffer := '';
  Result := TransmitCommand($60, $2B, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $76:
        case Ord(FReceivedData[2]) of
          $2B:
            begin
              if Length(FReceivedData) < 10 then exit;
              TC := PAnsiCharToTC(@FReceivedData[3], DropFrame);
              DT := PAnsiCharToWord(@FReceivedData[7]);
            end;  
        end;
    end;
  end;
end;

function TWMSonyVCR.GetCommandSpeedSense(var CommandSpeedData1, CommandSpeedData2: Byte): Integer;
var
  Buffer: AnsiString;
  DataSize: Integer;
begin
  CommandSpeedData1 := $00;
  CommandSpeedData2 := $00;

  Buffer := '';
  Result := TransmitCommand($60, $2E, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    if ((Ord(FReceivedData[1]) and $70) = $70) and
       (Ord(FReceivedData[2]) = $2E) then
    begin
      DataSize := Ord(FReceivedData[1]) and $0F;
      if (DataSize > 0) and (DataSize <= 2) then CommandSpeedData1 := Ord(FReceivedData[3]);
      if DataSize = 2 then CommandSpeedData2 := Ord(FReceivedData[4]);
    end;
  end;
end;

function TWMSonyVCR.GetVariableMemorySpeedSense(var VariableMemorySpeedData1, VariableMemorySpeedData2: Byte): Integer;
var
  Buffer: AnsiString;
  DataSize: Integer;
begin
  VariableMemorySpeedData1 := $00;
  VariableMemorySpeedData2 := $00;

  Buffer := '';
  Result := TransmitCommand($60, $2F, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    if ((Ord(FReceivedData[1]) and $70) = $70) and
       (Ord(FReceivedData[2]) = $2F) then
    begin
      DataSize := Ord(FReceivedData[1]) and $0F;
      if (DataSize > 0) and (DataSize <= 2) then VariableMemorySpeedData1 := Ord(FReceivedData[3]);
      if DataSize = 2 then VariableMemorySpeedData2 := Ord(FReceivedData[4]);
    end;
  end;
end;

function TWMSonyVCR.GetEditPresetSense(Block: Byte; var EditPresetData: String): Integer;
var
  Buffer: AnsiString;
  DataSize: Integer;
begin
  EditPresetData := '';

  Buffer := AnsiChar(Block);
  Result := TransmitCommand($61, $30, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    if ((Ord(FReceivedData[1]) and $70) = $70) and
       (Ord(FReceivedData[2]) = $30) then
    begin
      DataSize := Ord(FReceivedData[1]) and $0F;
      EditPresetData := Copy(FReceivedData, 3, DataSize);
    end;
  end;
end;

function TWMSonyVCR.GetPrerollTimeSense(var DropFrame: Boolean; var TC: String): Integer;
var
  Buffer: AnsiString;
begin
  TC := IDLE_TIMECODE;

  Buffer := '';
  Result := TransmitCommand($60, $31, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $74:
        case Ord(FReceivedData[2]) of
          $31:
            begin
              if Length(FReceivedData) < 6 then exit;
              TC := PAnsiCharToTC(@FReceivedData[3], DropFrame);
            end;  
        end;
    end;
  end;
end;

function TWMSonyVCR.GetTapeAutoSense(var TapeAutoData: Byte): Integer;
var
  Buffer: AnsiString;
begin
  TapeAutoData := $00;

  Buffer := '';
  Result := TransmitCommand($60, $32, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $71:
        case Ord(FReceivedData[2]) of
          $32:
            begin
              if Length(FReceivedData) < 3 then exit;
              TapeAutoData := Ord(FReceivedData[3]);
            end;  
        end;
    end;
  end;
end;

function TWMSonyVCR.GetServoREFSense(var ServoREFData: Byte): Integer;
var
  Buffer: AnsiString;
begin
  ServoREFData := $00;

  Buffer := '';
  Result := TransmitCommand($60, $33, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $71:
        case Ord(FReceivedData[2]) of
          $33:
            begin
              if Length(FReceivedData) < 3 then exit;
              ServoREFData := Ord(FReceivedData[3]);
            end;  
        end;
    end;
  end;
end;

function TWMSonyVCR.GetTimerModeSense(var TimerMode: TTimerMode): Integer;
var
  Buffer: AnsiString;
begin
  TimerMode := tmTimecode;

  Buffer := '';
  Result := TransmitCommand($60, $36, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $71:
        case Ord(FReceivedData[2]) of
          $36:
            begin
              if Length(FReceivedData) < 3 then exit;
              TimerMode := TTimerMode(Ord(FReceivedData[3]));
            end;
        end;
    end;
  end;
end;


function TWMSonyVCR.GetPostrollTimeSense(var DropFrame: Boolean; var TC: String): Integer;
var
  Buffer: AnsiString;
begin
  TC := IDLE_TIMECODE;

  Buffer := '';
  Result := TransmitCommand($60, $3C, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $74:
        case Ord(FReceivedData[2]) of
          $3C:
            begin
              if Length(FReceivedData) < 6 then exit;
              TC := PAnsiCharToTC(@FReceivedData[3], DropFrame);
            end;  
        end;
    end;
  end;
end;

function TWMSonyVCR.GetRecordInhibitSense(var RecordInhibitData1, RecordInhibitData2: Byte): Integer;
var
  Buffer: AnsiString;
begin
  RecordInhibitData1 := $00;
  RecordInhibitData2 := $00;

  Buffer := '';
  Result := TransmitCommand($60, $3E, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $72:
        case Ord(FReceivedData[2]) of
          $32:
            begin
              if Length(FReceivedData) < 4 then exit;
              RecordInhibitData1 := Ord(FReceivedData[3]);
              RecordInhibitData2 := Ord(FReceivedData[4]);
            end;
        end;
    end;          
  end;
end;

function TWMSonyVCR.GetDeltaTPlayPresetSense(var DeltaTPlayPresetStatus: Byte; var DeltaTPlayPresetSpeed1, DeltaTPlayPresetSpeed2: Byte): Integer;
var
  Buffer: AnsiString;
begin
  DeltaTPlayPresetStatus := $00;
  DeltaTPlayPresetSpeed1 := $00;
  DeltaTPlayPresetSpeed2 := $00;
  
  Buffer := '';
  Result := TransmitCommand($60, $3F, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $73:
        case Ord(FReceivedData[2]) of
          $3F:
            begin
              if Length(FReceivedData) < 5 then exit;
              DeltaTPlayPresetStatus := Ord(FReceivedData[3]);
              DeltaTPlayPresetSpeed1 := Ord(FReceivedData[4]);
              DeltaTPlayPresetSpeed2 := Ord(FReceivedData[5]);
            end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetDAInputSense(var DAInputStatus: Byte): Integer;
var
  Buffer: AnsiString;
begin
  DAInputStatus := $00;

  Buffer := '';
  Result := TransmitCommand($60, $50, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $71:
        case Ord(FReceivedData[2]) of
          $50:
            begin
              if Length(FReceivedData) < 3 then exit;
              DAInputStatus := Ord(FReceivedData[3]);
            end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetDASysEmphasisSense(var DASysEmphasisStatus: Byte): Integer;
var
  Buffer: AnsiString;
begin
  DASysEmphasisStatus := $00;

  Buffer := '';
  Result := TransmitCommand($60, $51, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $71:
        case Ord(FReceivedData[2]) of
          $51:
            begin
              if Length(FReceivedData) < 3 then exit;
              DASysEmphasisStatus := Ord(FReceivedData[3]);
            end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetDAInpEmphasisSense(var DAInpEmphasisStatus: Byte): Integer;
var
  Buffer: AnsiString;
begin
  DAInpEmphasisStatus := $00;

  Buffer := '';
  Result := TransmitCommand($60, $52, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $71:
        case Ord(FReceivedData[2]) of
          $52:
            begin
              if Length(FReceivedData) < 3 then exit;
              DAInpEmphasisStatus := Ord(FReceivedData[3]);
            end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetDAPBEmphasisSense(var DAPBEmphasisStatus: Byte): Integer;
var
  Buffer: AnsiString;
begin
  DAPBEmphasisStatus := $00;

  Buffer := '';
  Result := TransmitCommand($60, $53, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $71:
        case Ord(FReceivedData[2]) of
          $53:
            begin
              if Length(FReceivedData) < 3 then exit;
              DAPBEmphasisStatus := Ord(FReceivedData[3]);
            end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetExtendedDAInputSense(Channel: Byte; ExtendedDAInputData: String): Integer;
var
  Buffer: AnsiString;
  DataSize: Integer;
begin
  ExtendedDAInputData := '';

  if Channel = $FF then
  begin
    Buffer := '';
    Result := TransmitCommand($60, $54, Buffer, Length(Buffer));
  end
  else
  begin
    Buffer := AnsiChar(Channel);
    Result := TransmitCommand($61, $54, Buffer, Length(Buffer));
  end;

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    if ((Ord(FReceivedData[1]) and $70) = $70) and
       (Ord(FReceivedData[2]) = $54) then
    begin
      DataSize := Ord(FReceivedData[1]) and $0F;
      ExtendedDAInputData := Copy(FReceivedData, 3, DataSize);
    end;
  end;
end;

function TWMSonyVCR.GetDASamplingFreqSense(var DASamplingFreq: Byte): Integer;
var
  Buffer: AnsiString;
begin
  DASamplingFreq := $00;

  Buffer := '';
  Result := TransmitCommand($60, $58, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $71:
        case Ord(FReceivedData[2]) of
          $58:
            begin
              if Length(FReceivedData) < 3 then exit;
              DASamplingFreq := Ord(FReceivedData[3]);
            end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetVITCBypassSense(var VITCBypassData: Byte): Integer;
var
  Buffer: AnsiString;
begin
  VITCBypassData := $00;

  Buffer := '';
  Result := TransmitCommand($60, $60, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $71:
        case Ord(FReceivedData[2]) of
          $60:
            begin
              if Length(FReceivedData) < 3 then exit;
              VITCBypassData := Ord(FReceivedData[3]);
            end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetLTCGeneratorModeSense(var LTCGeneratorModeData1, LTCGeneratorModeData2: Byte): Integer;
var
  Buffer: AnsiString;
begin
  LTCGeneratorModeData1 := $00;
  LTCGeneratorModeData2 := $00;

  Buffer := '';
  Result := TransmitCommand($60, $61, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $72:
        case Ord(FReceivedData[2]) of
          $61:
            begin
              if Length(FReceivedData) < 4 then exit;
              LTCGeneratorModeData1 := Ord(FReceivedData[3]);
              LTCGeneratorModeData2 := Ord(FReceivedData[4]);
            end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetVITCGeneratorModeSense(var VITCGeneratorModeData1, VITCGeneratorModeData2: Byte): Integer;
var
  Buffer: AnsiString;
begin
  VITCGeneratorModeData1 := $00;
  VITCGeneratorModeData2 := $00;

  Buffer := '';
  Result := TransmitCommand($60, $62, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $72:
        case Ord(FReceivedData[2]) of
          $62:
            begin
              if Length(FReceivedData) < 4 then exit;
              VITCGeneratorModeData1 := Ord(FReceivedData[3]);
              VITCGeneratorModeData2 := Ord(FReceivedData[4]);
            end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetRecordLTCSense(var RecordLTCData: Byte): Integer;
var
  Buffer: AnsiString;
begin
  RecordLTCData := $00;

  Buffer := '';
  Result := TransmitCommand($60, $63, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $71:
        case Ord(FReceivedData[2]) of
          $63:
            begin
              if Length(FReceivedData) < 3 then exit;
              RecordLTCData := Ord(FReceivedData[3]);
            end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetVideoInputSense(var VideoInputData1, VideoInputData2: Byte): Integer;
var
  Buffer: AnsiString;
begin
  VideoInputData1 := $00;
  VideoInputData2 := $00;

  Buffer := '';
  Result := TransmitCommand($60, $70, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $72:
        case Ord(FReceivedData[2]) of
          $70:
            begin
              if Length(FReceivedData) < 4 then exit;
              VideoInputData1 := Ord(FReceivedData[3]);
              VideoInputData2 := Ord(FReceivedData[4]);
            end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetSuperImposeSense(var SuperImposeData: Byte): Integer;
var
  Buffer: AnsiString;
begin
  SuperImposeData := $00;

  Buffer := '';
  Result := TransmitCommand($60, $9E, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $71:
        case Ord(FReceivedData[2]) of
          $9E:
            begin
              if Length(FReceivedData) < 3 then exit;
              SuperImposeData := Ord(FReceivedData[3]);
            end;
        end;
    end;
  end;
end;

function TWMSonyVCR.GetAudioMonitorChannelSense(var AudioMonitorChannelData: String): Integer;
var
  Buffer: AnsiString;
begin
  AudioMonitorChannelData := '';

  Buffer := '';
  Result := TransmitCommand($60, $AE, Buffer, Length(Buffer));

  if Result = D_OK then
  begin
    if Length(FReceivedData) < 2 then exit;
    case Ord(FReceivedData[1]) of
      $74:
        case Ord(FReceivedData[2]) of
          $AE:
            begin
              if Length(FReceivedData) < 4 then exit;
              AudioMonitorChannelData := Copy(FReceivedData, 3, 4);
            end;
        end;
    end;
  end;
end;

function TWMSonyVCR.SetBeforeFrame: Integer;
begin
  JogREV($20);
  JogFWD($00);
end;

function TWMSonyVCR.SetAfterFrame: Integer;
begin
  JogFWD($20);
  JogFWD($00);
end;

{ TStatusThread }

constructor TStatusThread.Create(ASonyVCR: TWMSonyVCR);
begin
  FSonyVCR := ASonyVCR;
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
  CurTC, CurUB: String;
  CurDropFrame: Boolean;
  CurTimerMode: TTimerMode;

  function GetStatus(var AStatusSense: TStatusSense): Integer;
  var
    Buffer: AnsiString;
  begin
    Result := D_FALSE;
    ZeroMemory(@AStatusSense, SizeOf(TStatusSense));

    with FSonyVCR do
    begin
      Buffer := AnsiChar($0F);
      Result := TransmitStatus($61, $20, Buffer, Length(Buffer));

      if Result = D_OK then
      begin
        if Length(FReceivedData) < 2 then exit;
        case Ord(FReceivedData[1]) of
          $7F:
            case Ord(FReceivedData[2]) of
              $20:
                begin
                  // Data 0
                  if Length(FReceivedData) < 3 then exit;
                  AStatusSense.Local           := (Ord(FReceivedData[3]) and $01) > 0;
                  AStatusSense.HeadError       := (Ord(FReceivedData[3]) and $04) > 0;
                  AStatusSense.TapeTrouble     := (Ord(FReceivedData[3]) and $08) > 0;
                  AStatusSense.RefVdMissing    := (Ord(FReceivedData[3]) and $10) > 0;
                  AStatusSense.CassetteOut     := (Ord(FReceivedData[3]) and $20) > 0;

                  // Data 1
                  if Length(FReceivedData) < 4 then exit;
                  AStatusSense.Play            := (Ord(FReceivedData[4]) and $01) > 0;
                  AStatusSense.Rec             := (Ord(FReceivedData[4]) and $02) > 0;
                  AStatusSense.FastFoward      := (Ord(FReceivedData[4]) and $04) > 0;
                  AStatusSense.Rewind          := (Ord(FReceivedData[4]) and $08) > 0;
                  AStatusSense.Eject           := (Ord(FReceivedData[4]) and $10) > 0;
                  AStatusSense.Stop            := (Ord(FReceivedData[4]) and $20) > 0;
                  AStatusSense.TensionRelease  := (Ord(FReceivedData[4]) and $40) > 0;
                  AStatusSense.StandBy         := (Ord(FReceivedData[4]) and $80) > 0;

                  // Data 2
                  if Length(FReceivedData) < 5 then exit;
                  AStatusSense.CueUpComplete   := (Ord(FReceivedData[5]) and $01) > 0;
                  AStatusSense.Still           := (Ord(FReceivedData[5]) and $02) > 0;
                  if (Ord(FReceivedData[5]) and $04) > 0 then
                    AStatusSense.TapeDirection := tdREV
                  else AStatusSense.TapeDirection := tdFWD;
                  AStatusSense.VarMode         := (Ord(FReceivedData[5]) and $04) > 0;
                  AStatusSense.Jog             := (Ord(FReceivedData[5]) and $10) > 0;
                  AStatusSense.Shuttle         := (Ord(FReceivedData[5]) and $20) > 0;
                  AStatusSense.TsoMode         := (Ord(FReceivedData[5]) and $40) > 0;
                  AStatusSense.ServoLock       := (Ord(FReceivedData[5]) and $80) > 0;

                  // Data 3
                  if Length(FReceivedData) < 6 then exit;
                  AStatusSense.InMode          := (Ord(FReceivedData[6]) and $01) > 0;
                  AStatusSense.OutMode         := (Ord(FReceivedData[6]) and $02) > 0;
                  AStatusSense.AudioIn         := (Ord(FReceivedData[6]) and $04) > 0;
                  AStatusSense.AudioOut        := (Ord(FReceivedData[6]) and $08) > 0;
                  AStatusSense.CFMode          := (Ord(FReceivedData[6]) and $10) > 0;
                  AStatusSense.FreezeOn        := (Ord(FReceivedData[6]) and $40) > 0;
                  AStatusSense.AutoMode        := (Ord(FReceivedData[6]) and $80) > 0;

                  // Data 4
                  if Length(FReceivedData) < 7 then exit;
                  AStatusSense.PrerollOrCueUp  := (Ord(FReceivedData[7]) and $01) > 0;
                  AStatusSense.Preview         := (Ord(FReceivedData[7]) and $02) > 0;
                  AStatusSense.AutoEdit        := (Ord(FReceivedData[7]) and $04) > 0;
                  AStatusSense.Review          := (Ord(FReceivedData[7]) and $08) > 0;
                  AStatusSense.Edit            := (Ord(FReceivedData[7]) and $10) > 0;
                  AStatusSense.FullEEOn        := (Ord(FReceivedData[7]) and $40) > 0;
                  AStatusSense.SelectEEOn      := (Ord(FReceivedData[7]) and $80) > 0;

                  // Data 5
                  if Length(FReceivedData) < 8 then exit;
                  AStatusSense.A1Cue           := (Ord(FReceivedData[8]) and $01) > 0;
                  AStatusSense.A2Cue           := (Ord(FReceivedData[8]) and $02) > 0;
                  AStatusSense.TimeCodeLTC     := (Ord(FReceivedData[8]) and $04) > 0;
                  AStatusSense.Video           := (Ord(FReceivedData[8]) and $10) > 0;
                  AStatusSense.Assemble        := (Ord(FReceivedData[8]) and $20) > 0;
                  AStatusSense.Insert          := (Ord(FReceivedData[8]) and $40) > 0;

                  // Data 6
                  if Length(FReceivedData) < 9 then exit;
                  AStatusSense.LampREV         := (Ord(FReceivedData[9]) and $10) > 0;
                  AStatusSense.LampFWD         := (Ord(FReceivedData[9]) and $20) > 0;
                  AStatusSense.LampStill       := (Ord(FReceivedData[9]) and $40) > 0;

                  // Data 7
                  if Length(FReceivedData) < 10 then exit;
                  AStatusSense.InOutStatus     := (Ord(FReceivedData[10]) and $01) > 0;
                  AStatusSense.SyncActive      := (Ord(FReceivedData[10]) and $10) > 0;
                  AStatusSense.AudioSplit      := (Ord(FReceivedData[10]) and $20) > 0;
                  AStatusSense.VarMemoryActive := (Ord(FReceivedData[10]) and $40) > 0;
                  AStatusSense.VarMemoryMode   := (Ord(FReceivedData[10]) and $80) > 0;

                  // Data 8
                  if Length(FReceivedData) < 11 then exit;
                  AStatusSense.RecInhibit      := (Ord(FReceivedData[11]) and $01) > 0;
                  AStatusSense.SystemAlarm     := (Ord(FReceivedData[11]) and $02) > 0;
                  AStatusSense.ServoAlarm      := (Ord(FReceivedData[11]) and $04) > 0;
                  AStatusSense.ColorFrameLock  := (Ord(FReceivedData[11]) and $08) > 0;
                  AStatusSense.EndOfTape       := (Ord(FReceivedData[11]) and $10) > 0;
                  AStatusSense.NearEndOfTape   := (Ord(FReceivedData[11]) and $20) > 0;
                  AStatusSense.LostLock        := (Ord(FReceivedData[11]) and $40) > 0;
                  AStatusSense.BuzzerOn        := (Ord(FReceivedData[11]) and $80) > 0;

                  // Data 9
                  if Length(FReceivedData) < 12 then exit;
                  AStatusSense.VideoLack       := (Ord(FReceivedData[12]) and $10) > 0;
                  AStatusSense.FunctionAbort   := (Ord(FReceivedData[12]) and $80) > 0;

                  // Data A
                  if Length(FReceivedData) < 13 then exit;
                  AStatusSense.FeedMode        := (Ord(FReceivedData[13]) and $04) > 0;
                  AStatusSense.FeedReady       := (Ord(FReceivedData[13]) and $08) > 0;
                  AStatusSense.FeedExecute     := (Ord(FReceivedData[13]) and $20) > 0;

                  // Data B
                  if Length(FReceivedData) < 14 then exit;
                  if (Ord(FReceivedData[14]) and $20) > 0 then
                    AStatusSense.DTTraceMode := dtFrame
                  else AStatusSense.DTTraceMode := dtField;

                  // Data C
                  if Length(FReceivedData) < 15 then exit;
                  AStatusSense.DA1             := (Ord(FReceivedData[15]) and $01) > 0;
                  AStatusSense.DA2             := (Ord(FReceivedData[15]) and $02) > 0;
                  AStatusSense.DA3             := (Ord(FReceivedData[15]) and $04) > 0;
                  AStatusSense.DA4             := (Ord(FReceivedData[15]) and $08) > 0;
                  AStatusSense.DA5             := (Ord(FReceivedData[15]) and $10) > 0;
                  AStatusSense.DA6             := (Ord(FReceivedData[15]) and $20) > 0;
                  AStatusSense.DA7             := (Ord(FReceivedData[15]) and $40) > 0;
                  AStatusSense.DA8             := (Ord(FReceivedData[15]) and $80) > 0;

                  // Data D
                  if Length(FReceivedData) < 16 then exit;
                  AStatusSense.Thread          := (Ord(FReceivedData[16]) and $20) > 0;
                  AStatusSense.TapeEnd         := (Ord(FReceivedData[16]) and $40) > 0;
                  AStatusSense.TapeTop         := (Ord(FReceivedData[16]) and $80) > 0;

                  // Data E
                  if Length(FReceivedData) < 17 then exit;
                  AStatusSense.DA9             := (Ord(FReceivedData[17]) and $01) > 0;
                  AStatusSense.DA10            := (Ord(FReceivedData[17]) and $02) > 0;
                  AStatusSense.DA11            := (Ord(FReceivedData[17]) and $04) > 0;
                  AStatusSense.DA12            := (Ord(FReceivedData[17]) and $08) > 0;
                end;
            end;
        end;
      end;
    end;
  end;

  function GetTimerMode(var TimerMode: TTimerMode): Integer;
  var
    Buffer: AnsiString;
  begin
    TimerMode := tmTimecode;

    with FSonyVCR do
    begin
      Buffer := '';
      Result := TransmitStatus($60, $36, Buffer, Length(Buffer));

      if Result = D_OK then
      begin
        case Ord(FReceivedData[1]) of
          $71:
            case Ord(FReceivedData[2]) of
              $36:
                begin
                  TimerMode := TTimerMode(Ord(FReceivedData[3]));
                end;
            end;
        end;
      end;
    end;
  end;

  function GetTC(DataType: Byte; var ATC, AUB: String; var ADropFrame: Boolean): Integer;
  var
    Buffer: AnsiString;
    Hour, Minute, Second, Frame: Word;
  begin
    Result := D_FALSE;
    ATC := IDLE_TIMECODE;

    with FSonyVCR do
    begin
      Buffer := AnsiChar(DataType);
      Result := TransmitStatus($61, $0C, Buffer, Length(Buffer));

      if Result = D_OK then
      begin
        if Length(FReceivedData) < 2 then exit;
        case Ord(FReceivedData[1]) of
          $74:
            begin
              if Length(FReceivedData) < 6 then exit;
              case Ord(FReceivedData[2]) of
                $05, $07: AUB := PAnsiCharToUB(@FReceivedData[3]);
                $00, $04, $06, $14, $16: ATC := PAnsiCharToTC(@FReceivedData[3], ADropFrame);
              end;
            end;
          $78:
            begin
              if Length(FReceivedData) < 10 then exit;
              case Ord(FReceivedData[2]) of
                $04, $06, $14, $16:
                  begin
                    ATC := PAnsiCharToTC(@FReceivedData[3], ADropFrame);
                    AUB := PAnsiCharToUB(@FReceivedData[7]);
                  end;
              end;
            end;
        end;
      end;
    end;
  end;
begin
  inherited;
//  if not FSonyVCR.Connected then exit;

  with FSonyVCR do
  begin
//    FCriticalSection.Enter;
    try
      FSaveConnected   := FConnected;
      FSaveStatusSense := FStatusSense;
      FSaveTC          := FCurrentTC;
      FSaveUB          := FCurrentUB;
      FSaveDropFrame   := FCurrentDropFrame;
      FSaveTimerMode   := FCurrentTimerMode;

      if not (Connected) or
         not (Assigned(FAsyncThread) and not (FAsyncThread.Suspended)) then
      begin
        FConnected := False;
        exit;
      end;

      R := GetStatus(FStatusSense);
      if R = D_OK then FConnected := True
      else FConnected := False;

      Sleep(30);
      if FConnected then
      begin
        R := GetTimerMode(CurTimerMode);
        if R = D_OK then FCurrentTimerMode := CurTimerMode
        else FCurrentTimerMode := tmTimecode;

        Sleep(30);
        if CurTimerMode = tmTimecode then
          R := GetTC($11, FCurrentTC, FCurrentUB, FCurrentDropFrame)
        else
          R := GetTC($04, FCurrentTC, FCurrentUB, FCurrentDropFrame);
{        if R = D_OK then
        begin
          FCurrentTC        := CurTC;
          FCurrentUB        := CurUB;
          FCurrentDropFrame := CurDropFrame;
        end;  }
      end
      else
      begin
        FCurrentTC        := IDLE_TIMECODE;
        FCurrentUB        := IDLE_TIMECODE;
        FCurrentDropFrame := False;
      end;
    finally
//      FCriticalSection.Leave;
    end;
  end;
end;

procedure TStatusThread.DoControl;
begin
  inherited;
//  if not FSonyVCR.Connected then exit;

  with FSonyVCR do
  begin
//    FCriticalSection.Enter;
    try
    if Assigned(FOnConnectChanged) then
      if (FSaveConnected <> FConnected) then
        FOnConnectChanged(FSonyVCR, FConnected);

    if Assigned(FOnStatusChanged) then
      // Data 0
      if ((FSaveConnected <> FConnected) and (FConnected)) or
         (FSaveStatusSense.Local <> FStatusSense.Local) or
         (FSaveStatusSense.HeadError <> FStatusSense.HeadError) or
         (FSaveStatusSense.TapeTrouble <> FStatusSense.TapeTrouble) or
         (FSaveStatusSense.RefVdMissing <> FStatusSense.RefVdMissing) or
         (FSaveStatusSense.CassetteOut <> FStatusSense.CassetteOut) or
      // Data 1
         (FSaveStatusSense.Play <> FStatusSense.Play) or
         (FSaveStatusSense.Rec <> FStatusSense.Rec) or
         (FSaveStatusSense.FastFoward <> FStatusSense.FastFoward) or
         (FSaveStatusSense.Rewind <> FStatusSense.Rewind) or
         (FSaveStatusSense.Eject <> FStatusSense.Eject) or
         (FSaveStatusSense.Stop <> FStatusSense.Stop) or
         (FSaveStatusSense.TensionRelease <> FStatusSense.TensionRelease) or
         (FSaveStatusSense.StandBy <> FStatusSense.StandBy) or

      // Data 2
         (FSaveStatusSense.CueUpComplete <> FStatusSense.CueUpComplete) or
         (FSaveStatusSense.Still <> FStatusSense.Still) or
         (FSaveStatusSense.TapeDirection <> FStatusSense.TapeDirection) or
         (FSaveStatusSense.VarMode <> FStatusSense.VarMode) or
         (FSaveStatusSense.Jog <> FStatusSense.Jog) or
         (FSaveStatusSense.Shuttle <> FStatusSense.Shuttle) or
         (FSaveStatusSense.TsoMode <> FStatusSense.TsoMode) or
         (FSaveStatusSense.ServoLock <> FStatusSense.ServoLock) or

      // Data 3
         (FSaveStatusSense.InMode <> FStatusSense.InMode) or
         (FSaveStatusSense.OutMode <> FStatusSense.OutMode) or
         (FSaveStatusSense.AudioIn <> FStatusSense.AudioIn) or
         (FSaveStatusSense.AudioOut <> FStatusSense.AudioOut) or
         (FSaveStatusSense.CFMode <> FStatusSense.CFMode) or
         (FSaveStatusSense.FreezeOn <> FStatusSense.FreezeOn) or
         (FSaveStatusSense.AutoMode <> FStatusSense.AutoMode) or

      // Data 4
         (FSaveStatusSense.PrerollOrCueUp <> FStatusSense.PrerollOrCueUp) or
         (FSaveStatusSense.Preview <> FStatusSense.Preview) or
         (FSaveStatusSense.AutoEdit <> FStatusSense.AutoEdit) or
         (FSaveStatusSense.Review <> FStatusSense.Review) or
         (FSaveStatusSense.Edit <> FStatusSense.Edit) or
         (FSaveStatusSense.FullEEOn <> FStatusSense.FullEEOn) or
         (FSaveStatusSense.SelectEEOn <> FStatusSense.SelectEEOn) or
      // Data 5
         (FSaveStatusSense.A1Cue <> FStatusSense.A1Cue) or
         (FSaveStatusSense.A2Cue <> FStatusSense.A2Cue) or
         (FSaveStatusSense.TimeCodeLTC <> FStatusSense.TimeCodeLTC) or
         (FSaveStatusSense.Video <> FStatusSense.Video) or
         (FSaveStatusSense.Assemble <> FStatusSense.Assemble) or
         (FSaveStatusSense.Insert <> FStatusSense.Insert) or
      // Data 6
         (FSaveStatusSense.LampREV <> FStatusSense.LampREV) or
         (FSaveStatusSense.LampFWD <> FStatusSense.LampFWD) or
         (FSaveStatusSense.LampStill <> FStatusSense.LampStill) or
      // Data 7
         (FSaveStatusSense.InOutStatus <> FStatusSense.InOutStatus) or
         (FSaveStatusSense.SyncActive <> FStatusSense.SyncActive) or
         (FSaveStatusSense.AudioSplit <> FStatusSense.AudioSplit) or
         (FSaveStatusSense.VarMemoryActive <> FStatusSense.VarMemoryActive) or
         (FSaveStatusSense.VarMemoryMode <> FStatusSense.VarMemoryMode) or
      // Data 8
         (FSaveStatusSense.RecInhibit <> FStatusSense.RecInhibit) or
         (FSaveStatusSense.SystemAlarm <> FStatusSense.SystemAlarm) or
         (FSaveStatusSense.ServoAlarm <> FStatusSense.ServoAlarm) or
         (FSaveStatusSense.ColorFrameLock <> FStatusSense.ColorFrameLock) or
         (FSaveStatusSense.EndOfTape <> FStatusSense.EndOfTape) or
         (FSaveStatusSense.NearEndOfTape <> FStatusSense.NearEndOfTape) or
         (FSaveStatusSense.LostLock <> FStatusSense.LostLock) or
         (FSaveStatusSense.BuzzerOn <> FStatusSense.BuzzerOn) or
      // Data 9
         (FSaveStatusSense.VideoLack <> FStatusSense.VideoLack) or
         (FSaveStatusSense.FunctionAbort <> FStatusSense.FunctionAbort) or
      // Data A
         (FSaveStatusSense.FeedMode <> FStatusSense.FeedMode) or
         (FSaveStatusSense.FeedReady <> FStatusSense.FeedReady) or
         (FSaveStatusSense.FeedExecute <> FStatusSense.FeedExecute) or
      // Data B
         (FSaveStatusSense.DTTraceMode <> FStatusSense.DTTraceMode) or
      // Data C
         (FSaveStatusSense.DA1 <> FStatusSense.DA1) or
         (FSaveStatusSense.DA2 <> FStatusSense.DA2) or
         (FSaveStatusSense.DA3 <> FStatusSense.DA3) or
         (FSaveStatusSense.DA4 <> FStatusSense.DA4) or
         (FSaveStatusSense.DA5 <> FStatusSense.DA5) or
         (FSaveStatusSense.DA6 <> FStatusSense.DA6) or
         (FSaveStatusSense.DA7 <> FStatusSense.DA7) or
         (FSaveStatusSense.DA8 <> FStatusSense.DA8) or
      // Data D
         (FSaveStatusSense.Thread <> FStatusSense.Thread) or
         (FSaveStatusSense.TapeEnd <> FStatusSense.TapeEnd) or
         (FSaveStatusSense.TapeTop <> FStatusSense.TapeTop) or
      // Data E
         (FSaveStatusSense.DA9 <> FStatusSense.DA9) or
         (FSaveStatusSense.DA10 <> FStatusSense.DA10) or
         (FSaveStatusSense.DA11 <> FStatusSense.DA11) or
         (FSaveStatusSense.DA12 <> FStatusSense.DA12) then
        FOnStatusChanged(FSonyVCR, FStatusSense);

    if Assigned(FOnTimeCodeChanged) then
      if ((FSaveConnected <> FConnected) and (FConnected)) or
         (FSaveTC <> FCurrentTC) or
         (FSaveUB <> FCurrentUB) or
         (FSaveDropFrame <> FCurrentDropFrame) then
        FOnTimeCodeChanged(FSonyVCR, FCurrentDropFrame, FCurrentTC, FCurrentUB);

    if Assigned(FOnTimerModeChanged) then
      if ((FSaveConnected <> FConnected) and (FConnected)) or
         (FSaveTimerMode <> FCurrentTimerMode) then
        FOnTimerModeChanged(FSonyVCR, FCurrentTimerMode);
    finally
//      FCriticalSection.Leave;
    end;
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
      ResetEvent(FCompleteEvent);
      try
        DoStatus;
        DoControl;
//      Synchronize(DoControl);
      finally
        SetEvent(FCompleteEvent);
      end;
    end;
    Sleep(30);
  end;
  CloseHandle(FCompleteEvent);
  CloseHandle(FExecuteEvent);
end;

end.

