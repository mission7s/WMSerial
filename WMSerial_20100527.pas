unit WMSerial;

interface

uses
  Forms, Windows, Messages, SysUtils, Classes, Registry, Dialogs, SyncObjs, WinSock;

const
  READ_TIMEOUT            = 1000;

  DCB_Binary              = $00000001;
  DCB_ParityCheck         = $00000002;
  DCB_OutxCtsFlow         = $00000004;
  DCB_OutxDsrFlow         = $00000008;
  DCB_DtrControlMask      = $00000030;
  DCB_DtrControlDisable   = $00000000;
  DCB_DtrControlEnable    = $00000010;
  DCB_DtrControlHandshake = $00000020;
  DCB_DsrSensivity        = $00000040;
  DCB_TXContinueOnXoff    = $00000080;
  DCB_OutX                = $00000100;
  DCB_InX                 = $00000200;
  DCB_ErrorChar           = $00000400;
  DCB_NullStrip           = $00000800;
  DCB_RtsControlMask      = $00003000;
  DCB_RtsControlDisable   = $00000000;
  DCB_RtsControlEnable    = $00001000;
  DCB_RtsControlHandshake = $00002000;
  DCB_RtsControlToggle    = $00003000;
  DCB_AbortOnError        = $00004000;
  DCB_Reserveds           = $FFFF8000;

  MAX_RETRY               = 3;

  D_OK                    = 0;
  D_FALSE                 = 1;

  E_NAK_UNDEFINED         = $01;
  E_NAK_SYNTAX            = $02;
  E_NAK_CHECKSUM          = $04;
  E_NAK_PARITY            = $10;
  E_NAK_OVERRUN           = $20;
  E_NAK_FRAMING           = $40;
  E_NAK_TIMEOUT           = $80;
  E_NAK_IGNORED           = $8F;

  E_TIMEOUT               = $F0;

  INIT_TIMECODE = '00:00:00:00';
  IDLE_TIMECODE = '--:--:--:--';

type
  TWMSerial = class;

  // COM Port Baud Rates
  TComPortBaudRate = (br2400, br4800, br9600, br14400, br19200,
                      br38400, br56000, br57600, br115200);

  // COM Port Data Bits
  TComPortDataBits = (db5Bits, db6Bits, db7BITS, db8BITS);

  // COM Port Stop Bits
  TComPortStopBits = (sb1Bits, sb1HalfBits, sb2Bits );

  // COM Port Parity
  TComPortParity = (ptNone, ptOdd, ptEven, ptMark, ptSpace);

  // COM Port Hardware Handshaking
  TComPortHwHandshaking = (hhNone, hhRtsCts);

  // COM Port Software Handshaing
  TComPortSwHandshaking = (shNone, shXOnXOff);

  TTypeConvWord = packed record
     case vType: Word of
        0:(vtWord: Word);
        1:(c2, c1: Char);
  end;

  TTypeConvInt64 = record
     case vType: Int64 of
        0:(c8, c7, c6, c5, c4, c3, c2, c1: Char);
        1:(vtInt64: Int64);
  end;

  TTypeConvDouble = record
     case vType: Int64 of
        0:(c8, c7, c6, c5, c4, c3, c2, c1: Char);
        1:(vtDouble: Double);
  end;

  TTypeConvInt = record
     case vType: Integer of
        0:(vtSingle: single);
        1:(c4, c3, c2, c1: Char);
        2:(vtInteger: Integer);
        3:(vtDWord: DWord);
  end;

  TTypeConvSmallInt = record
    case vType: SmallInt of
      0:(vtSmallInt: SmallInt);
      1:(c2, c1: Char);
      2:(vtWord: Word);
  end;

  TTypeConvSingle = record
  	case vType: Integer of
	    0:(c4, c3, c2, c1: Char);
     	1:(vtSingle: Single);
  end;

  TAsyncThread = class(TThread)
  private
     FWMSerial: TWMSerial;
     FEventMask: Cardinal;
     FRxCount: Cardinal;
     FTxEmpty: Boolean;
     procedure PortEvent;
  public
     ASyncComHandle: THandle;
     CloseEvent: THandle;
     procedure Execute; override;
  end;

  TLogKind = (lkSend, lkReceive, lkTest);

  TWMSerial = class(TComponent)
  private
    FCriticalSection: TCriticalSection;
  protected
    FComPortHandle: THANDLE;                      // COM Port Device Handle
    FComPort: Integer;
    FComPortBaudRate: TComPortBaudRate;           // COM Port speed (brXXXX)
    FComPortDataBits: TComPortDataBits;           // Data bits size (5..8)
    FComPortStopBits: TComPortStopBits;           // How many stop bits to use (1, 1.5, 2)
    FComPortParity: TComPortParity;               // Type of parity to use (none, odd, even, mark, space)
    FComPortHwHandshaking: TComPortHwHandshaking; // Type of hw handshaking to use
    FComPortSwHandshaking: TComPortSwHandshaking; // Type of sw handshaking to use
    FComPortInBufSize: Word;                      // Size of the input buffer
    FComPortOutBufSize: Word;                     // Size of the output buffer
    FEnableDTROnOpen: Boolean;                    // enable/disable DTR line on connect
    FOutputTimeout: Word;                         // output timeout - milliseconds
    FNotifyWnd: HWND;                             // This is used for the timer
    FComPortNames: TStringList;
//    FSyncMode: Boolean;
    FAsyncThread: TAsyncThread;
    FOnDataEvent: TNotifyEvent;
    FTimeOut: Integer;
//    FDropFrame: Boolean;                          // True : dropframe , False : Non Drop Frame
    FSyncMsgEvent: THandle;
    FErrorString: String;
    FLastResult: Integer;
    FReceivedData: String;
    FReceivedBuffer: String;
    FLogFolder: String;
    FLogWrite: Boolean;

    function GetRxCount: Cardinal;
    function GetTxEmpty: Boolean;
    function WriteLog(LogKind: TLogKind; Buffer: Pointer; DataSize: Integer): Integer;
    function WaitForResult(Count: Integer; Handles: array of THandle; WaitAll: Boolean; MillSecond, WakeMask: DWORD): DWORD;

    procedure SetComPort(Value: Integer);
    procedure SetComPortBaudRate(Value: TComPortBaudRate);
    procedure SetComPortDataBits(Value: TComPortDataBits);
    procedure SetComPortStopBits(Value: TComPortStopBits);
    procedure SetComPortParity(Value: TComPortParity);
    procedure SetComPortHwHandshaking(Value: TComPortHwHandshaking);
    procedure SetComPortSwHandshaking(Value: TComPortSwHandshaking);
    procedure SetComPortInBufSize(Value: Word);
    procedure SetComPortOutBufSize(Value: Word);
    procedure SetTimeOut(const Value: Integer);
