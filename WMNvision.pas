unit WMNvision;

interface

uses
  Windows, Messages, SysUtils, Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms,
  Vcl.Dialogs, SyncObjs, WMSerial;

const
  // Nak Received, Error Bit
  NVISION_NAK_UNDEFINED = $01;
  NVISION_NAK_SYNTAX    = $02;
  NVISION_NAK_CHECKSUM  = $04;
  NVISION_NAK_PARITY    = $10;
  NVISION_NAK_OVERRUN   = $20;
  NVISION_NAK_FRAMING   = $40;
  NVISION_NAK_TIMEOUT   = $80;

  // Error codes
  NVISION_ERR_UNDEFINED      = $00; // Undefined
  NVISION_ERR_INVALIDDATA    = $01; // Invalid Data
  NVISION_ERR_CANNOTEXEC_CMD = $02; // Device cannot execute command or address is scramble mapped
                                    // to null
  NVISION_ERR_CHECKSUM       = $03; // Checksum error in message
  NVISION_ERR_UNKNOWN_CMD    = $04; // Unknown command
  NVISION_ERR_OVERRUN        = $05; // Communications port overrun error
  NVISION_ERR_COUNT          = $06; // Count Error. The message byte count does not correspond to the
                                    // expected count for the command(s) received.
  NVISION_ERR_UNMAPPED       = $07; // Unmapped error. A scrambled source or destination resolves to
                                    // no physical source or destination.
  NVISION_ERR_PARITY         = $08; // Parity error
  NVISION_ERR_NOT_SUPPORTED  = $09; // Command not supported by this device.
  NVISION_ERR_BUSY           = $0A; // Busy (typically the result of a queue overflow)
  NVISION_ERR_INVALID_ADDR   = $0B; // Invalid addressing mode
  NVISION_ERR_TIMEOUT        = $0C; // Timeout error

  // Signal Types
//  NVISION_SIGNALTYPE_RESERVED_START = $00; // reserved
  NVISION_SIGNALTYPE_AES_ASYNC      = $01; // AES Async
  NVISION_SIGNALTYPE_AES_SYNC       = $02; // AES Sync
  NVISION_SIGNALTYPE_MACHINE_DEST   = $03; // Machine Control - Destination is Controlling (Also referred to as ¡°Data Reverse¡±)
  NVISION_SIGNALTYPE_MONITOR        = $04; // Monitor
  NVISION_SIGNALTYPE_MACHINE_BROAD  = $05; // Machine Control - Broadcast
  NVISION_SIGNALTYPE_DIGTAL_VIDEO   = $06; // Digital Video (NV6064, NV6128, NV6256 and NV6904 routers only)
  NVISION_SIGNALTYPE_ASE_MONO       = $07; // AES Mono
  NVISION_SIGNALTYPE_MACHINE_SOURCE = $08; // Machine Control - Source is Controlling (Also referred to as ¡°Data Forward¡±)
  NVISION_SIGNALTYPE_SWB_VIDEO      = $09; // SWB Digital Video
  NVISION_SIGNALTYPE_ANA_AUDIO      = $0A; // Analog Audio
  NVISION_SIGNALTYPE_VIDEO          = $0B; // Video, Async AES or LTC
  NVISION_SIGNALTYPE_SD_VIDEO       = $7F; // SD Digital Video (NV6064, NV6128, NV6256 and NV6904 routers only)
//  NVISION_SIGNALTYPE_RESERVED_END   = x$FF; // reserved

