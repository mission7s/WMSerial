unit WMIconLogo;

interface

uses
  Windows, Messages, SysUtils, Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms,
  Vcl.Dialogs, SyncObjs, WMSerial;

const
  // Nak Received, Error Bit
  ICONLOGO_NAK_UNDEFINED = $01;
  ICONLOGO_NAK_SYNTAX    = $02;
  ICONLOGO_NAK_CHECKSUM  = $04;
  ICONLOGO_NAK_PARITY    = $10;
  ICONLOGO_NAK_OVERRUN   = $20;
  ICONLOGO_NAK_FRAMING   = $40;
  ICONLOGO_NAK_TIMEOUT   = $80;

  OPENNING_FLAG = '~';
  CLOSING_FLAG  = '\';

  COMMAND_FLAG  = 'C';
  REPLY_FLAG    = 'R';

type
  TCardID = (
    ciReserved            = 0,
    ciIgnore1             = 1,
    ciPlaybackCard        = 2,
    ciCGTimeTemp          = 3,
    ciCaptureCard         = 4,
    ciLGI                 = 5,
    ciKeyerCard           = 6,
    ciAllKeyersWithSame   = 7,
    ciRemotePanel         = 8,
    ciIgnore2             = 9,
    ciGenlockCard         = 10,
    ciIgnore3             = 11,
    ciProcessingCard      = 12,
    ciIgnore4             = 13,
    ciComputerAutomation  = 14,
    ciAllCards            = 15
    );

  TKeyerCommand = record
    ToggleFade: Boolean;
    ToggleCut: Boolean;
    FadeOn: Boolean;
    CutOn: Boolean;
    FadeOff: Boolean;
    CutOff: Boolean;
  end;

  TPlayItemFlags = record
    StoredMotion: Boolean;    // bit 4 1 = Respect stored motion flags
                              //       0 = Ignore motion flags
    KeyerCmdAbove: Boolean;   // bit 5 1 = Respect <keyer_cmd> above
                              //       0 = Ignore <keyer_cmd>
    RunImmediately: Boolean;  // bit 6 1 = Run immediately
                              //       0 = Hold on 1st frame
    ReloadImage: Boolean;     // bit 7 1 = Reload image if already current
                              //       0 = Don’t reload if current
  end;

  TVideoStatus = (
    vsStill  = 0,
    vsMotion = 1
    );

  TScanLineType = (
    sl525,
    sl625
    );

  TTTMode = (
    tmValid,
    tmNo
    );

  TPlayStatus = (
    psCued,
    psPlayingOnce,
    psPlayingLooping,
    psStopped
    );

  TFillMode = (
    fmFillAndKey,
    fmVideoFillOnly,
    fmLogoExistOrCreated
    );

  TImageInfoStatus = record
    PlayStatus: TPlayStatus;
    TTMode: TTTMode;
    ScanLine: TScanLineType;
    VideoStatus: TVideoStatus;
  end;

  TImageInfoItem = record
    TTMode: TTTMode;
    OutOfMemory: Boolean;
    WriteProtect: Boolean;
    DelOrCreateFailed: Boolean;
    FillMode: TFillMode;
    ScanLine: TScanLineType;
    VideoStatus: TVideoStatus;
  end;

  TChangeSaveMode = (
    csTemporary     = 0,  // Temporary change
    csSavePosition  = 1   // Save this position
    );

  TChangePosMode = (
    cpRelativeCurrentPos  = 0,  // Relative to current pos
    cpAbsolutePos         = 1   // Absolute position
    );

  TChangeItemFlags = record
    PosMode: TChangePosMode;    // bit 6 1 = Absolute position
                                //       0 = Relative to current pos
    SaveMode: TChangeSaveMode;  // bit 7 1 = Save this position
                                //       0 = Temporary change
  end;

  // Status
  TLogoStatus = record
    LogoNumber: Word;
    NumFrames: Word;
    HPos: Word;
    VPos: Word;
    Size: Word;
    HPixels: Word;
    VLines: Word;
    ImageInfo: TImageInfoStatus;
  end;

  TCharacterPageStatus = record
    CharacterWindows: Int64;
    HPos: Word;
    VPos: Word;
    CharSetID: Byte;
    Spare: array [0..3] of AnsiChar;
    Extra: array [0..0] of AnsiChar;
  end;

  TCharacterWindowStatus = record
    FFtype: Byte;
    BackgroundNumber: Byte;
    CWAttributes: Word;
    HPos: Word;
    VPos: Word;
    CharSetID: Byte;
    Spare: array [0..5] of AnsiChar;
    Extra: array [0..2] of AnsiChar;
  end;

  TPlaybackStatus = record
    CardID: Byte;
    ItemNumber: Word;
    case vType: Integer of
      0: (vtLogoStatus: TLogoStatus);
      1: (vtCharacterPageStatus: TCharacterPageStatus);
      2: (vtCharacterWindowStatus: TCharacterWindowStatus);
  end;

  // Item Info
  TLogoItemInfo = record
    LogoNumber: Word;
    ImageInfo: TImageInfoItem;
    NumFrames: Word;
    HPos: Integer;
    VPos: Integer;
    Size: Word;
    HPixels: Word;
    VLines: Word;
  end;

  TCharacterPageItemInfo = record
    CharacterWindows: Int64;
    HPos: Word;
    VPos: Word;
    CharSetID: Byte;
    Spare: array [0..3] of AnsiChar;
    Extra: array [0..2] of AnsiChar;
  end;

  TCharacterWindowItemInfo = record
    FFtype: Byte;
    BackgroundNumber: Byte;
    CWAttributes: Word;
    HPos: Word;
    VPos: Word;
    CharSetID: Byte;
    ImageInfo: TImageInfoItem;
    Spare: array [0..4] of AnsiChar;
    Extra: array [0..2] of AnsiChar;
  end;

  TItemInfo = record
    CardID: Byte;
    ItemNumber: Word;
    case vType: Integer of
      0: (vtLogoItemInfo: TLogoItemInfo);
      1: (vtCharacterPageItemInfo: TCharacterPageItemInfo);
      2: (vtCharacterWindowItemInfo: TCharacterWindowItemInfo);
  end;

  // Keyer
  TKeyerChangeMode = (
    kcTemporary = 0,
    kcSave = 1
    );

  TKeyerOutputMode = (
    koPgmPvw = 0,
    koKeyFill = 1
    );

  TKeyerState = record
    AdditiveKey: Boolean;
    SelfKey: Boolean;
    InTransition: Boolean;
    BypassRelayOn: Boolean;
    TallyOn: Boolean;
    KeyerEnabled: Boolean;
  end;

  TKeyerStatus = record
    KeyerID: Byte;
    ItemNumber: Word;
    Offset: Byte;
    Gain: Byte;
    Transparency: Byte;
    InRate: Byte;
    OutRate: Byte;
    RampAmp: Byte;
    State: TKeyerState;
  end;

  TKeyerMode = record
    CardID: Byte;
    ExternalMode: Boolean;
  end;

  TChangeVisualKeyerAttributes = record
    AdditiveKey: Boolean;           // bit 0 1 = Additive key (3701 only)
                                    //       0 = Mix Mode key
    SelfKey: Boolean;               // bit 6 1 = Self key
                                    //       0 = Linear key
    ChangeMode: TKeyerChangeMode;   // bit 7 1 = Save settings permanently with image
                                    //       0 = Temporary
  end;

  // Item
  TLogoItem = record
    LogoNumber: Word;
    Size: Word;
    HPixels: Word;
    VLines: Word;
    NumFrames: Word;
  end;

  TCharacterPageItem = record
    CharacterWindows: Int64;
    HPos: Word;
    VPos: Word;
  end;

  TCharacterWindowItem = record
    FFtype: Byte;
    BackgroundNumber: Byte;
    CWAttributes: Word;
    CharSetID: Byte;
    HPos: Word;
    VPos: Word;
    Spare: Byte;
  end;

  TCharacterSetItem = record
    TotalCSBytes: DWORD;
    Spare: array [0..5] of AnsiChar;
  end;

  TMotionLogo = (
    mlStillLogo,
    mlMotionLogo
    );

  TMotionSequenceCommand = (
    msRunHoldLastFrame,
    msRunCueNextImage,
    msRunPlayNextImage,
    msReserved
    );

  TItemTimeAndTempSettings = (
    itHasSettings,
    itNoSettings
    );

  TMotionFlags = record
    ItemTimeAndTempSettings: TItemTimeAndTempSettings;
    FadeOffAfterRun: Boolean;
    CutOffAfterRun: Boolean;
    FadeOffBeforeRun: Boolean;
    CutOffBeforeRun: Boolean;
    MotionSequenceCommand: TMotionSequenceCommand;
    MotionLogo: TMotionLogo;
  end;

  TAniTimelineStatus = record
    PlaybackID: Byte;
    ItemNumber: Word;
    Delay: DWORD;
    Pause: DWORD;
    NextImage: Word;
    MotionFlags: TMotionFlags;
  end;

  TWMIconLogo = class(TWMSerial)
  private
    { Private declarations }
    FCaption: String;
    FDeviceID: Word;
    FCriticalSection: TCriticalSection;

    FAutoStatus: Boolean;

    FReplyTimes: Integer;
    FProcessTimes: Integer;

    procedure SetCaption(AValue: String);
    procedure SetDeviceID(AValue: Word);
    function SendCommand(ACMD: Byte; ADataBuf: AnsiString; ADataSize: Integer): Integer;
  protected
    { Protected declarations }
    procedure DataEvent; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    function CheckSum(AValue: AnsiString): Boolean;
    function TransmitStatus(ACMD: Byte; ADataBuf: AnsiString; ADataSize: Integer): Integer;
    function TransmitCommand(ACMD: Byte; ADataBuf: AnsiString; ADataSize: Integer): Integer;

    function ParsePlaybackStatus(ABuffer: AnsiString): TPlaybackStatus;
    function ParseItemInfo(ABuffer: AnsiString): TItemInfo;
    function ParseKeyerStatus(ABuffer: AnsiString): TKeyerStatus;
    function ParseKeyerMode(ABuffer: AnsiString): TKeyerMode;
    function ParseAniTimelineStatus(ABuffer: AnsiString): TAniTimelineStatus;

    procedure ParsePlaybackAllStatus(ABuffer: AnsiString;
                                     var APlaybackStatus: TPlaybackStatus;
                                     var AKeyerMode: TKeyerMode;
                                     var AAniTimelineStatus: TAniTimelineStatus;
                                     var AKeyerStatus: TKeyerStatus);
    procedure ParseKeyersAllStatus(ABuffer: AnsiString;
                                   var AKeyerStatus: TKeyerStatus;
                                   var AKeyerMode: TKeyerMode);

    // Playback Control Commands
    function PlayItem(ACardID, AKeyerID: Byte; AItemNumber: Word;
                      AKeyerCmd: TKeyerCommand; AFlags: TPlayItemFlags;
                      var APlaybackStatus: TPlaybackStatus;
                      var AKeyerMode: TKeyerMode;
                      var AAniTimelineStatus: TAniTimelineStatus;
                      var AKeyerStatus: TKeyerStatus): Integer;
    function QueryCurrentItem(ACardID: Byte;
                              var APlaybackStatus: TPlaybackStatus;
                              var AKeyerMode: TKeyerMode;
                              var AAniTimelineStatus: TAniTimelineStatus;
                              var AKeyerStatus: TKeyerStatus): Integer;