//    procedure SetSyncMode(Value: Boolean);
//    procedure SetDropFrame(const Value: Boolean);
    procedure ApplyComPortSettings;
    procedure DataEvent; virtual;
  public
    LastErrMsg: String;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    function Connect: Boolean;
    function Connected: Boolean;
    function Disconnect: Boolean;

    procedure FlushBuffers(InBuf, OutBuf: Boolean);
    function OutFreeSpace: Word;

    procedure ToggleDTR(OnOff: Boolean);
    procedure ToggleRTS(OnOff: Boolean);

    function SendData(Buffer: Pointer; DataSize: Integer): Integer;
    function ReadData(Buffer: Pointer; DataSize: Integer): Integer;
    function SendString(S: String): Integer;
    function ReadString(var S: String; DataSize: Integer): Integer;

    { Send & Read Function }
    function SendReceiveData(Command: String; Len: Integer): Integer; virtual;
    function ReceiveData: Integer; virtual; abstract;
    function Receive(Buffer: Pointer; DataSize: Integer): Integer;

    { RxCount <= Reading Count }
    property RxCount: Cardinal read GetRxCount;
    property LastResult: Integer read FLastResult write FLastResult;
    property ReceivedBuffer: String read FReceivedBuffer;
    property ReceivedData: String read FReceivedData write FReceivedData;
    property SyncMsgEvent: THandle read FSyncMsgEvent;

    property TxEmpty: Boolean read GetTxEmpty;
  published
    // Which COM Port to use
    property ComPort: Integer read FComPort write SetComPort default 0;
    // COM Port speed (bauds)
    property ComPortBaudRate: TComPortBaudRate read FComPortBaudRate write SetComPortBaudRate default br38400;
    // Data bits to used (5..8, for the 8250 the use of 5 data bits with 2 stop bits is an invalid combination,
    // as is 6, 7, or 8 data bits with 1.5 stop bits)
    property ComPortDataBits: TComPortDataBits read FComPortDataBits write SetComPortDataBits default db8Bits;
    // Stop bits to use (1, 1.5, 2)
    property ComPortStopBits: TComPortStopBits read FComPortStopBits write SetComPortStopBits default sb1Bits;
    // Parity Type to use (none,odd,even,mark,space)
    property ComPortParity: TComPortParity read FComPortParity write SetComPortParity default ptNONE;
    // Hardware Handshaking Type to use:
    // hhNone          no handshaking
    // hhCtsRts        both cdCTS and cdRTS apply (** this is the more common method**)
    property ComPortHwHandshaking: TComPortHwHandshaking read FComPortHwHandshaking write SetComPortHwHandshaking default hhNone;
    // Software Handshaking Type to use:
    // shNone          no handshaking
    // shXOnXOff       XOn/XOff handshaking
    property ComPortSwHandshaking: TComPortSwHandshaking read FComPortSwHandshaking write SetComPortSwHandshaking default shNone;
    // Input Buffer size
    property ComPortInBufSize: Word read FComPortInBufSize write SetComPortInBufSize default 2048;
    // Output Buffer size
    property ComPortOutBufSize: Word read FComPortOutBufSize write SetComPortOutBufSize default 2048;
    // v1.02: Set to True to enable DTR line on connect and to leave it on until disconnect.
    //        Set to False to disable DTR line on connect.
    property EnableDTROnOpen: Boolean read FEnableDTROnOpen write FEnableDTROnOpen default True;
    // v1.02: Output timeout (milliseconds)
    property OutputTimeout: Word read FOutputTimeOut write FOutputTimeout default 4000;
    // Event to raise when there is data available (input buffer has data)
//    property SyncMode: Boolean read FSyncMode write SetSyncMode default True;
    property OnDataEvent: TNotifyEvent read FOnDataEvent write FOnDataEvent;
    property TimeOut: Integer read FTimeOut write SetTimeOut default 1000;
//    property DropFrame: Boolean read FDropFrame write SetDropFrame default True;
    property ErrorString: String read FErrorString;
    property LogFolder: String read FLogFolder write FLogFolder;
    property LogWrite: Boolean read FLogWrite write FLogWrite;
end;

{ Conversion Functions }
function PCharToWord(Value: PChar): Word;
function PCharToWordR(Value: PChar): Word;
function PCharToSmallInt(Value: PChar): SmallInt;
function PCharToSmallIntR(Value: PChar): SmallInt;
function PCharToInt(Value: PChar): Integer;
function PCharToInt2(Value: PChar): Integer;
function PCharToInt3(Value: PChar): Integer;
function PCharToIntR(Value: PChar): Integer;
function PCharToIntR2(Value: PChar): Integer;
function PCharToIntR3(Value: PChar): Integer;
function PCharToInt64(Value: PChar): Int64;
function PCharToSingle(Value: PChar): Single;
function PCharToDouble(Value: PChar): double;
function PCharToHexCode(Value: PChar; DataSize: Integer): String;
function PCharToString(Value: PChar): String;
function WordToPChar(Value: Word): String;
function WordToPCharR(Value: Word): String;
function WordToPCharWithCRC(Value: SmallInt; var Crc: Integer): String;
function DWordToPChar(Value: DWord): String;
function DWordToPCharR(Value: DWord): String;
function DWordToPCharWithCrc(Value: DWord; var Crc: Integer): String;
function SmallIntToPChar(Value: SmallInt): String;
function SmallIntToPCharR(Value: SmallInt): String;
function IntToPChar(Value: Integer): String;
function IntToPChar2(Value: Integer): String;
function IntToPChar3(Value: Integer): String;
function IntToPCharR(Value: Integer): String;
function IntToPCharR2(Value: Integer): String;
function IntToPCharR3(Value: Integer): String;
function Int64ToPChar(Value: Int64): String;
function SingleToPChar(Value: Single): String;
function DoubleToPChar(Value: Double): String;
function IntToBCD(Value: Integer): Integer;
function BCDToInt(Value: Integer): Integer;

function EncodeTimeCode(const Hour, Minute, Second, Frame: Integer; Extended: Boolean = False): String;
procedure DecodeTimeCode(ATimeCode: String; out Hour, Minute, Second, Frame: Integer);
function FrameToTimeCode(Frame: Integer; DropFrame: Boolean): String;
function TimeCodeToFrame(TC: String; DropFrame: Boolean): Integer;
function GetTimeCodeDuration(TC1, TC2: String; DropFrame: Boolean): String;
function GetPlusTimeCode(TC1, TC2: String; DropFrame: Boolean): String;
function GetMinusTimeCode(TC1, TC2: String; DropFrame: Boolean): String;
function IsValidTimeCode(TC: String; DropFrame: Boolean): Boolean;

implementation

function ValidateComPort(ComPort: PChar): Boolean;
var
  PortHandle: THandle;
begin
  // COM포트가 사용가능한지 알아낸다.

  Result := False;
  PortHandle := CreateFile(ComPort, GENERIC_READ or GENERIC_WRITE, 0, nil,
      OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0);
  if (PortHandle <> INVALID_HANDLE_VALUE) then
  begin
    Result := True;
    CloseHandle(PortHandle);
  end;
end;

procedure GetComPortNames(List: TStrings; OnlyAvail: Boolean = False);
var
  RegFile: TRegistry;
  DeviceList: TStrings;
  DeviceCount: Integer;
  CanAddPort: Boolean;
  CurrentPort: string;
begin
  // 현재 인스톨된 COM포트 목록을 구한다.

  if Assigned(List) then
  begin
    RegFile := TRegistry.Create;
    try
      RegFile.RootKey := HKEY_LOCAL_MACHINE;
      RegFile.OpenKeyReadOnly('hardware\devicemap\serialcomm');
      DeviceList := TStringList.Create;
      try
          RegFile.GetValueNames(DeviceList);
          List.Clear;
          for DeviceCount := 0 to DeviceList.Count - 1 do
          begin
              CurrentPort := RegFile.ReadString(DeviceList.Strings[DeviceCount]);
              if OnlyAvail then
                  CanAddPort := ValidateComPort(PChar(CurrentPort))
              else
                  CanAddPort := True;
              if CanAddPort then
                  List.Add(CurrentPort);
          end;
      finally
          DeviceList.Free;
      end;
      RegFile.CloseKey;
    finally
      RegFile.Free;
    end;
  end;