type
  TLockStatus = packed record
    Level: Byte;              // Level
    LockID: Byte;
    LockAD: Byte;
    case vType: Byte of       // 0X00: Source
                              // 0X01: Destnation
        0: (Source: Word);
        1: (Destnation: Word);
  end;

  TProtectStatus = packed record
    Level: Byte;              // Level
    ProtectID: Byte;
    ProtectAD: Byte;
    case vType: Byte of       // 0X00: Source
                              // 0X01: Destnation
        0: (Source: Word);
        1: (Destnation: Word);
  end;

  TLockProtectStatus = packed record
    Level: Byte;              // Level
    LockProtectID: Byte;
    LockProtectAD: Byte;
    case vType: Byte of       // 0X00: Source
                              // 0X01: Destnation
        0: (Source: Word);
        1: (Destination: Word);
  end;

  TRouterStatus = packed record
    Level: Byte;              // Level
    Source: Word;             // Source
    Destination: Word;        // Destination
    LockProtectFlag: Byte;    // Locked & Protected Flag
                              // Bit 0: 0 = source unlocked, 1 = source locked
                              // Bit 1: 0 = source unprotected, 1 = source protected
                              // Bit 2: 0 = destination unlocked, 1 = destination locked
                              // Bit 3: 0 = destination unprotected, 1 = destination protected
                              // Bit 4: reserved
                              // Bit 5: reserved
                              // Bit 6: reserved
                              // Bit 7: reserved
  end;

  TStatus = packed record
     case vType: Byte of      // 0XD0: Status
                              // 0XD3: Source Lock
                              // 0XD4: Source Protect
                              // 0XD5: Destination Lock
                              // 0XD6: Destination Protect
        0: (RouterStatus: TRouterStatus);
        1: (SourceLock: Boolean;
            SourceLockStatus: TLockProtectStatus);
        2: (SourceProtect: Boolean;
            SourceProtectStatus: TLockProtectStatus);
        3: (DestinationLock: Boolean;
            DestinationLockStatus: TLockProtectStatus;);
        4: (DestinationProtect: Boolean;
            DestinationProtectStatus: TLockProtectStatus);
  end;

  TLevelConfiguration = packed record
    Level: Byte;
    SignalType: Byte;
    SourceStart: Word;
    SourceEnd: Word;
    SourceControllerOffset: Word;
    SourceNull: Word;
    DestinationStart: Word;
    DestinationEnd: Word;
    DestinationControllerOffset: Word;
  end;

  TWMNVision = class(TWMSerial)
  private
    { Private declarations }
    FCaption: String;
    FDeviceID: Word;
    FCriticalSection: TCriticalSection;

    procedure SetCaption(AValue: String);
    procedure SetDeviceID(AValue: Word);

    function SendCommand(ALevel, ACMD: Byte; ADataBuf: String; ADataSize: Integer): Integer;
  protected
    { Protected declarations }
    procedure DataEvent; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    function CheckSum(AValue: AnsiString): Boolean;
    function TransmitCommand(ALevel, ACMD: Byte; ADataBuf: String; ADataSize: Integer): Integer;

    // NVision Router Function & Procedure
    // Router Control Command Messages
    function Take(ALevel: Byte; ASource, ADestination: Word; var AStatus: TStatus): Integer;                            // 0X50
    function GetDestinationStatus(ALevel: Byte; ADestination: Word; var ARouterStatus: TRouterStatus): Integer;         // 0X51
    function LockDestination(ALevel: Byte; ADestination: Word; var ALockProtectStatus: TLockProtectStatus): Integer;    // 0X55
    function ProtectDestination(ALevel: Byte; ADestination: Word; var ALockProtectStatus: TLockProtectStatus): Integer; // 0X56
    function ReleaseSource(ALevel: Byte; ASource: Word; var ALockProtectStatus: TLockProtectStatus): Integer;           // 0X57
    function ReleaseDestination(ALevel: Byte; ADestination: Word; var ALockProtectStatus: TLockProtectStatus): Integer; // 0X58
    function GetLevelConfigration(ALevel: Byte; var ALevelConfiguration: TLevelConfiguration): Integer;                    // 0X59
  published
    { Published declarations }
    property Caption: String read FCaption write SetCaption;
    property DeviceID: Word read FDeviceID write SetDeviceID;
  end;

implementation

{ TWMNVision }

constructor TWMNVision.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FCriticalSection := TCriticalSection.Create;
  FLastResult := D_OK;
//  if SyncMode then OnDataEvent := DataEvent;
end;

destructor TWMNVision.Destroy;
begin
  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

procedure TWMNVision.SetCaption(AValue: String);
begin
  if AValue <> FCaption then FCaption := AValue;
end;