// --- lsb start, 2014.11.13
// 여러개의 Item 정보를 요청할 수 있으나 Protocol상에서 몇 개의 Reply가 오는지 알 수 없음
// 1개씩의 Item 정보만 요청하도록 변경
//    function ItemInfoRequest(ACardID: Byte; AStartItemNumber, AEndItemNumber: Word;
//                             var AItemInfo: TItemInfo): Integer;
    function ItemInfoRequest(ACardID: Byte; AItemNumber: Word;
                             var AItemInfo: TItemInfo): Integer;
// --- lsb end

    function ChangeItemPlaybackParameters(ACardID: Byte; AItemNumber: Word;
                                          HPos, VPos: Integer; AFlags: TChangeItemFlags;
                                          var APlaybackStatus: TPlaybackStatus): Integer;

    // Keyer Control Commands
    function KeyerControl(ACardID: Byte; AKeyerCmd: TKeyerCommand;
                          var AKeyerStatus: TKeyerStatus): Integer;
    function ChangeKeyerMode(ACardID: Byte; AChangeMode: TKeyerChangeMode;
                             AOutputMode: TKeyerOutputMode;
                             var AKeyerMode: TKeyerMode): Integer;
    function ChangeVisualKeyerAttributes(AKeyerID: Byte; AItemNumber: Word;
                                         AOffset, AGain, ATransParency: Byte;
                                         AFlags: TChangeVisualKeyerAttributes;
                                         var AKeyerStatus: TKeyerStatus): Integer;
    function ChangeTransitionAttributes(AKeyerID: Byte; AItemNumber: Word;
                                        AInRate, AOutRate, ARampAmp: Byte;
                                        AFlags: TKeyerChangeMode;
                                        var AKeyerStatus: TKeyerStatus): Integer;
    function QueryKeyerStatus(AKeyerID: Byte; AItemNumber: Word;
                              var AKeyerStatus: TKeyerStatus;
                              var AKeyerMode: TKeyerMode): Integer;

    // Item Create/Delete Commands
    function CreateItemLogo(ACardID: Byte; AItemNumber: Word;
                            ALogoItem: TLogoItem;
                            var AItemInfo: TItemInfo): Integer;
    function CreateItemCharacterPage(ACardID: Byte; AItemNumber: Word;
                                     ACharacterPageItem: TCharacterPageItem;
                                     var AItemInfo: TItemInfo): Integer;
    function CreateItemCharacterWindow(ACardID: Byte; AItemNumber: Word;
                                       ACharacterWindowItem: TCharacterWindowItem;
                                       var AItemInfo: TItemInfo): Integer;
    function CreateItemCharacterSet(ACardID: Byte; AItemNumber: Word;
                                    ACharacterSetItem: TCharacterSetItem;
                                    var AItemInfo: TItemInfo): Integer;
    function DeleteItem(APlaybackID: Byte; AItemNumber: Word;
                        var AItemInfo: TItemInfo): Integer;

    // Animation Timeline Commands
    function ChangeAnimationTimelineParameters(APlaybackID: Byte; AItemNumber: Word;
                                               ADelay, APuase: DWORD;
                                               ANextImage: Word;
                                               AMotionFlags: TMotionFlags;
                                               var AAniTimelineStatus: TAniTimelineStatus): Integer;
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property DeviceID: Word read FDeviceID write SetDeviceID;
  end;