end;

{ Conversion Functions }

function PCharToWord(Value: PChar): Word;
var
  vtType: TTypeConvWord;
begin
  vtType.C2 := Value[0];
  vtType.C1 := Value[1];
  Result := vtType.vtWord;
end;

function PCharToWordR(Value: PChar): Word;
var
  vtType : TTypeConvWord;
begin
  vtType.C1 := Value[0];
  vtType.C2 := Value[1];
  Result := vtType.vtWord;
end;

function PCharToSmallInt(Value: PChar): SmallInt;
var
  vtType: TTypeConvSmallInt;
begin
  vtType.C2 := Value[0];
  vtType.C1 := Value[1];
  Result := vtType.vtSmallInt;
end;

function PCharToSmallIntR(Value: PChar): SmallInt;
var
  vtType: TTypeConvSmallInt;
begin
  vtType.C1 := Value[0];
  vtType.C2 := Value[1];
  Result := vtType.vtSmallInt;
end;

function PCharToInt(Value: PChar): Integer;
var
  vtType: TTypeConvInt;
begin
  vtType.C4 := Value[0];
  vtType.C3 := Value[1];
  vtType.C2 := Value[2];
  vtType.C1 := Value[3];
  Result := vtType.vtInteger;
end;

function PCharToInt2(Value: PChar): Integer;
var
  vtType: TTypeConvInt;
begin
  vtType.C4 := Value[0];
  vtType.C3 := Value[1];
  Result := vtType.vtInteger;
end;

function PCharToInt3(Value: PChar): Integer;
var
  vtType: TTypeConvInt;
begin
  vtType.C4 := Value[0];
  vtType.C3 := Value[1];
  vtType.C2 := Value[2];
  Result := vtType.vtInteger;
end;

function PCharToIntR(Value: PChar): Integer;
var
  vtType: TTypeConvInt;
begin
  vtType.C1 := Value[0];
  vtType.C2 := Value[1];
  vtType.C3 := Value[2];
  vtType.C4 := Value[3];
  Result := vtType.vtInteger;
end;

function PCharToIntR2(Value: PChar): Integer;
var
  vtType: TTypeConvInt;
begin
  vtType.C3 := Value[0];
  vtType.C4 := Value[1];
  Result := vtType.vtInteger;
end;

function PCharToIntR3(Value: PChar): Integer;
var
  vtType: TTypeConvInt;
begin
  vtType.C2 := Value[0];
  vtType.C3 := Value[1];
  vtType.C4 := Value[2];
  Result := vtType.vtInteger;
end;

function PCharToInt64(Value: PChar): Int64;
var
  vtType: TTypeConvInt64;
begin
  vtType.C8 := Value[0];
  vtType.C7 := Value[1];
  vtType.C6 := Value[2];
  vtType.C5 := Value[3];
  vtType.C4 := Value[4];
  vtType.C3 := Value[5];
  vtType.C2 := Value[6];
  vtType.C1 := Value[7];
  Result := vtType.vtInt64;
end;

function PCharToSingle(Value: PChar): Single;
var
	vtType: TTypeConvSingle;
begin
	vtType.c4 := Value[0];
	vtType.c3 := Value[1];
  vtType.c2 := Value[2];
  vtType.c1 := Value[3];

  Result := vtType.vtSingle;
end;

function PCharToDouble(Value: PChar): Double;
var
  vtType: TTypeConvDouble;
begin
  vtType.C8 := Value[0];
  vtType.C7 := Value[1];
  vtType.C6 := Value[2];
  vtType.C5 := Value[3];
  vtType.C4 := Value[4];
  vtType.C3 := Value[5];
  vtType.C2 := Value[6];
  vtType.C1 := Value[7];
  Result := vtType.vtDouble;
end;

function PCharToHexCode(Value: PChar; DataSize: Integer): String;
var
  I: Integer;
begin
  for I := 0 to DataSize - 1 do
  begin
    Result := Result + Format('0X%0.2x ', [Ord(Value[I])]);
  end;
end;

function PCharToString(Value: PChar): String;
begin
  SetLength(Result, StrLen(Value) + 1);
  CopyMemory(PChar(Result), Value, StrLen(Value) + 1);
end;

function WordToPChar(Value: Word): String;
var
  vtType: TTypeConvWord;
begin
  vtType.vtWord := Value;
  Result := vtType.c2 + vtType.c1;
end;

function WordToPCharR(Value: Word): String;
var
  vtType: TTypeConvWord;
begin
  vtType.vtWord := Value;
  Result := vtType.c1 + vtType.c2;
end;

function WordToPCharWithCRC(Value: SmallInt; var Crc: Integer): String;
var
  vtType: TTypeConvWord;
begin
  vtType.vtWord := Value;
  Crc := Crc + Ord(vtType.C2) + Ord(VtType.C1);
  Result := vtType.c2 + vtType.c1;
end;

function DWordToPChar(Value: DWord): String;
var
  vtType: TTypeConvInt;
begin
  vtType.vtDWord := Value;
  Result := vtType.c4 + vtType.c3 + vtType.c2 + vtType.c1;
end;

function DWordToPCharR(Value: DWord): String;
var
  vtType: TTypeConvInt;
begin
  vtType.vtDWord := Value;
  Result := vtType.c1 + vtType.c2 + vtType.c3 + vtType.c4;
end;

function DWordToPCharWithCrc(Value: DWord; var Crc: Integer): String;
var
  vtType: TTypeConvInt;
begin
  vtType.vtDWord := Value;
  Result := vtType.c4 + vtType.c3 + vtType.c2 + vtType.c1;
  Crc := Ord(vtType.c4) + Ord(vtType.c3) + Ord(vtType.c2) + Ord(vtType.c1);
end;

function SmallIntToPChar(Value: SmallInt): String;
var
  vtType: TTypeConvSmallInt;
begin
  vtType.vtSmallInt := Value;
  Result := vtType.c2 + vtType.c1;
end;

function SmallIntToPCharR(Value: SmallInt): String;
var
  vtType: TTypeConvSmallInt;
begin
  vtType.vtSmallInt := Value;
  Result := vtType.c1 + vtType.c2;
end;

function IntToPChar(Value: Integer): String;
var
  vtType: TTypeConvInt;
begin
  vtType.vtInteger := Value;
  Result := vtType.c4 + vtType.c3 + vtType.c2 + vtType.c1;
end;

function IntToPChar2(Value: Integer): String;
var
  vtType: TTypeConvInt;
begin
  vtType.vtInteger := Value;
  Result := vtType.c4 + vtType.c3;
end;

function IntToPChar3(Value: Integer): String;
var
  vtType: TTypeConvInt;
begin
  vtType.vtInteger := Value;
  Result := vtType.c4 + vtType.c3 + vtType.c2;
end;

function IntToPCharR(Value: Integer): String;
var
  vtType: TTypeConvInt;
begin
  vtType.vtInteger := Value;
  Result := vtType.c1 + vtType.c2 + vtType.c3 + vtType.c4;
end;

function IntToPCharR2(Value: Integer): String;
var
  vtType: TTypeConvInt;
begin
  vtType.vtInteger := Value;
  Result := vtType.c3 + vtType.c4;
end;

function IntToPCharR3(Value: Integer): String;
var
  vtType: TTypeConvInt;
begin
  vtType.vtInteger := Value;
  Result := vtType.c2 + vtType.c3 + vtType.c4;
end;

function Int64ToPChar(Value: Int64): String;
var
	vtType: TTypeConvInt64;