procedure TWMNVision.SetDeviceID(AValue: Word);
begin
  if not (AValue in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if AValue <> FDeviceID then FDeviceID := AValue;
end;

function TWMNVision.CheckSum(AValue: AnsiString): Boolean;
var
  I, Len: Integer;
  CRC: Byte;
begin
  Result := False;

  Len := Length(AValue);
  CRC := 0;
  for I := 2 to Len - 1 do
    CRC := CRC + Ord(AValue[I]);
//  CRC := not (CRC) + 1;

  Result := (CRC = Ord(AValue[Len]));
end;

function TWMNVision.SendCommand(ALevel, ACMD: Byte; ADataBuf: String; ADataSize: Integer): Integer;
var
  Buffer: PByte;
  CheckSum: Byte;
  I: integer;
  ErrCnt: Integer;
begin
  Result := D_FALSE;

  Buffer := GetMemory(ADataSize + 8);
  try
    Buffer[0] := $FF;           // STX
    Buffer[1] := $FE;           // DDID
    Buffer[2] := ALevel;        // DDAD
    Buffer[3] := $FE;           // SSID
    Buffer[4] := ALevel;        // SSAD
    Buffer[5] := ADataSize + 1; // SSAD
    Buffer[6] := ACMD;          // SSAD
    for I := 7 to ADataSize + 6 do
      Buffer[I] := Ord(ADataBuf[I - 6]);

//    Buffer := AnsiChar($FF) +                       // STX
//              AnsiChar($FE) + AnsiChar(ALevel) +    // DDID, DDAD
//              AnsiChar($FE) + AnsiChar(ALevel) +    // SSID, SSAD
//              AnsiChar(ADataSize + 1) + AnsiChar(ACMD) + AnsiString(ADataBuf);

    CheckSum := $FE + ALevel + $FE + ALevel + ADataSize + 1 + ACMD;
    for I := 1 to ADataSize do
      CheckSum := CheckSum + Ord(ADataBuf[I]);

  //  CheckSum := 0 - CheckSum;
    Buffer[ADataSize + 7] := CheckSum;

    ErrCnt := 0;
    while ErrCnt < MAX_RETRY do
    begin
      if SendData(Pointer(Buffer), ADataSize + 8) = D_FALSE then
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

function TWMNVision.TransmitCommand(ALevel, ACMD: Byte; ADataBuf: String; ADataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_FALSE;

  FReceivedBuffer := '';
  FReceivedData := '';

  FCriticalSection.Enter;
  try
    if SendCommand(ALevel, ACMD, ADataBuf, ADataSize) = D_OK then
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

procedure TWMNVision.DataEvent;
var
  ByteCount: Integer;
begin
  inherited;
  if Length(FReceivedBuffer) < 1 then exit;
  case Ord(FReceivedBuffer[1]) of
    $FF:
      begin
        if Length(FReceivedBuffer) < 6 then exit;
        ByteCount := Ord(FReceivedBuffer[6]);
        if Length(FReceivedBuffer) = ByteCount + 7 then
        begin
          if CheckSum(FReceivedBuffer) then
          begin
            FReceivedData := System.Copy(FReceivedBuffer, 2, ByteCount + 5);
            FLastResult := D_OK;
          end
          else FLastResult := E_NAK_CHECKSUM;
          SetEvent(FSyncMsgEvent);
          FReceivedBuffer := '';
        end
        else if (ByteCount <= 0) or (Length(FReceivedBuffer) > ByteCount + 3) then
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

{ Router Control Command Messages }

function TWMNVision.Take(ALevel: Byte; ASource, ADestination: Word; var AStatus: TStatus): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ZeroMemory(@AStatus, SizeOf(TStatus));

  Buffer := WordToAnsiStringR(ASource) + WordToAnsiStringR(ADestination);
  Result := TransmitCommand(ALevel, $50, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) < 6 then exit;

    case Ord(FReceivedData[6]) of
      $D0:  // Router Status
        begin
          with AStatus.RouterStatus do
          begin
            Level       := Ord(FReceivedData[4]);
            Source      := PAnsiCharToWordR(@FReceivedData[7]);
            Destination := PAnsiCharToWordR(@FReceivedData[9]);
            if Length(FReceivedData) >= 11 then
              AStatus.RouterStatus.LockProtectFlag := Ord(FReceivedData[11]);
          end;
        end;
      $D3:  // Source Lock
        begin
          AStatus.SourceLock := True;
          with AStatus.SourceLockStatus do
          begin
            Level         := Ord(FReceivedData[4]);
            Source        := Ord(FReceivedData[7]);
            LockProtectID := Ord(FReceivedData[9]);
            LockProtectAD := Ord(FReceivedData[10]);
          end;
        end;
      $D4:  // Source Protect
        begin
          AStatus.SourceProtect := True;
          with AStatus.SourceProtectStatus do
          begin
            Level         := Ord(FReceivedData[4]);
            Source        := Ord(FReceivedData[7]);
            LockProtectID := Ord(FReceivedData[9]);
            LockProtectAD := Ord(FReceivedData[10]);
          end;
        end;
      $D5:  // Destination Lock
        begin
          AStatus.DestinationLock := True;
          with AStatus.DestinationLockStatus do
          begin
            Level         := Ord(FReceivedData[4]);
            Source        := Ord(FReceivedData[7]);
            LockProtectID := Ord(FReceivedData[9]);
            LockProtectAD := Ord(FReceivedData[10]);
          end;
        end;
      $D6:  // Destination Protect
        begin
          AStatus.DestinationProtect := True;
          with AStatus.DestinationProtectStatus do
          begin
            Level         := Ord(FReceivedData[4]);
            Source        := Ord(FReceivedData[7]);
            LockProtectID := Ord(FReceivedData[9]);
            LockProtectAD := Ord(FReceivedData[10]);
          end;
        end;
      $80:  // Error
        Result := Ord(FReceivedData[7]);
    end;
  end;
end;

function TWMNVision.GetDestinationStatus(ALevel: Byte; ADestination: Word; var ARouterStatus: TRouterStatus): Integer; // 0X51
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ZeroMemory(@ARouterStatus, SizeOf(TRouterStatus));

  Buffer := WordToAnsiStringR(ADestination);
  Result := TransmitCommand(ALevel, $51, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) < 6 then exit;

    case Ord(FReceivedData[6]) of
      $D0:  // Router Status
        begin
          with ARouterStatus do
          begin
            Level       := Ord(FReceivedData[4]);
            Source      := PAnsiCharToWordR(@FReceivedData[7]);
            Destination := PAnsiCharToWordR(@FReceivedData[9]);
            if Length(FReceivedData) >= 11 then
              LockProtectFlag := Ord(FReceivedData[11]);
          end;
        end;
      $80:  // Error
        Result := Ord(FReceivedData[7]);
    end;
  end;
end;

function TWMNVision.LockDestination(ALevel: Byte; ADestination: Word; var ALockProtectStatus: TLockProtectStatus): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ZeroMemory(@ALockProtectStatus, SizeOf(TLockProtectStatus));

  Buffer := WordToAnsiStringR(ADestination);
  Result := TransmitCommand(ALevel, $55, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) < 6 then exit;

    case Ord(FReceivedData[6]) of
      $D5:  // Destination Lock
        begin
          with ALockProtectStatus do
          begin
            Level         := Ord(FReceivedData[4]);
            Source        := PAnsiCharToWordR(@FReceivedData[7]);
            LockProtectID := Ord(FReceivedData[9]);
            LockProtectAD := Ord(FReceivedData[10]);
          end;
        end;
      $D6:  // Destination Protect
        begin
          with ALockProtectStatus do
          begin
            Level         := Ord(FReceivedData[4]);
            Source        := PAnsiCharToWordR(@FReceivedData[7]);
            LockProtectID := Ord(FReceivedData[9]);
            LockProtectAD := Ord(FReceivedData[10]);
          end;
        end;
      $80:  // Error
        Result := Ord(FReceivedData[7]);
    end;
  end;
end;

function TWMNVision.ProtectDestination(ALevel: Byte; ADestination: Word; var ALockProtectStatus: TLockProtectStatus): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ZeroMemory(@ALockProtectStatus, SizeOf(TLockProtectStatus));

  Buffer := WordToAnsiStringR(ADestination);
  Result := TransmitCommand(ALevel, $56, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) < 6 then exit;

    case Ord(FReceivedData[6]) of
      $D5:  // Destination Lock
        begin
          with ALockProtectStatus do
          begin
            Level         := Ord(FReceivedData[4]);
            Source        := PAnsiCharToWordR(@FReceivedData[7]);
            LockProtectID := Ord(FReceivedData[9]);
            LockProtectAD := Ord(FReceivedData[10]);
          end;
        end;
      $D6:  // Destination Protect
        begin
          with ALockProtectStatus do
          begin
            Level         := Ord(FReceivedData[4]);
            Source        := PAnsiCharToWordR(@FReceivedData[7]);
            LockProtectID := Ord(FReceivedData[9]);
            LockProtectAD := Ord(FReceivedData[10]);
          end;
        end;
      $80:  // Error
        Result := Ord(FReceivedData[7]);
    end;
  end;
end;

function TWMNVision.ReleaseSource(ALevel: Byte; ASource: Word; var ALockProtectStatus: TLockProtectStatus): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ZeroMemory(@ALockProtectStatus, SizeOf(TLockProtectStatus));

  Buffer := WordToAnsiStringR(ASource);
  Result := TransmitCommand(ALevel, $57, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) < 6 then exit;

    case Ord(FReceivedData[6]) of
      $D3:  // Source Lock
        begin
          with ALockProtectStatus do
          begin
            Level         := Ord(FReceivedData[4]);
            Source        := PAnsiCharToWordR(@FReceivedData[7]);
            LockProtectID := Ord(FReceivedData[9]);
            LockProtectAD := Ord(FReceivedData[10]);
          end;
        end;
      $D4:  // Source Protect
        begin
          with ALockProtectStatus do
          begin
            Level         := Ord(FReceivedData[4]);
            Source        := PAnsiCharToWordR(@FReceivedData[7]);
            LockProtectID := Ord(FReceivedData[9]);
            LockProtectAD := Ord(FReceivedData[10]);
          end;
        end;
      $D7:  // Source Release Success
        begin
        end;
      $80:  // Error
        Result := Ord(FReceivedData[7]);
    end;
  end;
end;

function TWMNVision.ReleaseDestination(ALevel: Byte; ADestination: Word; var ALockProtectStatus: TLockProtectStatus): Integer;
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ZeroMemory(@ALockProtectStatus, SizeOf(TLockProtectStatus));

  Buffer := WordToAnsiStringR(ADestination);
  Result := TransmitCommand(ALevel, $58, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) < 6 then exit;

    case Ord(FReceivedData[6]) of
      $D5:  // Destination Lock
        begin
          with ALockProtectStatus do
          begin
            Level         := Ord(FReceivedData[4]);
            Source        := PAnsiCharToWordR(@FReceivedData[7]);
            LockProtectID := Ord(FReceivedData[9]);
            LockProtectAD := Ord(FReceivedData[10]);
          end;
        end;
      $D6:  // Destination Protect
        begin
          with ALockProtectStatus do
          begin
            Level         := Ord(FReceivedData[4]);
            Source        := PAnsiCharToWordR(@FReceivedData[7]);
            LockProtectID := Ord(FReceivedData[9]);
            LockProtectAD := Ord(FReceivedData[10]);
          end;
        end;
      $D7:  // Destination Release Success
        begin
        end;
      $80:  // Error
        Result := Ord(FReceivedData[7]);
    end;
  end;
end;

function TWMNVision.GetLevelConfigration(ALevel: Byte; var ALevelConfiguration: TLevelConfiguration): Integer;                    // 0X59
var
  Buffer: AnsiString;
begin
  Result := D_FALSE;
  ZeroMemory(@ALevelConfiguration, SizeOf(TLevelConfiguration));

  Buffer := '';
  Result := TransmitCommand(ALevel, $59, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    if Length(FReceivedData) < 6 then exit;

    case Ord(FReceivedData[6]) of
      $D9:  // Level Configuration
        begin
          with ALevelConfiguration do
          begin
            Level                       := Ord(FReceivedData[4]);
            SignalType                  := Ord(FReceivedData[7]);
            SourceStart                 := PAnsiCharToWordR(@FReceivedData[8]);
            SourceEnd                   := PAnsiCharToWordR(@FReceivedData[10]);
            SourceControllerOffset      := PAnsiCharToWordR(@FReceivedData[12]);
            SourceNull                  := PAnsiCharToWordR(@FReceivedData[14]);
            DestinationStart            := PAnsiCharToWordR(@FReceivedData[16]);
            DestinationEnd              := PAnsiCharToWordR(@FReceivedData[18]);
            DestinationControllerOffset := PAnsiCharToWordR(@FReceivedData[20]);
          end;
        end;
      $80:  // Error
        Result := Ord(FReceivedData[7]);
    end;
  end;
end;

end.