implementation

{ TWMIconLogo }

constructor TWMIconLogo.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;
//  if SyncMode then OnDataEvent := DataEvent;

  FAutoStatus := False;

  FReplyTimes   := 0;
  FProcessTimes := 0;
end;

destructor TWMIconLogo.Destroy;
begin
  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

{procedure TWMIconLogo.SetPortNumber(AValue: Integer);
begin
  if not (Abs(AValue) in [0..127]) then
  begin
    MessageDlg('Device ID must between 0 and 127 or between -127 and -1', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FPortNumber then FPortNumber := AValue;
end; }

procedure TWMIconLogo.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMIconLogo.SetDeviceID(AValue: Word);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

function TWMIconLogo.CheckSum(AValue: AnsiString): Boolean;
var
  I, Len: Integer;
  CRC: Byte;
  CRCStr: AnsiString;
  CheckSumStr: AnsiString;
begin
  Result := False;

  Len := Length(AValue);
  CRC := 0;
  for I := 1 to Len - 2 do
    CRC := CRC + Ord(AValue[I]);

  CheckSumStr := Copy(AValue, Len - 1, 2);
  CRCStr := Format('%0.2X', [CRC]);
  Result := CRCStr = CheckSumStr;
end;

function TWMIconLogo.SendCommand(ACMD: Byte; ADataBuf: AnsiString; ADataSize: Integer): Integer;
var
  Buffer: PByte;
  CheckSum: Byte;
  CheckSumStr: AnsiString;
  I: integer;
  ErrCnt: Integer;
  A: Word;
begin
  Result := D_FALSE;

  Buffer := GetMemory(ADataSize + 6);
  try
    Buffer[0] := Ord(OPENNING_FLAG);
    Buffer[1] := Ord(COMMAND_FLAG);
    Buffer[2] := ACMD;
    for I := 3 to ADataSize + 2 do
      Buffer[I] := Ord(ADataBuf[I - 2]);

    Buffer[ADataSize + 3] := Ord(CLOSING_FLAG);

    CheckSum := Ord(OPENNING_FLAG) + Ord(COMMAND_FLAG) + ACMD + Ord(CLOSING_FLAG);
    for I := 1 to ADataSize do
      CheckSum := CheckSum + Ord(ADataBuf[I]);

    CheckSumStr := Format('%0.2X', [CheckSum]);
    Buffer[ADataSize + 4] := Ord(CheckSumStr[1]);
    Buffer[ADataSize + 5] := Ord(CheckSumStr[2]);

    case ACMD of
      Ord('Q'), // Query Current Item
      Ord('P'): // Play Item
        FReplyTimes := 4;
      Ord('K'): // Query Keyer Status
        FReplyTimes := 2;
      Ord('I'), // Play Item
      Ord('X'), // Change Item Playback Parameters
      Ord('F'), // Keyer Control
      Ord('J'): // Change Keyer Mode
        FReplyTimes := 1;
      else
        FReplyTimes := 1;
    end;
    FProcessTimes := 0;

    ErrCnt := 0;
    while ErrCnt < MAX_RETRY do
    begin
      if SendData(Pointer(Buffer), ADataSize + 6) = D_FALSE then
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

function TWMIconLogo.TransmitStatus(ACMD: Byte; ADataBuf: AnsiString; ADataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  FReceivedBuffer := '';
  FReceivedData := '';

  FCriticalSection.Enter;
  try
    if SendCommand(ACMD, ADataBuf, ADataSize) = D_OK then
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

function TWMIconLogo.TransmitCommand(ACMD: Byte; ADataBuf: AnsiString; ADataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  FReceivedBuffer := '';
  FReceivedData := '';

  FCriticalSection.Enter;
  try
    if SendCommand(ACMD, ADataBuf, ADataSize) = D_OK then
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

procedure TWMIconLogo.DataEvent;
var
  I: Integer;
  CloseFlagPos: Integer;
  TempStr: AnsiString;
  ReceivedStr: AnsiString;
  ByteCount: Integer;
begin
  inherited;

  if Length(FReceivedBuffer) < 3 then exit;

//  if (FReceivedBuffer[1] = OPENNING_FLAG) and
//     (FReceivedBuffer[2] = REPLY_FLAG) then
//  begin
    if (FReceivedBuffer[Length(FReceivedBuffer) - 2] <> CLOSING_FLAG) then exit;

    TempStr := FReceivedBuffer;
    repeat
      CloseFlagPos := Pos(AnsiString(CLOSING_FLAG), TempStr);
      if (CloseFlagPos > 0) and (Length(TempStr) >= (CloseFlagPos + 2)) then
      begin
        TempStr := Copy(TempStr, CloseFlagPos + 3, Length(TempStr));
        Inc(FProcessTimes);
      end
      else break;
    until CloseFlagPos <= 0;

    if FReplyTimes <= FProcessTimes then
    begin
      TempStr := FReceivedBuffer;
      repeat
        CloseFlagPos := Pos(AnsiString(CLOSING_FLAG), TempStr);
        if CloseFlagPos > 0 then
        begin
          ReceivedStr := Copy(TempStr, 1, CloseFlagPos + 2);
          if CheckSum(ReceivedStr) then
          begin
            // Exact Checksum
            FReceivedData := FReceivedData + Copy(ReceivedStr, 1, Length(ReceivedStr) - 2);
            TempStr := Copy(TempStr, CloseFlagPos + 3, Length(TempStr));
          end
          else
          begin
            FLastResult := E_NAK_CHECKSUM;
            SetEvent(FSyncMsgEvent);
            FReceivedBuffer := '';
            exit;
          end;
        end;
      until CloseFlagPos <= 0;

      FLastResult := D_OK;
      SetEvent(FSyncMsgEvent);
      FReceivedBuffer := '';
    end
    else exit;


//  end
//  else
//  begin
//    FLastResult := D_FALSE;
//    SetEvent(FSyncMsgEvent);
//    FReceivedBuffer := '';
//  end;
end;

function TWMIconLogo.ParsePlaybackStatus(ABuffer: AnsiString): TPlaybackStatus;
begin
  ZeroMemory(@Result, SizeOf(TPlaybackStatus));

  if Length(ABuffer) < 22 then exit;
  with Result do
  begin
    CardID := Ord(ABuffer[4]);
    ItemNumber := PAnsiCharToWordR(@ABuffer[5]);
    case ItemNumber of
      $0001..$0FFF: // Logo
        with vtLogoStatus do
        begin
          LogoNumber  := PAnsiCharToWordR(@ABuffer[7]);
          NumFrames   := PAnsiCharToWordR(@ABuffer[9]);
          HPos        := PAnsiCharToWordR(@ABuffer[11]);
          VPos        := PAnsiCharToWordR(@ABuffer[13]);
          Size        := PAnsiCharToWordR(@ABuffer[15]);
          HPixels     := PAnsiCharToWordR(@ABuffer[17]);
          VLines      := PAnsiCharToWordR(@ABuffer[19]);

          with ImageInfo do
          begin
            PlayStatus  := TPlayStatus((Ord(ABuffer[21]) and $03));
            TTMode      := TTTMode((Ord(ABuffer[21]) and $21) shr 5);
            ScanLine    := TScanLineType((Ord(ABuffer[21]) and $40) shr 6);
            VideoStatus := TVideoStatus((Ord(ABuffer[21]) and $80) shr 7);
          end;
        end;
      $1000..$1FFF: // Character Page (CP) Numbers
        with vtCharacterPageStatus do
        begin
          CharacterWindows  := PAnsiCharToIntR6(@ABuffer[7]);
          HPos              := PAnsiCharToWordR(@ABuffer[13]);
          VPos              := PAnsiCharToWordR(@ABuffer[15]);
          CharSetID         := Ord(ABuffer[17]);
        end;
      $2000..$2FFF: // Character Window (CW) Numbers
        with vtCharacterWindowStatus do
        begin
          FFtype            := Ord(ABuffer[7]);
          BackgroundNumber  := Ord(ABuffer[8]);
          CWAttributes      := PAnsiCharToWordR(@ABuffer[9]);
          HPos              := PAnsiCharToWordR(@ABuffer[11]);
          VPos              := PAnsiCharToWordR(@ABuffer[13]);
          CharSetID         := Ord(ABuffer[15]);
        end;
    end;
  end;
end;

function TWMIconLogo.ParseItemInfo(ABuffer: AnsiString): TItemInfo;
begin
  ZeroMemory(@Result, SizeOf(TItemInfo));

  if Length(ABuffer) < 22 then exit;
  with Result do
  begin
    CardID := Ord(ABuffer[4]);
    ItemNumber := PAnsiCharToWordR(@ABuffer[5]);
    case ItemNumber of
      $0001..$0FFF: // Logo
        with vtLogoItemInfo do
        begin
          LogoNumber  := PAnsiCharToWordR(@ABuffer[7]);

          with ImageInfo do
          begin
            TTMode            := TTTMode(Ord(ABuffer[9]) and $01);
            OutOfMemory       := (Ord(ABuffer[9]) and $02) > $00;
            WriteProtect      := (Ord(ABuffer[9]) and $04) > $00;
            DelOrCreateFailed := (Ord(ABuffer[9]) and $08) > $00;
            FillMode          := TFillMode((Ord(ABuffer[9]) and $10) shr 4);
            ScanLine          := TScanLineType((Ord(ABuffer[9]) and $40) shr 6);
            VideoStatus       := TVideoStatus((Ord(ABuffer[9]) and $80) shr 7);
          end;

          NumFrames   := PAnsiCharToWord(@ABuffer[10]);
          HPos        := PAnsiCharToWordR(@ABuffer[12]);
          VPos        := PAnsiCharToWordR(@ABuffer[14]);
          Size        := PAnsiCharToWordR(@ABuffer[16]);
          HPixels     := PAnsiCharToWordR(@ABuffer[18]);
          VLines      := PAnsiCharToWordR(@ABuffer[20]);
        end;
      $1000..$1FFF: // Character Page (CP) Numbers
        with vtCharacterPageItemInfo do
        begin
          CharacterWindows  := PAnsiCharToIntR6(@ABuffer[7]);
          HPos              := PAnsiCharToWordR(@ABuffer[13]);
          VPos              := PAnsiCharToWordR(@ABuffer[15]);
          CharSetID         := Ord(ABuffer[17]);
        end;
      $2000..$2FFF: // Character Window (CW) Numbers
        with vtCharacterWindowItemInfo do
        begin
          FFtype            := Ord(ABuffer[7]);
          BackgroundNumber  := Ord(ABuffer[8]);
          CWAttributes      := PAnsiCharToWordR(@ABuffer[9]);
          HPos              := PAnsiCharToWordR(@ABuffer[11]);
          VPos              := PAnsiCharToWordR(@ABuffer[13]);
          CharSetID         := Ord(ABuffer[15]);
        end;
    end;
  end;
end;

function TWMIconLogo.ParseKeyerStatus(ABuffer: AnsiString): TKeyerStatus;
begin
  ZeroMemory(@Result, SizeOf(TKeyerStatus));

  if Length(ABuffer) < 14 then exit;
  with Result do
  begin
    KeyerID       := Ord(ABuffer[4]);
    ItemNumber    := PAnsiCharToWordR(@ABuffer[5]);
    Offset        := Ord(FReceivedData[7]);
    Gain          := Ord(FReceivedData[8]);
    Transparency  := Ord(FReceivedData[9]);
    InRate        := Ord(FReceivedData[10]);
    OutRate       := Ord(FReceivedData[11]);
    RampAmp       := Ord(FReceivedData[12]);

    with State do
    begin
      AdditiveKey   := (Ord(ABuffer[13]) and $01) > $00;
      SelfKey       := (Ord(ABuffer[13]) and $08) > $00;
      InTransition  := (Ord(ABuffer[13]) and $10) > $00;
      BypassRelayOn := (Ord(ABuffer[13]) and $20) > $00;
      TallyOn       := (Ord(ABuffer[13]) and $40) > $00;
      KeyerEnabled  := (Ord(ABuffer[13]) and $80) > $00;
    end;
  end;
end;

function TWMIconLogo.ParseKeyerMode(ABuffer: AnsiString): TKeyerMode;
begin
  ZeroMemory(@Result, SizeOf(TKeyerMode));

  if Length(ABuffer) < 6 then exit;
  with Result do
  begin
    CardID        := Ord(ABuffer[4]);
    ExternalMode  := (Ord(ABuffer[5]) and $01) > $00;
  end;
end;

function TWMIconLogo.ParseAniTimelineStatus(ABuffer: AnsiString): TAniTimelineStatus;
begin
  ZeroMemory(@Result, SizeOf(TAniTimelineStatus));

  if Length(ABuffer) < 18 then exit;
  with Result do
  begin
    PlaybackID  := Ord(ABuffer[4]);
    ItemNumber  := PAnsiCharToWordR(@ABuffer[5]);
    Delay       := PAnsiCharToIntR(@ABuffer[7]);
    Pause       := PAnsiCharToIntR(@ABuffer[11]);
    NextImage   := PAnsiCharToWordR(@ABuffer[15]);

    with MotionFlags do
    begin
      ItemTimeAndTempSettings := TItemTimeAndTempSettings((Ord(ABuffer[17]) and $01));
      FadeOffAfterRun         := (Ord(ABuffer[17]) and $02) = $02;
      CutOffAfterRun          := (Ord(ABuffer[17]) and $04) = $04;
      FadeOffBeforeRun        := (Ord(ABuffer[17]) and $08) = $08;
      CutOffBeforeRun         := (Ord(ABuffer[17]) and $10) = $10;
      MotionSequenceCommand   := TMotionSequenceCommand((Ord(ABuffer[17]) and $60) shr 5);
      MotionLogo              := TMotionLogo((Ord(ABuffer[17]) and $80) shr 7);
    end;
  end;
end;

procedure TWMIconLogo.ParsePlaybackAllStatus(ABuffer: AnsiString;
                                             var APlaybackStatus: TPlaybackStatus;
                                             var AKeyerMode: TKeyerMode;
                                             var AAniTimelineStatus: TAniTimelineStatus;
                                             var AKeyerStatus: TKeyerStatus);
var
  TempStr: AnsiString;
  ParseStr: AnsiString;
  CloseFlagPos: Integer;
begin
  ZeroMemory(@APlaybackStatus, SizeOf(TPlaybackStatus));
  ZeroMemory(@AKeyerMode, SizeOf(TKeyerMode));
  ZeroMemory(@AAniTimelineStatus, SizeOf(TAniTimelineStatus));
  ZeroMemory(@AKeyerStatus, SizeOf(TKeyerStatus));

  TempStr := FReceivedData;

  CloseFlagPos := 0;
  repeat
    CloseFlagPos := Pos(AnsiChar(CLOSING_FLAG), TempStr);
    if CloseFlagPos > 0 then
    begin
      ParseStr := Copy(TempStr, 1, CloseFlagPos);
      TempStr := Copy(TempStr, CloseFlagPos + 1, Length(TempStr));

      if Length(ParseStr) > 0 then
        case Ord(ParseStr[3]) of
          Ord('P'): APlaybackStatus := ParsePlaybackStatus(ParseStr);
          Ord('J'): AKeyerMode := ParseKeyerMode(ParseStr);
          Ord('A'): AAniTimelineStatus := ParseAniTimelineStatus(ParseStr);
          Ord('K'): AKeyerStatus := ParseKeyerStatus(ParseStr);
        end;
    end
    else exit;
  until CloseFlagPos <= 0;
end;

procedure TWMIconLogo.ParseKeyersAllStatus(ABuffer: AnsiString;
                                           var AKeyerStatus: TKeyerStatus;
                                           var AKeyerMode: TKeyerMode);
var
  TempStr: AnsiString;
  ParseStr: AnsiString;
  CloseFlagPos: Integer;
begin
  ZeroMemory(@AKeyerStatus, SizeOf(TKeyerStatus));
  ZeroMemory(@AKeyerMode, SizeOf(TKeyerMode));

  TempStr := FReceivedData;

  CloseFlagPos := 0;
  repeat
    CloseFlagPos := Pos(AnsiChar(CLOSING_FLAG), TempStr);
    if CloseFlagPos > 0 then
    begin
      ParseStr := Copy(TempStr, 1, CloseFlagPos);
      TempStr := Copy(TempStr, CloseFlagPos + 1, Length(TempStr));

      if Length(ParseStr) > 0 then
        case Ord(ParseStr[3]) of
          Ord('K'): AKeyerStatus := ParseKeyerStatus(ParseStr);
          Ord('J'): AKeyerMode := ParseKeyerMode(ParseStr);
        end;
    end
    else exit;
  until CloseFlagPos <= 0;
end;

{ Playback Control }

function TWMIconLogo.PlayItem(ACardID, AKeyerID: Byte; AItemNumber: Word;
                              AKeyerCmd: TKeyerCommand; AFlags: TPlayItemFlags;
                              var APlaybackStatus: TPlaybackStatus;
                              var AKeyerMode: TKeyerMode;
                              var AAniTimelineStatus: TAniTimelineStatus;
                              var AKeyerStatus: TKeyerStatus): Integer;
var
  Buffer: AnsiString;
  KeyerCmd: Byte;
  Flags: Byte;
begin
  ZeroMemory(@APlaybackStatus, SizeOf(TPlaybackStatus));
  ZeroMemory(@AKeyerMode, SizeOf(TKeyerMode));
  ZeroMemory(@AAniTimelineStatus, SizeOf(TAniTimelineStatus));
  ZeroMemory(@AKeyerStatus, SizeOf(TKeyerStatus));

  KeyerCmd := $00;
  with AKeyerCmd do
  begin
    if ToggleFade then KeyerCmd := KeyerCmd or $04;
    if ToggleCut then KeyerCmd := KeyerCmd or $08;
    if FadeOn then KeyerCmd := KeyerCmd or $10;
    if CutOn then KeyerCmd := KeyerCmd or $20;
    if FadeOff then KeyerCmd := KeyerCmd or $40;
    if CutOff then KeyerCmd := KeyerCmd or $80;
  end;

  Flags := $00;
  with AFlags do
  begin
    if StoredMotion then Flags := Flags or $10;
    if KeyerCmdAbove then Flags := Flags or $20;
    if RunImmediately then Flags := Flags or $40;
    if ReloadImage then Flags := Flags or $80;
  end;

  Buffer := AnsiChar(ACardID) +
            AnsiChar(AKeyerID) +
            WordToAnsiStringR(AItemNumber) +
            AnsiChar(KeyerCmd) +
            AnsiChar(Flags);

  Result := TransmitCommand(Byte('P'), Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    ParsePlaybackAllStatus(FReceivedData, APlaybackStatus, AKeyerMode, AAniTimelineStatus, AKeyerStatus);
  end;
end;

function TWMIconLogo.QueryCurrentItem(ACardID: Byte;
                              var APlaybackStatus: TPlaybackStatus;
                              var AKeyerMode: TKeyerMode;
                              var AAniTimelineStatus: TAniTimelineStatus;
                              var AKeyerStatus: TKeyerStatus): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@APlaybackStatus, SizeOf(TPlaybackStatus));
  ZeroMemory(@AKeyerMode, SizeOf(TKeyerMode));
  ZeroMemory(@AAniTimelineStatus, SizeOf(TAniTimelineStatus));
  ZeroMemory(@AKeyerStatus, SizeOf(TKeyerStatus));

  Buffer := AnsiChar(ACardID);

  Result := TransmitCommand(Byte('Q'), Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    ParsePlaybackAllStatus(FReceivedData, APlaybackStatus, AKeyerMode, AAniTimelineStatus, AKeyerStatus);
  end;
end;

//function TWMIconLogo.ItemInfoRequest(ACardID: Byte; AStartItemNumber, AEndItemNumber: Word;
//                                     var AItemInfo: TItemInfo): Integer;
function TWMIconLogo.ItemInfoRequest(ACardID: Byte; AItemNumber: Word;
                                     var AItemInfo: TItemInfo): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@AItemInfo, SizeOf(TItemInfo));

//  Buffer := AnsiChar(ACardID) +
//            WordToAnsiStringR(AStartItemNumber) +
//            WordToAnsiStringR(AEndItemNumber);

  Buffer := AnsiChar(ACardID) +
            WordToAnsiStringR(AItemNumber) +
            WordToAnsiStringR(AItemNumber);

  Result := TransmitCommand(Byte('I'), Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    AItemInfo := ParseItemInfo(FReceivedData);
  end;
end;

function TWMIconLogo.ChangeItemPlaybackParameters(ACardID: Byte; AItemNumber: Word;
                                                  HPos, VPos: Integer; AFlags: TChangeItemFlags;
                                                  var APlaybackStatus: TPlaybackStatus): Integer;
var
  Buffer: AnsiString;
  Flags: Byte;
begin
  ZeroMemory(@APlaybackStatus, SizeOf(TPlaybackStatus));

  Flags := $00;
  with AFlags do
  begin
    if PosMode = cpAbsolutePos then Flags := Flags or $40;
    if SaveMode = csSavePosition then Flags := Flags or $80;
  end;

  Buffer := AnsiChar(ACardID) +
            WordToAnsiStringR(AItemNumber) +
            WordToAnsiStringR(HPos) +
            WordToAnsiStringR(VPos) +
            AnsiChar(Flags);

  Result := TransmitCommand(Byte('X'), Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    APlaybackStatus := ParsePlaybackStatus(FReceivedData);
  end;
end;

{ Keyer Control Command }

function TWMIconLogo.KeyerControl(ACardID: Byte; AKeyerCmd: TKeyerCommand;
                                  var AKeyerStatus: TKeyerStatus): Integer;
var
  Buffer: AnsiString;
  KeyerCmd: Byte;
begin
  ZeroMemory(@AKeyerStatus, SizeOf(TKeyerStatus));

  KeyerCmd := $00;
  with AKeyerCmd do
  begin
    if ToggleFade then KeyerCmd := KeyerCmd or $04;
    if ToggleCut then KeyerCmd := KeyerCmd or $08;
    if FadeOn then KeyerCmd := KeyerCmd or $10;
    if CutOn then KeyerCmd := KeyerCmd or $20;
    if FadeOff then KeyerCmd := KeyerCmd or $40;
    if CutOff then KeyerCmd := KeyerCmd or $80;
  end;

  Buffer := AnsiChar(ACardID) +
            AnsiChar(KeyerCmd);

  Result := TransmitCommand(Byte('F'), Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    AKeyerStatus := ParseKeyerStatus(FReceivedData);
  end;
end;

function TWMIconLogo.ChangeKeyerMode(ACardID: Byte; AChangeMode: TKeyerChangeMode;
                                     AOutputMode: TKeyerOutputMode;
                                     var AKeyerMode: TKeyerMode): Integer;
var
  Buffer: AnsiString;
  Mode: Byte;
begin
  ZeroMemory(@AKeyerMode, SizeOf(TKeyerMode));

  Mode := $00;
  if AOutputMode = koKeyFill then Mode := Mode or $01;
  if AChangeMode = kcSave then Mode := Mode or $80;

  Buffer := AnsiChar(ACardID) +
            AnsiChar(Mode);

  Result := TransmitCommand(Byte('J'), Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    AKeyerMode := ParseKeyerMode(FReceivedData);
  end;
end;

function TWMIconLogo.ChangeVisualKeyerAttributes(AKeyerID: Byte; AItemNumber: Word;
                                                 AOffset, AGain, ATransParency: Byte;
                                                 AFlags: TChangeVisualKeyerAttributes;
                                                 var AKeyerStatus: TKeyerStatus): Integer;
var
  Buffer: AnsiString;
  Flags: Byte;
begin
  ZeroMemory(@AKeyerStatus, SizeOf(TKeyerStatus));

  Flags := $00;
  with AFlags do
  begin
    if AdditiveKey then Flags := Flags or $01;
    if SelfKey then Flags := Flags or $40;
    if ChangeMode = kcSave then Flags := Flags or $80;
  end;

  Buffer := AnsiChar(AKeyerID) +
            WordToAnsiStringR(AItemNumber) +
            AnsiChar(AOffset) +
            AnsiChar(AGain) +
            AnsiChar(ATransParency) +
            AnsiChar(Flags);

  Result := TransmitCommand(Byte('V'), Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    AKeyerStatus := ParseKeyerStatus(FReceivedData);
  end;
end;

function TWMIconLogo.ChangeTransitionAttributes(AKeyerID: Byte; AItemNumber: Word;
                                                AInRate, AOutRate, ARampAmp: Byte;
                                                AFlags: TKeyerChangeMode;
                                                var AKeyerStatus: TKeyerStatus): Integer;
var
  Buffer: AnsiString;
  Flags: Byte;
begin
  ZeroMemory(@AKeyerStatus, SizeOf(TKeyerStatus));

  Flags := $00;
  if AFlags = kcSave then Flags := Flags or $80;

  Buffer := AnsiChar(AKeyerID) +
            WordToAnsiStringR(AItemNumber) +
            AnsiChar(AInRate) +
            AnsiChar(AOutRate) +
            AnsiChar(ARampAmp) +
            AnsiChar(Flags);

  Result := TransmitCommand(Byte('T'), Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    AKeyerStatus := ParseKeyerStatus(FReceivedData);
  end;
end;

function TWMIconLogo.QueryKeyerStatus(AKeyerID: Byte; AItemNumber: Word;
                                      var AKeyerStatus: TKeyerStatus;
                                      var AKeyerMode: TKeyerMode): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@AKeyerStatus, SizeOf(TKeyerStatus));
  ZeroMemory(@AKeyerMode, SizeOf(TKeyerMode));

  Buffer := AnsiChar(AKeyerID) +
            WordToAnsiStringR(AItemNumber);

  Result := TransmitCommand(Byte('K'), Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    ParseKeyersAllStatus(FReceivedData, AKeyerStatus, AKeyerMode);
  end;
end;

{ Item Create/Delete Command }

function TWMIconLogo.CreateItemLogo(ACardID: Byte; AItemNumber: Word;
                                    ALogoItem: TLogoItem;
                                    var AItemInfo: TItemInfo): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@AItemInfo, SizeOf(TItemInfo));

  Buffer := AnsiChar(ACardID) +
            WordToAnsiStringR(AItemNumber);
  with ALogoItem do
  begin
    Buffer := Buffer + WordToAnsiStringR(LogoNumber) +
                       WordToAnsiStringR(Size) +
                       WordToAnsiStringR(HPixels) +
                       WordToAnsiStringR(VLines) +
                       WordToAnsiStringR(NumFrames);
  end;

  Result := TransmitCommand(Byte('C'), Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    AItemInfo := ParseItemInfo(FReceivedData);
  end;
end;

function TWMIconLogo.CreateItemCharacterPage(ACardID: Byte; AItemNumber: Word;
                                             ACharacterPageItem: TCharacterPageItem;
                                             var AItemInfo: TItemInfo): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@AItemInfo, SizeOf(TItemInfo));

  Buffer := AnsiChar(ACardID) +
            WordToAnsiStringR(AItemNumber);
  with ACharacterPageItem do
  begin
    Buffer := Buffer + IntToAnsiStringR6(CharacterWindows) +
                       WordToAnsiStringR(HPos) +
                       WordToAnsiStringR(VPos);
  end;

  Result := TransmitCommand(Byte('C'), Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    AItemInfo := ParseItemInfo(FReceivedData);
  end;
end;

function TWMIconLogo.CreateItemCharacterWindow(ACardID: Byte; AItemNumber: Word;
                                               ACharacterWindowItem: TCharacterWindowItem;
                                               var AItemInfo: TItemInfo): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@AItemInfo, SizeOf(TItemInfo));

  Buffer := AnsiChar(ACardID) +
            WordToAnsiStringR(AItemNumber);
  with ACharacterWindowItem do
  begin
    Buffer := Buffer + AnsiChar(FFtype) +
                       AnsiChar(BackgroundNumber) +
                       WordToAnsiStringR(CWAttributes) +
                       AnsiChar(CharSetID) +
                       WordToAnsiStringR(HPos) +
                       WordToAnsiStringR(VPos) +
                       AnsiChar(Spare);
  end;

  Result := TransmitCommand(Byte('C'), Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    AItemInfo := ParseItemInfo(FReceivedData);
  end;
end;

function TWMIconLogo.CreateItemCharacterSet(ACardID: Byte; AItemNumber: Word;
                                            ACharacterSetItem: TCharacterSetItem;
                                            var AItemInfo: TItemInfo): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@AItemInfo, SizeOf(TItemInfo));

  Buffer := AnsiChar(ACardID) +
            WordToAnsiString(AItemNumber);
  with ACharacterSetItem do
  begin
    Buffer := Buffer + DWordToAnsiString(TotalCSBytes) +
                       AnsiString(Spare);
  end;

  Result := TransmitCommand(Byte('C'), Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    AItemInfo := ParseItemInfo(FReceivedData);
  end;
end;

function TWMIconLogo.DeleteItem(APlaybackID: Byte; AItemNumber: Word;
                                var AItemInfo: TItemInfo): Integer;
var
  Buffer: AnsiString;
begin
  ZeroMemory(@AItemInfo, SizeOf(TItemInfo));

  Buffer := AnsiChar(APlaybackID) +
            WordToAnsiStringR(AItemNumber);

  Result := TransmitCommand(Byte('D'), Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    AItemInfo := ParseItemInfo(FReceivedData);
  end;
end;

{ Animation Timeline Commands }

function TWMIconLogo.ChangeAnimationTimelineParameters(APlaybackID: Byte; AItemNumber: Word;
                                                       ADelay, APuase: DWORD;
                                                       ANextImage: Word;
                                                       AMotionFlags: TMotionFlags;
                                                       var AAniTimelineStatus: TAniTimelineStatus): Integer;
var
  Buffer: AnsiString;
  Flags: Byte;
begin
  ZeroMemory(@AAniTimelineStatus, SizeOf(TAniTimelineStatus));

  Flags := $00;
  with AMotionFlags do
  begin
    if ItemTimeAndTempSettings = itHasSettings then Flags := Flags or $01;
    if FadeOffAfterRun then Flags := Flags or $02;
    if CutOffAfterRun then Flags := Flags or $04;
    if FadeOffBeforeRun then Flags := Flags or $08;
    if CutOffBeforeRun then Flags := Flags or $10;

    case MotionSequenceCommand of
      msRunHoldLastFrame: ;
      msRunCueNextImage: Flags := Flags or $20;
      msRunPlayNextImage: Flags := Flags or $40;
      msReserved: Flags := Flags or $60;
    end;

    if MotionLogo = mlMotionLogo then Flags := Flags or $80;
  end;

  Buffer := AnsiChar(APlaybackID) +
            WordToAnsiStringR(AItemNumber)+
            IntToAnsiStringR(ADelay)+
            IntToAnsiStringR(APuase)+
            WordToAnsiStringR(ANextImage)+
            AnsiChar(Flags);

  Result := TransmitCommand(Byte('A'), Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    AAniTimelineStatus := ParseAniTimelineStatus(FReceivedData);
  end;
end;

end.