begin
	vtType.vtInt64 := Value;
  Result := vtType.c8 + vtType.c7 + vtType.c6 + vtType.c5 +
   			    vtType.c4 + vtType.c3 + vtType.c2 + vtType.c1;
end;

function SingleToPChar(Value: Single): String;
var
	vtType: TTypeConvSingle;
begin
	vtType.vtSingle := Value;
  Result := vtType.c4 + vtType.c3 + vtType.c2 + vtType.c1;
end;

function DoubleToPChar(Value: Double): String;
var
	vtType: TTypeConvDouble;
begin
	vtType.vtDouble := Value;
  Result := vtType.c8 + vtType.c7 + vtType.c6 + vtType.c5 +
   			    vtType.c4 + vtType.c3 + vtType.c2 + vtType.c1;
end;

function IntToBCD(Value: Integer): Integer;
begin
  Result := Value + 6 * (Value div 10);
end;

function BCDToInt(Value: Integer): Integer;
begin
  Result := Value - 6 * (Value div 16);
end;

function EncodeTimeCode(const Hour, Minute, Second, Frame: Integer; Extended: Boolean = False): String;
begin
  if Extended then
    Result := Format('%.d:%.2d:%.2d:%.2d', [Hour, Minute, Second, Frame])
  else
    Result := Format('%.2d:%.2d:%.2d:%.2d', [Hour, Minute, Second, Frame]);
end;

procedure DecodeTimeCode(ATimeCode: String; out Hour, Minute, Second, Frame: Integer);
begin
  Hour   := 0;
  Minute := 0;
  Second := 0;
  Frame  := 0;
  if Length(ATimeCode) < 11 then exit;

  if (ATimeCode[1] in ['0'..'9']) and (ATimeCode[2] in ['0'..'9']) then
    Hour   := StrToInt(Copy(ATimeCode, 1, 2));
  if (ATimeCode[4] in ['0'..'5']) and (ATimeCode[5] in ['0'..'9']) then
    Minute := StrToInt(Copy(ATimeCode, 4, 2));
  if (ATimeCode[7] in ['0'..'5']) and (ATimeCode[8] in ['0'..'9']) then
    Second := StrToInt(Copy(ATimeCode, 7, 2));
  if (ATimeCode[10] in ['0'..'5']) and (ATimeCode[11] in ['0'..'9']) then
    Frame  := StrToInt(Copy(ATimeCode, 10, 2));

{  try
    Hour   := StrToInt(Copy(TimeCode, 1, 2));
    Minute := StrToInt(Copy(TimeCode, 4, 2));
    Second := StrToInt(Copy(TimeCode, 7, 2));
  except
    Hour   := 0;
    Minute := 0;
    Second := 0;
    Frame  := 0;
  end; }
end;

function FrameToTimeCode(Frame: Integer; DropFrame: Boolean): String;
const
  INIT_TIMECODE = '00:00:00:00';
var
  HH, MI, SS, FF: Cardinal;
  F: Cardinal;
begin
  F := Frame;
{  if DropFrame then
  begin
    HH := F div Round(3600 * 29.97);
    F  := F mod Round(3600 * 29.97);
    MI := F div Round(60 * 29.97);
    F  := F mod Round(60 * 29.97);
    SS := F div Round(29.97);
    F  := F mod Round(29.97);
    FF := F;
  end
  else
  begin
    HH := F div 108000;
    F  := F mod 108000;
    MI := F div 1800;
    F  := F mod 1800;
    SS := F div 30;
    F  := F mod 30;
    FF := F;
  end;
}

  if F <= 0 then
  begin
    Result := INIT_TIMECODE;
    exit;
  end;

  if F > 0 then F := F - 1;
  if DropFrame then
  begin
    HH := (F div 107892);
    F  := (F mod 107892);
    MI := (F div 1800);
    F  := (F mod 1800) + (((MI - (MI div 10)) * 2));
    if (F >= 1800) then
    begin
      Inc(MI);
      Dec(F, 1800);
      if MI > 60 then
      begin
        Inc(HH);
        Dec(MI, 60);
      end;

      if ((MI mod 10) <> 0) then F := F + 2;
    end;
  end
  else
  begin
    HH := (F div 108000);
    F  := (F mod 108000);
    MI := (F div 1800);
    F  := (F mod 1800);
  end;
  SS := (F div 30);
  F  := (F mod 30);
  FF := (F);

  Result := Format('%.2d:%.2d:%.2d:%.2d', [HH, MI, SS, FF]);

  exit;


  HH := (F div 108000);
  F  := (F mod 108000);
  MI := (F div 1800);
  if DropFrame then
  begin
    F  := (F mod 1800) + (((MI - (MI div 10)) * 2));
    if F >= 1800 then
    begin
      Inc(MI);
      F := (F mod 1800);
      if MI > 60 then
      begin
        Inc(HH);
        Dec(MI, 60);
      end;
    end;
  end
  else F := (F mod 1800);
  SS := (F div 30);
  F  := (F mod 30);
  FF := (F);

  Result := Format('%.2d:%.2d:%.2d:%.2d', [HH, MI, SS, FF]);
end;

function TimeCodeToFrame(TC: String; DropFrame: Boolean): Integer;
var
  HH, MI, SS, FF: Cardinal;
begin
  try
    HH := StrToInt(Copy(TC, 1, 2));
    MI := StrToInt(Copy(TC, 4, 2));
    SS := StrToInt(Copy(TC, 7, 2));
    FF := StrToInt(Copy(TC, 10, 2));

//    Result := Round(HH * (3600 * 29.97) + MI * (60 * 29.97) + SS * 29.97 + FF);

//    if DropFrame then Result := (HH * 107892) + ((MI * 1800) - ((MI - (MI div 10)) * 2)) + (SS * 30) + FF + 1
    if DropFrame then
    begin
//      if ((MI mod 10) <> 0) and (FF <= 1) then FF := 1;
//      Result := (HH * 108000) + ((MI * 1800) - ((MI - (MI div 10)) * 2)) + (SS * 30) + FF + 1;
      Result := (HH * 107892) + ((MI * 1800) - ((MI - (MI div 10)) * 2)) + (SS * 30) + FF + 1;
    end
    else Result := (HH * 108000) + (MI * 1800) + (SS * 30) + FF + 1;
  except
    Result := 0;
  end;
end;

function GetTimeCodeDuration(TC1, TC2: String; DropFrame: Boolean): String;
var
  TTC: String;
{  Hour1, Minute1, Second1, Frame1: Integer;
  Hour2, Minute2, Second2, Frame2: Integer;
}
  F, Frame1, Frame2: Integer;
begin
  if TC1 > TC2 then
  begin
    TTC := TC1;
    TC1 := TC2;
    TC2 := TTC;
  end;

{  DecodeTimeCode(TC1, Hour1, Minute1, Second1, Frame1);
  DecodeTimeCode(TC2, Hour2, Minute2, Second2, Frame2);

  Frame1  := Frame2 - Frame1;
  Second1 := Second2 - Second1;
  Minute1 := Minute2 - Minute1;
  Hour1   := Hour2 - Hour1;

  if Frame1 < 0 then
  begin
    Dec(Second1);
    Inc(Frame1, 30);
  end;

  if Second1 < 0 then
  begin
    Dec(Minute1);
    Inc(Second1, 60);
  end;

  if Minute1 < 0 then
  begin
    Dec(Hour1);
    Inc(Minute1, 60);
  end;

//  if (DropFrame) and (Frame1 = 0) and (Second1 = 0) and ((Minute1 mod 10) <> 0) then Frame1 := 2;
  if (DropFrame) and (Frame1 = 0) and (Second1 = 0) and ((Minute1 mod 10) <> 0) then
  begin
    Dec(Frame1, 2);
    if Frame1 < 0 then
    begin
      Dec(Second1);
      Inc(Frame1, 30);
    end;
  end;

  Result := Format('%.2d:%.2d:%.2d:%.2d', [Hour1, Minute1, Second1, Frame1]); }

  Frame1 := TimeCodeToFrame(TC1, DropFrame);
  Frame2 := TimeCodeToFrame(TC2, DropFrame);
  F := Frame2 - Frame1 + 1;
  if F < 0 then F := Abs(F);
  Result := FrameToTimeCode(F, DropFrame);
end;

function GetPlusTimeCode(TC1, TC2: String; DropFrame: Boolean): String;
var
{  Hour1, Minute1, Second1, Frame1: Integer;
  Hour2, Minute2, Second2, Frame2: Integer;
}
  F, Frame1, Frame2: Integer;
begin
{  DecodeTimeCode(TC1, Hour1, Minute1, Second1, Frame1);
  DecodeTimeCode(TC2, Hour2, Minute2, Second2, Frame2);

  Hour1   := Hour1 + Hour2;
  Minute1 := Minute1 + Minute2;
  Second1 := Second1 + Second2;
  Frame1  := Frame1 + Frame2;

  if Frame1 >= 30 then
  begin
    Inc(Second1);
    Dec(Frame1, 30);
  end;

  if Second1 >= 60 then
  begin
    Inc(Minute1);
    Dec(Second1, 60);
  end;

  if Minute1 >= 60 then
  begin
    Inc(Hour1);
    Dec(Minute1, 60);
  end;

//  if (DropFrame) and (Frame1 = 0) and (Second1 = 0) and ((Minute1 mod 10) <> 0) then Frame1 := 2;
  if (DropFrame) and (Second1 = 0) and ((Minute1 mod 10) <> 0) then
  begin
    Inc(Frame1, 2);
    if Frame1 >= 30 then
    begin
      Inc(Second1);
      Dec(Frame1, 30);
    end;
  end;

  Result := Format('%.2d:%.2d:%.2d:%.2d', [Hour1, Minute1, Second1, Frame1]); }

  Frame1 := TimeCodeToFrame(TC1, DropFrame);
  Frame2 := TimeCodeToFrame(TC2, DropFrame);

  F := Frame1 + Frame2 - 1;
  if F < 0 then F := 0;
  Result := FrameToTimeCode(F, DropFrame);
end;

function GetMinusTimeCode(TC1, TC2: String; DropFrame: Boolean): String;
var
{  Hour1, Minute1, Second1, Frame1: Integer;
  Hour2, Minute2, Second2, Frame2: Integer;
}
  F, Frame1, Frame2: Integer;
begin
{  DecodeTimeCode(TC1, Hour1, Minute1, Second1, Frame1);
  DecodeTimeCode(TC2, Hour2, Minute2, Second2, Frame2);

  Hour1   := Hour1 - Hour2;
  Minute1 := Minute1 - Minute2;
  Second1 := Second1 - Second2;
  Frame1  := Frame1 - Frame2;

  if Frame1 < 0 then
  begin
    Dec(Second1);
    Inc(Frame1, 30);
  end;

  if Second1 < 0 then
  begin
    Dec(Minute1);
    Inc(Second1, 60);
  end;

  if Minute1 < 0 then
  begin
    Dec(Hour1);
    Inc(Minute1, 60);
  end;

//  if (DropFrame) and (Frame1 = 0) and (Second1 = 0) and ((Minute1 mod 10) <> 0) then Frame1 := 2;
  if (DropFrame) and (Frame1 = 0) and (Second1 = 0) and ((Minute1 mod 10) <> 0) then 
  begin
    Dec(Frame1, 2);
    if Frame1 < 0 then
    begin
      Dec(Second1);
      Inc(Frame1, 30);
    end;
  end;

  Result := Format('%.2d:%.2d:%.2d:%.2d', [Hour1, Minute1, Second1, Frame1]); }

  Frame1 := TimeCodeToFrame(TC1, DropFrame);
  Frame2 := TimeCodeToFrame(TC2, DropFrame);

  F := Frame1 - Frame2 + 1;
  if F < 0 then F := 0;
  Result := FrameToTimeCode(F, DropFrame)
end;

function IsValidTimeCode(TC: String; DropFrame: Boolean): Boolean;
var
  Hour, Minute, Second, Frame: Integer;
begin
  Result := True;
  try
    Hour   := StrToInt(Copy(TC, 1, 2));
    Minute := StrToInt(Copy(TC, 4, 2));
    Second := StrToInt(Copy(TC, 7, 2));
    Frame  := StrToInt(Copy(TC, 10, 2));
  except
    Result := False;
    exit;
  end;

  if (Hour < 0) or (Minute < 0) or (Second < 0) or (Frame < 0) then
  begin
    Result := False;
    exit;
  end;

  if (Minute >= 60) or (Second >= 60) or (Frame >= 30) then
  begin
    Result := False;
    exit;
  end;

  if (DropFrame) and (((Minute mod 10) <> 0) and (Second = 0) and (Frame in [0..1])) then
  begin
    Result := False;
    exit;
  end;
end;

{ TWMSerial }

constructor TWMSerial.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FCriticalSection := TCriticalSection.Create;
  // Initialize to default Values
  FComPortNames := TStringList.Create;
  GetComPortNames(FComPortNames);

  FComPortHandle          := 0;       // Not connected
  FComPortBaudRate        := br38400; // 38400 bauds
  FComPortDataBits        := db8Bits; // 8 data bits
  FComPortStopBits        := sb1Bits; // 1 stop bit
  FComPortParity          := ptNone;  // no parity
  FComPortHwHandshaking   := hhNone;  // no hardware handshaking
  FComPortSwHandshaking   := shNone;  // no software handshaking
  FComPortInBufSize       := 2048;    // input buffer of 2048 bytes
  FComPortOutBufSize      := 2048;    // output buffer of 2048 bytes
  FOutputTimeout          := 4000;    // output timeout - 4000ms
  FEnableDTROnOpen        := False;   // DTR high on connect
//  FSyncMode               := True;
  FTimeOut                := 1000;
  FErrorString            := '';
//  FDropFrame              := True;

  FLastResult := D_OK;
  FReceivedData := '';
  FReceivedBuffer := '';
end;

destructor TWMSerial.Destroy;
begin
  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  if Connected then Disconnect;

  FComPortNames.Free;
  inherited Destroy;
end;

function TWMSerial.GetRxCount: Cardinal;
begin
  if FAsyncThread <> nil then Result := FAsyncThread.FRxCount
  else Result := 0;
end;

function TWMSerial.GetTxEmpty: Boolean;
begin
  if FAsyncThread <> nil then Result := FAsyncThread.FTxEmpty
  else Result := True;
end;

function TWMSerial.WriteLog(LogKind: TLogKind; Buffer: Pointer; DataSize: Integer): Integer;
var
  FilePath, FileName: String;
  FileStream: TFileStream;
  S: String;
//  F: TextFile;
begin
  FCriticalSection.Enter;
  try
  Result := -1;

  FilePath := FLogFolder + '\' + FormatDateTime('YYYY-MM', Date);
  FileName := FilePath + '\' + FormatDateTime('yyyymmdd', Date) + '.log';

  // 디렉토리 있는지 확인 없으면 생성
  if not DirectoryExists(FilePath) then ForceDirectories(FilePath);

  try
    if not FileExists(FileName) then
      FileStream := TFileStream.Create(FileName, fmCreate or fmShareDenyNone)
    else FileStream := TFileStream.Create(FileName, fmOpenWrite or fmShareDenyNone);
    try
      FileStream.Position := FileStream.Size;

      S := FormatDateTime('[hh:nn:ss:zzz]', Now);
      case LogKind of
        lkSend: S := S + ' [S] ';
        lkReceive: S := S + ' [R] ';
        else S := S + ' [T] ';
      end;

      S := S + PCharToHexCode(Buffer, DataSize) + #13#10;

      GetMem(Buffer, Length(S));
      try
        FillChar(Buffer^, Length(S), #0);
        Move(S[1], Buffer^, Length(S));
        FileStream.Write(Buffer^, Length(S));
      finally
        FreeMemory(Buffer);
      end;
    finally
      FileStream.Free;
    end;
  except
    MessageBeep(MB_ICONERROR);
    Application.MessageBox(PChar(Format('Cannot create log file %s', [FileName])), PChar(Application.Title), MB_OK or MB_ICONERROR);
  end;
  finally
  FCriticalSection.Leave;
  end;
{  FCriticalSection.Enter;
  // 디렉토리 있는지 확인 없으면 생성
  if not DirectoryExists(FilePath) then ForceDirectories(FilePath);

  S := FormatDateTime('[hh:nn:ss:zzz]', Now);
  case LogKind of
    lkSend: S := S + ' [S] ';
    lkReceive: S := S + ' [R] ';
    else S := S + ' [T] ';
  end;

  S := S + PCharToHexCode(Buffer, DataSize);
  try
    AssignFile(F, FileName);
    if FileExists(FileName) then Append(F)
    else Rewrite(F);
    Writeln(F, S);
  finally
    Closefile(F);
  end;
  FCriticalSection.Leave; }
end;

function TWMSerial.WaitForResult(Count: Integer; Handles: array of THandle; WaitAll: Boolean; MillSecond, WakeMask: DWORD): DWORD;
var
  M: DWORD;
  Msg: TMsg;
  R: Boolean;

  SystemTime: _SYSTEMTIME;
  CurrentMSec: Int64;
  StopMSec: Int64;
  A: THandle;
  I: Integer;
begin
  GetSystemTime(SystemTime);
  StopMSec := (SystemTime.wHour * 3600 + SystemTime.wMinute * 60 + SystemTime.wSecond) * 1000 +
              SystemTime.wMilliseconds + MillSecond;

  while True do
  begin
    GetSystemTime(SystemTime);
    CurrentMSec := (SystemTime.wHour * 3600 + SystemTime.wMinute * 60 + SystemTime.wSecond) * 1000 + SystemTime.wMilliseconds;
    if (StopMSec - CurrentMSec) < 0 then
    begin
      Result := WAIT_TIMEOUT;
      break;
    end;

    M := MsgWaitForMultipleObjects(Count, Handles, False, StopMSec - CurrentMSec, QS_PAINT);//WakeMask);
{M := MsgWaitForMultipleObjects(1, EventArray, False, StopMSec - CurrentMSec, QS_ALLINPUT or
QS_HOTKEY	or
QS_INPUT or
QS_KEY or
QS_MOUSE or
QS_MOUSEBUTTON or
QS_MOUSEMOVE or
QS_PAINT or
QS_POSTMESSAGE or
QS_SENDMESSAGE or
QS_TIMER); }
    if M = WAIT_TIMEOUT then
    begin
      Result := M;
      break
    end
    else if M = WAIT_OBJECT_0 then
    begin
      Result := WAIT_OBJECT_0;
      break;
    end
    else if M = WAIT_OBJECT_0 + Count then
    begin
{      while(PeekMessage(msg, 0, 0, 0, PM_REMOVE)) do
      begin
        DispatchMessage(msg);
      end; }
      R := GetMessage(Msg, 0, 0, 0);
      if (R) then
      begin
        TranslateMessage(Msg);
        DispatchMessage(Msg);
      end;
      Application.ProcessMessages; 
      Result := M;
    end;
  end;
end;

procedure TWMSerial.SetComPort(Value: Integer);
begin
  if Connected then exit;
  FComPort := Value;
end;

procedure TWMSerial.SetComPortBaudRate(Value: TComPortBaudRate);
begin
  FComPortBaudRate := Value;
  if Connected then ApplyComPortSettings;
end;

procedure TWMSerial.SetComPortDataBits(Value: TComPortDataBits);
begin
  FComPortDataBits := Value;
  if Connected then ApplyComPortSettings;
end;

procedure TWMSerial.SetComPortStopBits(Value: TComPortStopBits);
begin
  FComPortStopBits := Value;
  if Connected then ApplyComPortSettings;
end;

procedure TWMSerial.SetComPortParity(Value: TComPortParity);
begin
  FComPortParity := Value;
  if Connected then ApplyComPortSettings;
end;

procedure TWMSerial.SetComPortHwHandshaking(Value: TComPortHwHandshaking);
begin
  FComPortHwHandshaking := Value;
  if Connected then ApplyComPortSettings;
end;


procedure TWMSerial.SetComPortSwHandshaking(Value: TComPortSwHandshaking);
begin
  FComPortSwHandshaking := Value;
  if Connected then ApplyComPortSettings;
end;

procedure TWMSerial.SetComPortInBufSize(Value: Word);
begin
  if Connected then exit;
  FComPortInBufSize := Value;
end;

procedure TWMSerial.SetComPortOutBufSize(Value: Word);
begin
  if not Connected then exit;
  FComPortOutBufSize := Value;
end;

procedure TWMSerial.SetTimeOut(const Value: Integer);
begin
  FTimeOut := Value;
end;

{procedure TWMSerial.SetSyncMode(Value: Boolean);
begin
  FSyncMode := Value;
end; }

{procedure TWMSerial.SetDropFrame(const Value: Boolean);
begin
  FDropFrame := Value;
end;}

const
  // Win32 COM Port Baud Rates
  Win32BaudRates: array[br2400..br115200] of DWORD =
    (CBR_2400, CBR_4800, CBR_9600, CBR_14400, CBR_19200,
     CBR_38400, CBR_56000, CBR_57600, CBR_115200);

procedure TWMSerial.ApplyComPortSettings;
var
  DCB: TDCB;
begin
  if not Connected then exit;

  FillChar(DCB, SizeOf(DCB), 0 );

  DCB.DCBLength := SizeOf(DCB);                      // dcb structure size
  DCB.BaudRate  := Win32BaudRates[FComPortBaudRate]; // baud rate to use
  DCB.Flags     := DCB_Binary;
  if EnableDTROnOpen then DCB.Flags := DCB.Flags or DCB_DtrControlEnable;

  case FComPortHwHandshaking of // Type of hardware handshaking to use
    // No hardware handshaking
    hhNone: ;
    // Rts/Cts (request-to-send/clear-to-send) hardware handshaking
    hhRtsCts: DCB.Flags := DCB.Flags or DCB_OutxCtsFlow or DCB_RtsControlHandshake;
  end;

  case FComPortSwHandshaking of // Type of software handshaking to use
    // No software handshaking
    shNone: ;
    // XOn/XOff handshaking
    shXOnXOff: DCB.Flags := DCB.Flags or DCB_OutX or DCB_InX;
  end;

  DCB.ByteSize := Ord(FComPortDataBits) + 5;
  DCB.Parity   := Ord(FComPortParity);    // type of parity to use
  DCB.StopBits := Ord(FComPortStopbits);  // how many stop bits to use

  SetCommState(FComPortHandle, DCB);

  SetupComm(FComPortHandle, FComPortInBufSize, FComPortOutBufSize);

  { Flush buffers }
  FlushBuffers(True, True);
end;

function TWMSerial.Connect: Boolean;
var
  ComPortName: String;
  CommTimeouts: TCommTimeouts;
begin
  // Do nothing if already connected
  Result := Connected;
  if Result then exit;

  if FComPort = 0 then exit;

  ComPortName := 'COM' + IntToStr(FComPort);
  if Pos(ComPortName, FComPortNames.Text) <= 0 then exit;

  ComPortName := '\\.\'  + ComPortName;
  FComPortHandle := CreateFile(PChar(ComPortName),
                               GENERIC_READ or GENERIC_WRITE,
                               0, // Not shared
                               nil, // No security attributes
                               OPEN_EXISTING,
                               FILE_FLAG_OVERLAPPED or FILE_ATTRIBUTE_NORMAL,
                               0);

  if FComPortHandle = INVALID_HANDLE_VALUE then
  begin
  	FSyncMsgEvent  := 0;
    FComPortHandle := 0;
    exit;
  end
  else Result := True;

{  if FSyncMode then }FSyncMsgEvent := CreateEvent(nil, True, False, nil);

  ApplyComPortSettings;

  // Setup timeouts: we disable timeouts because we are polling the com port!
  // Specifies the maximum time, in milliseconds,
  // allowed to elapse between the arrival of two
  // characters on the communications line
  CommTimeouts.ReadIntervalTimeout := 1;
  // Specifies the multiplier, in milliseconds,
  // used to calculate the total time-out period
  // for read operations.
  CommTimeouts.ReadTotalTimeoutMultiplier := 0;
  // Specifies the constant, in milliseconds,
  // used to calculate the total time-out period
  // for read operations.
  CommTimeouts.ReadTotalTimeoutConstant := 1;
  // Specifies the multiplier, in milliseconds,
  // used to calculate the total time-out period
  // for write operations.
  CommTimeouts.WriteTotalTimeoutMultiplier := 0;
  // Specifies the constant, in milliseconds,
  // used to calculate the total time-out period
  // for write operations.
  CommTimeouts.WriteTotalTimeoutConstant := 0;
  
  SetCommTimeOuts(FComPortHandle, CommTimeouts);
  SetCommMask(FComPortHandle, EV_RXCHAR);

  // if FSyncmode is False, call event OnDataAvailbe
  FAsyncThread := TAsyncThread.Create(True);
  with FAsyncThread do
  begin
    ASyncComHandle := FComPortHandle;
    FWMSerial := Self;
    FreeOnTerminate := True;
    Resume;
  end;
end;

function TWMSerial.Disconnect: Boolean;
begin
  Result := False;
  if Connected then
  begin
    if Assigned(FAsyncThread) then SetEvent(FAsyncThread.CloseEvent);

//    if FSyncMode then
    begin
      if FSyncMsgEvent > 0 then
      begin
        try
	        CloseHandle(FSyncMsgEvent);
          FSyncMsgEvent := 0;
        except
          OutputDebugString(PAnsiChar('SyncMsgEvent Handle Close Fail' + IntToStr(FSyncMsgEvent)));
        end;
      end;
    end;
    FComPortHandle := 0;
    Result := True;
  end;
end;

function TWMSerial.Connected: Boolean;
begin
  Result := FComPortHandle > 0;
end;

procedure TWMSerial.FlushBuffers(InBuf, OutBuf: Boolean);
var
  Action: DWORD;
begin
  if not Connected then exit;

  Action := 0;
  if OutBuf then Action := Action or PURGE_TXABORT or PURGE_TXCLEAR;
  if InBuf then Action := Action or PURGE_RXABORT or PURGE_RXCLEAR;

  PurgeComm(FComPortHandle, Action);
end;

function TWMSerial.OutFreeSpace: Word;
var
  ComStat: TComStat;
  Errors: DWORD;
begin
  if not Connected then Result := 65535
  else
  begin
    ClearCommError(FComPortHandle, Errors, @ComStat);
    Result := FComPortOutBufSize - ComStat.cbOutQue;
  end;
end;

procedure TWMSerial.ToggleDTR(OnOff: Boolean);
const
  Funcs: array[Boolean] of Integer = (CLRDTR, SETDTR);
begin
  if Connected then
    EscapeCommFunction(FComPortHandle, Funcs[OnOff]);
end;

procedure TWMSerial.ToggleRTS(OnOff: Boolean);
const
  Funcs: array[Boolean] of Integer = (CLRRTS, SETRTS);
begin
  if Connected then
    EscapeCommFunction(FComPortHandle, Funcs[OnOff]);
end;

function TWMSerial.SendData(Buffer: Pointer; DataSize: Integer): Integer;
var
  Sent: DWORD;
  R: DWORD;
  Overlapped: TOverlapped;

  ComStat: TComStat;
  Errors: DWORD;
begin
  Result := -1;

  if not Connected then exit;

  FlushBuffers(True, True);
  ToggleDTR(True);
  ToggleRTS(True);
  FillChar(Overlapped, SizeOf(Overlapped), 0);

  Overlapped.hEvent := CreateEvent(nil, True, False, nil);
  if Overlapped.hEvent = 0 then exit;

  if not Assigned(FAsyncThread) then exit;

  if not WriteFile(FAsyncThread.ASyncComHandle, Buffer^, DataSize, Sent, @Overlapped) then
  begin
{    Errors := GetLastError;
    while (Errors = ERROR_IO_PENDING) or (Errors = ERROR_IO_INCOMPLETE) do
    begin
      if GetOverlappedResult(FASyncThread.ASyncComHandle, Overlapped, Sent, True) then
      begin
        Result := Sent;
        break;
//            WriteLog(lkSend, Buffer, Sent);
      end;
      Errors := GetLastError;
    end; }

    if (GetLastError <> ERROR_IO_PENDING) then exit;

//    R := WaitForResult(1, [Overlapped.hEvent], False, FTimeOut, QS_PAINT or QS_SENDMESSAGE);
    R := WaitForSingleObject(Overlapped.hEvent, INFINITE);
    case R of
      WAIT_OBJECT_0:
        begin
//          if GetOverlappedResult(FASyncThread.ASyncComHandle, Overlapped, Sent, False) then
          if GetOverlappedResult(FASyncThread.ASyncComHandle, Overlapped, Sent, True) then
          begin
            Result := Sent;
            if LogWrite then WriteLog(lkSend, Buffer, Sent);
          end;
        end;
    end;

    ClearCommError(FComPortHandle, Errors, @ComStat);
  end
  else
  begin
    Result := Sent;
    if LogWrite then WriteLog(lkSend, Buffer, Sent);
  end;

  CloseHandle(Overlapped.hEvent);
end;

function TWMSerial.ReadData(Buffer: Pointer; DataSize: Integer): Integer;
var
  OverLapped: TOverLapped;
  R: Integer;
  Read: DWORD;

  ComStat: TComStat;
  Errors: DWORD;
begin
  Result := -1;
  if DataSize <= 0 then exit;

  if Connected then
  begin
    ToggleDTR(False);
    ToggleRTS(False);
    FillChar(OverLapped, SizeOf(OverLapped), 0);
    OverLapped.hEvent := CreateEvent(nil, True, False, nil);
    if OverLapped.hEvent = 0 then exit;

    if not ReadFile(FAsyncThread.AsyncComHandle, Buffer^, DataSize, Read, @OverLapped) then
    begin
{      Errors := GetLastError;
      while (Errors = ERROR_IO_PENDING) or (Errors = ERROR_IO_INCOMPLETE) do
      begin
        if GetOverlappedResult(FASyncThread.ASyncComHandle, Overlapped, Read, True) then
        begin
          Result := Read;
          break;
  //            WriteLog(lkSend, Buffer, Sent);
        end;
        Errors := GetLastError;
      end; }

      if (GetLastError <> ERROR_IO_PENDING) then exit;

//      R := WaitForResult(1, [Overlapped.hEvent], False, READ_TIMEOUT, QS_PAINT or QS_SENDMESSAGE);
      R := WaitForSingleObject(OverLapped.hEvent, READ_TIMEOUT);
      case R of
        WAIT_OBJECT_0:
          begin
//            if GetOverlappedResult(FASyncThread.ASyncComHandle, OverLapped, Read, False) then
            if GetOverlappedResult(FASyncThread.ASyncComHandle, OverLapped, Read, True) then
            begin
              Result := Read;
              if LogWrite then WriteLog(lkReceive, Buffer, Read);
            end;
          end;
      end;

      ClearCommError(FComPortHandle, Errors, @ComStat);
    end
    else
    begin
      Result := Read;
      if LogWrite then WriteLog(lkReceive, Buffer, Read);
    end;

    CloseHandle(OverLapped.hEvent);
  end;
end;

function TWMSerial.SendString(S: String): Integer;
var
  Buffer: Pointer;
  A: PChar;
begin
  Result := -1;

  if Length(S) <= 0 then exit;
  Result := SendData(PChar(S), Length(S));

{  A := StrAlloc(Length(S));
  try
    FillChar(A^, Length(S), #0);
    CopyMemory(A, PChar(S), Length(S));
    Result := SendData(A, Length(S));
  finally
    StrDispose(A);
  end;

  exit;  }


{  Buffer := GetMemory(Length(S));
  try
    FillChar(Buffer^, Length(S), #0);
    Move(S[1], Buffer^, Length(S));
    Result := SendData(Buffer, Length(S));
  finally
    FreeMemory(Buffer);
  end; }
end;

function TWMSerial.ReadString(var S: String; DataSize: Integer): Integer;
var
  Buffer: Pointer;
  A: PChar;
begin
  Result := -1;

  SetLength(S, 0);
  if DataSize <= 0 then exit;

{  A := StrAlloc(DataSize);
  try
//      ShowMessage('1');
    FillChar(A^, DataSize, #0);
//      ShowMessage('2');
    Result := ReadData(A, DataSize);
//      ShowMessage('3');
    if Result > 0 then
    begin

    SetLength(S, Result);
    CopyMemory(PChar(S), A, Result);
//    Move(A^, S[1], Result);
//      S := StrPas(A);

    end;
  finally
    StrDispose(A);
  end;


  exit;
}
  SetLength(S, DataSize);
//  FillChar(S, DataSize, #0);
  Result := ReadData(PChar(S), DataSize);

{//  SetLength(S, DataSize);
  Buffer := GetMemory(DataSize);
  try
    FillChar(Buffer^, DataSize, #0);
    Result := ReadData(Buffer, DataSize);
//    CopyMemory(@S, Buffer, DataSize);
    if Result > 0 then
    begin
      SetLength(S, Result);
      Move(Buffer^, S[1], Result);
    end;
  finally
    FreeMemory(Buffer);
  end;  }
end;

function TWMSerial.SendReceiveData(Command: String; Len: Integer): Integer;
var
  ErrCnt: Integer;
begin
  Result := D_FALSE;
  ErrCnt := 0;
  while ErrCnt < MAX_RETRY do
  begin
    if SendData(PChar(Command), Len) <= 0 then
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

function TWMSerial.Receive(Buffer: Pointer; DataSize: Integer): Integer;
var
  OverLapped: TOverLapped;
begin
  Result := 0;
  if DataSize <= 0 then exit;

  if Cardinal(DataSize) > FAsyncThread.FRxCount then
    DataSize := FAsyncThread.FRxCount;

  FillChar(OverLapped, SizeOf(OverLapped), 0);
  ReadFile(FAsyncThread.ASyncComHandle, Buffer^, DataSize, Cardinal(Result), @OverLapped);
  Dec(FAsyncThread.FRxCount, Result);
end;

procedure TWMSerial.DataEvent;
var
  DataSize: Integer;
  Buffer: String;
  ByteCount: Integer;

  R: Integer;
begin
  DataSize := RxCount;
  if DataSize = 0 then exit;

{  while DataSize > 0 do
  begin
    R := ReadString(Buffer, DataSize);
    if R <= 0 then exit;

    FReceivedBuffer := FReceivedBuffer + Buffer;
    Dec(DataSize, R);
  end;



exit; }

  if ReadString(Buffer, DataSize) <= 0 then exit;
  FReceivedBuffer := FReceivedBuffer + Buffer;
end;

{ TAsyncThread }

procedure TAsyncThread.Execute;
var
  WaitHandles: array[0..1] of THandle;
  OverLapped: TOverLapped;
  WaitEvent: Cardinal;
begin
  FTxEmpty := False;

  FillChar(OverLapped, SizeOf(OverLapped), 0);
  CloseEvent := CreateEvent(nil, True, False, nil);
  OverLapped.hEvent := CreateEvent(nil, True, True, nil);
  WaitHandles[0] := CloseEvent;
  WaitHandles[1] := OverLapped.hEvent;

  while not Terminated do
  begin
    WaitCommEvent(ASyncComHandle, FEventMask, @OverLapped);

//    WaitEvent := FWMSerial.WaitForResult(2, WaitHandles, False, 1000, QS_PAINT or QS_SENDMESSAGE);
    WaitEvent := WaitForMultipleObjects(2, @WaitHandles, False, INFINITE);
    case WaitEvent of
      WAIT_OBJECT_0:
        begin
          CloseHandle(OverLapped.hEvent);
          CloseHandle(CloseEvent);
          CloseHandle(ASyncComHandle);
          Terminate;
          Break;
        end;
      WAIT_OBJECT_0 + 1: PortEvent;
    end;
  end;
end;

// synchronized method
procedure TAsyncThread.PortEvent;
var
  ComStat: TComStat;
  ErrorMask: Cardinal;
  TrashCan: String[255];
begin
  ClearCommError(ASyncComHandle, ErrorMask, @ComStat);

  if (FEventMask and EV_RXCHAR) > 0 then
  begin
    FRxCount := ComStat.cbInQue;
    if FRxCount > 0 then
    begin
      FWMSerial.DataEvent;
      if Assigned(FWMSerial.FOnDataEvent) then FWMSerial.FOnDataEvent(Self);

{      if not Assigned(FWMSerial.FOnDataEvent) then
        while FRxCount > 0 do
          FWMSerial.Receive(@TrashCan[1], High(TrashCan))
      else FWMSerial.FOnDataEvent(FWMSerial); }
    end;
  end;



{
    Have to add them also in the SetCommMask
   if ((FEventMask and EV_TXEMPTY) > 0) and Assigned(FWMSerial.FOnDataSent) then
       FWMSerial.FOnDataSent(FWMSerial);
   if (FEventMask and EV_CTS)  > 0 then
   if (FEventMask and EV_DSR)  > 0 then
   if (FEventMask and EV_RLSD) > 0 then
   if (FEventMask and EV_RING) > 0 then
   if (FEventMask and EV_ERR)  > 0 then
}
end;

end.

                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            