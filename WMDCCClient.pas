unit WMDCCClient;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  WMDCCSerial;

type
  TWMDCCClient = class(TComponent)
  private
    { Private declarations }
    FWMDCCSerial: TWMDCCSerial;
    FDeviceID: Word;

    procedure SetDCCSerial(Value: TWMDCCSerial);
    procedure SetDeviceID(Value: Integer);
  protected
    property WMDCCSerial: TWMDCCSerial read FWMDCCSerial write SetDCCSerial;
    property DeviceID: Integer read FDeviceID write SetDeviceID;
  public
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;

    // Video Server Function & Procedure for Louth Command
    // Immdiate Commands (0X30.10)
    function Stop: Integer;                     // 0X10.00
    function Play: Integer;                     // 0X10.01
    function PlayRecord: Integer;               // 0X10.02
    function Pause: Integer;                    // 0X10.04
    function Step: Integer;                     // 0X10.05
    function Continue: Integer;                 // 0X10.06
    function Jog(Value: Integer): Integer;      // 0X10.07
    function Shuttle(Value: Integer): Integer;  // 0X10.08

    // Preset/Select Commands (0X20, 0XA0)
    function IDRename(SourceID, TargetID: String): Integer;               // 0XA0.1D
    function NewCopy(SourceID, TargetID: String): Integer;                // 0XA0.1F
    function ClosePort(PortNumber: Integer): Integer;                     // 0X20.21
    function SelectPort(PortNumber: Integer): Integer;                    // 0X20.22
    function RecordCue(ID: String; DurationTC: String): Integer;          // 0XA0.23
    function PlayCue(ID: String): Integer;                                // 0XA0.24
    function PlayCueWithData(ID, StartTC, DurationTC: String): Integer;   // 0XA0.25
    function IDDelete(ID: String): Integer;                               // 0XA0.26
    function MarkArchiveGet(ID: String): Integer;                         // 0XA0.27
    function DiskClear: Integer;                                          // 0X20.29
    function ArchivePut(ID: String): Integer;                             // 0XA0.2A
    function MinimumFreeSpace(Percent: Byte): Integer;                    // 0X20.2B
    function RecordCueWithData(ID, StartTC, DurationTC: String): Integer; // 0XA0.2C
    function Preset: Integer;                                             // 0X20.30
    function SystemBitRate(BitRate: Integer): Integer;                    // 0X20.31
    function VideoStandard(Value: Byte): Integer;                         // 0X20.3D
    function VertLineInfo(Nbr, Line, Field: Byte): Integer;               // 0X20.3F
    function SetGPI(Value: Byte): Integer;                                // 0X20.40
    function SubcarrierAdjust(BurstPhase, HuePhase: SmallInt): Integer;   // 0X20.41
    function HorizentalSyncTiming(Value: Byte): Integer;                  // 0X20.42
    function LouthCopy(SourceID: String; SourceNode, TargetNode: Byte): Integer;  // 0XA0.50
    function CopyTerminate(TargetNode: Byte; ID: String): Integer;        // 0XA0.52
    function Copy(SourceNode: Byte; SourceID: String; BitMask, TargetNode: Byte; TargetID: String): Integer; // 0XA0.53
    function UserInfoOpen(Mode: Byte; ID: String): Integer;               // 0XA0.60
    function UserInfoClose: Integer;                                      // 0XA0.61
    function UserInfoAdd(KeyWord, Value: String): Integer;                // 0XA0.62
    function UserInfoModify(KeyWord, Value: String): Integer;             // 0XA0.63
    function UserInfoDelete(KeyWord: String): Integer;                    // 0XA0.64
    function EmbeddedAudio(Value: Byte): Integer;                         // 0X20.65
    function GenLockMode(Value: Byte): Integer;                           // 0X20.70
    function DecoderConfiguration(Value: Integer): Integer;               // 0X20.71
    function DropFrame(Value: Byte): Integer;                             // 0X20.72
    function EncoderAutoStop(Value: Byte): Integer;                       // 0X20.73
    function TimeDelayRecordCue(ID, DurationTC, MaxTimeTC: String): Integer; // 0XA0.74
    function TimeDelayRecordCueWithData(ID, StartTC, DurationTC, MaxTimeTC: String): Integer; // 0XA0.75
    function TimeDelay(ID: String; DecoderPort: Byte; TimeDelayTC, MarkInTC, DurationTC: String): Integer; // 0XA0.76
    function CancelTimeDelay(ID: String; DecoderPort: Byte): Integer;     // 0XA0.77
    function AudioCue(Value1, Value2: Byte): Integer;                     // 0X20.78
    function MediaParameters(Cmd, Parameter: Byte): Integer;              // 0X20.79
    function AudioFormat(PairID, Format, Value: Byte): Integer;           // 0X20.7A
    function SetStartOfClip(ID, StartTC: String): Integer;                // 0XA0.7F

    // Sense Queries (0X30, 0XB0)
    function Open(PortNumber: Integer; LockMode: Byte): Integer;      // 0X30.01
    function Next(Count: Integer; var IDList: TStringList): Integer;  // 0XB0.02
//    function LastStatus(Value: Byte): Byte; // 0X30.03

    function PortStateStatus(var PortStateStatus: TPinnaclePortStateStatus): Integer; // 0X30.05 - Status1
    function PortSystemStatus(var PortSystemStatus: TPinnaclePortSystemStatus; Extend: Boolean = True): Integer; // 0X30.05 - Status2, 7
    function PortErrorStatus(var PortErrorStatus: TPinnaclePortErrorStatus): Integer; // 0X30.05 - Status3
    function PortSettings(var PortSettings: TPinnaclePortSettings): Integer; // 0X30.05 - Status4
    function PortSupportedMediaFormats(var PortSupportedMediaFormats: TPinnaclePortSupportedMediaFormats): Integer; // 0X30.05 - Status5

    function PositionRequest(PositionType: TPinnaclePositionType; TC: String): Integer; // 0X30.06


    function  GetPosition(value:Byte):string; //3X.06
    function  GetPositionInFrame(value:Byte; var iPos:integer):string; //3X.06
    function  GetActiveID:string; //3X.07
    function  GetTotalRem:string; //3X.10
    function  GetLargestID:string; //3X.10
    function  GetNumOfIDs:integer; //3X.10
    function  GetDiskStatus:Byte; //3X.10
    function  GetSubSystemStatus:SmallInt; //3X.10
    function  GetList(value:Byte; var s:array of string):pchar; //3X.11
    function  GetSize(value:string):integer; //3X.14
    function  GetIDAddedtoArchive(var s:array of string):pchar; //3X.15
    function  GetIDStatus(value:string):Byte; //3X.16
    function  GetAudioSampleRate:SmallInt; //3X.17
    function  GetSystemBitRate:integer; //3X.17
    function  GetVideoBitRate:integer;  //3X.17
    function  GetAudioBitRate:SmallInt; //3X.17
    function  GetVideoStandard:Byte; //3X.17
    function  GetHorizontal:SmallInt; //3X.17
    function  GetVertical:SmallInt; //3X.17
    function  GetClosedCaption:SmallInt; //3X.17
    function  GetIDsAdded(var s:array of string):pchar; //3X.18
    function  GetIDsDeleted(var s:array of string):pchar; //3X.19
    function  GetDecoderSettings(value:Byte):Byte; //3X.23
    Procedure GetIDByteCount(value:string; var IdByte:array of integer); //3X.71
    function  GetAutoStop:Byte; //3X.75
    function  GetDropFrame:Byte; //3X.76
    function  GetAudioCue:SmallInt; //3X.77
    function  GetVideoStd:Byte; //3X.78
    function  GetGenLockMode:Byte; //3x.79
    procedure GetSubCarrier(var SubCarrier:array of SmallInt); //3X.7A
    function  GetHorizontalSync:Byte; //3X.7B
    function  GetVerticalSync:Byte; //3X.7C
    procedure GetDiskStorage(var Dsize:array of Integer); //3X.7D
    function  GetProtocol:Byte;
    function  GetAudioLevel(value:Byte):integer; //3X.7F

// System Control
    function  GetDeviceType:SmallInt; //0X.11
    procedure ArchiveDelete(value:string); //0X.14
    procedure DeleteProtect(value:string); //0X.15
    procedure DeleteUnProtect(value:string); //0X.16


  published
    { Published declarations }
    property DeviceID: Word read FDeviceID write FDeviceID default 0;
  end;

implementation

{ TWMDCCClient }

constructor TWMDCCClient.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FCriticalSection := TCriticalSection.Create;
  FLastErrorCode := D_OK;
end;

destructor TWMDCCClient.Destroy;
begin
  if FCriticalSection <> nil then
  begin
    FCriticalSection.Free;
    FCriticalSection := nil;
  end;

  inherited Destroy;
end;

procedure TWMDCCClient.SetDCCSerial(Value: TWMDCCSerial);
begin
  if Value <> FWMDCCClient then
  begin
    FWMDCCClient := Value;
    if FWMDCCClient <> nil then FWMDCCClient.LineUpClient(Self);
  end;
end;

procedure TWMDCCClient.SetDeviceID(Value: Integer);
begin
  if not (Value in [0..255]) then
  begin
    MessageDlg('Device ID must between 0 and 255', mtError, [mbOk], 0);
    exit;
  end;

  if Value <> FDeviceID then
  begin
    FDeviceID := Value;
    if FWMDCCClient <> nil then FWMDCCClient.LineUpClient(Self);
  end;
end;

function TWMDCCClient.TransmitCommand(CMD1, CMD2: Byte; DataBuf: String; DataSize: Integer): Integer;
var
  R: DWORD;
begin
  Result := D_ERROR;
  if FWMDCCSerial = nil then exit;

  Result := FWMDCCSerial.TransmitCommand($03, CMD1, CMD2, DataBuf, DataSize);
end;

procedure TWMDCCClient.DataAvailable(Sender: TObject);
var
  DataSize: Integer;
  Buffer: String;
begin
  DataSize := RxCount;
  if DataSize = 0 then exit;

  if ReadString(Buffer, DataSize) = D_ERROR then exit;

  case Buffer[1] of
    #5: // NAK
      begin
        if (Ord(Buffer[2]) and PINNACLE_NAK_UNDEFINED) > 0 then FLastErrorCode := D_ERROR_NAK_UNDEFINED
        else if (Ord(Buffer[2]) and PINNACLE_NAK_SYNTAX) > 0 then FLastErrorCode := D_ERROR_NAK_SYNTAX
        else if (Ord(Buffer[2]) and PINNACLE_NAK_CHECKSUM) > 0 then FLastErrorCode := D_ERROR_NAK_CHECKSUM
        else if (Ord(Buffer[2]) and PINNACLE_NAK_PARITY) > 0 then FLastErrorCode := D_ERROR_NAK_PARITY
        else if (Ord(Buffer[2]) and PINNACLE_NAK_OVERRUN) > 0 then FLastErrorCode := D_ERROR_NAK_OVERRUN
        else if (Ord(Buffer[2]) and PINNACLE_NAK_FRAMING) > 0 then FLastErrorCode := D_ERROR_NAK_FRAMING
        else if (Ord(Buffer[2]) and PINNACLE_NAK_TIMEOUT) > 0 then FLastErrorCode := D_ERROR_NAK_TIMEOUT
        else FLastErrorCode := D_ERROR_NAK_IGNORED;
      end;
    #4: // ACK
      begin
        FLastErrorCode := D_OK;
      end;
    #2:
      begin
        FReceiveData := System.Copy(Buffer, 3, DataSize);
        FLastErrorCode := D_OK;
      end;
    else FLastErrorCode := D_ERROR_IGNORED;
  end;

  SetEvent(FSyncMsgEvent);
end;

{ Immediate Command 1X.XX }

function TWMDCCClient.Stop: Integer;
begin
  Result := TransmitCommand($10, $00, '', 0);
end;

function TWMDCCClient.Play: Integer;
begin
  Result := TransmitCommand($10, $01, '', 0);
end;

function TWMDCCClient.PlayRecord: Integer;
begin
  Result := TransmitCommand($10, $02, '', 0);
end;

function TWMDCCClient.Pause: Integer;
begin
  Result := TransmitCommand($10, $04, '', 0);
end;

function TWMDCCClient.Step: Integer;
begin
  Result := TransmitCommand($10, $05, '', 0);
end;

function TWMDCCClient.Continue: Integer;
begin
  Result := TransmitCommand($10, $06, '', 0);
end;

function TWMDCCClient.Jog(Value: Integer): Integer;
var
  Buffer: String;
begin
  Buffer := IntToPCharR(Value);
  Result := TransmitCommand($10, $07, Buffer, 4);
end;

function TWMDCCClient.Shuttle(Value: Integer): Integer;
var
  Buffer: String;
begin
  Buffer := IntToPCharR3(Value);
  Result := TransmitCommand($10, $08, Buffer, 3);
end;

{ Preset/Select Commands }

function TWMDCCClient.IDRename(SourceID, TargetID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(SourceID)) + SourceID +
            Chr(Length(TargetID)) + TargetID;
  Result := TransmitCommand($A0, $1D, Buffer, Length(Buffer));
end;

function TWMDCCClient.NewCopy(SourceID, TargetID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(SourceID)) + SourceID +
            Chr(Length(TargetID)) + TargetID;
  Result := TransmitCommand($A0, $1F, Buffer, Length(Buffer));
end;

function TWMDCCClient.ClosePort(PortNumber: Integer): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(PortNumber);
  Result := TransmitCommand($20, $21, Buffer, 1);
end;

function TWMDCCClient.SelectPort(PortNumber: Integer): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(PortNumber);
  Result := TransmitCommand($21, $22, Buffer, 1);
end;

function TWMDCCClient.RecordCue(ID: String; DurationTC: String): Integer;
var
  Buffer: String;
  Hour, Minute, Second, Frame: Word;
begin
  Buffer := Chr(Length(ID)) + ID;

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  Result := TransmitCommand($A0, $23, Buffer, Length(Buffer));
end;

function TWMDCCClient.PlayCue(ID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(ID)) + ID;
  Result := TransmitCommand($A0, $24, Buffer, Length(Buffer));
end;

function TWMDCCClient.PlayCueWithData(ID, StartTC, DurationTC: String): Integer;
var
  Buffer: String;
  Hour, Minute, Second, Frame: Word;
begin
  Buffer := Chr(Length(ID)) + ID;

  DecodeTimeCode(StartTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  Result := TransmitCommand($A0, $25, Buffer, Length(Buffer));
end;

function TWMDCCClient.IDDelete(ID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(ID)) + ID;
  Result := TransmitCommand($A0, $26, Buffer, Length(Buffer));
end;

function TWMDCCClient.MarkArchiveGet(ID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(ID)) + ID;
  Result := TransmitCommand($A0, $27, Buffer, Length(Buffer));
end;

function TWMDCCClient.DiskClear: Integer;
begin
  Result := TransmitCommand($A0, $27, '', 0);
end;

function TWMDCCClient.ArchivePut(ID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(ID)) + ID;
  Result := TransmitCommand($A0, $2A, Buffer, Length(Buffer));
end;

function TWMDCCClient.MinimumFreeSpace(Percent: Byte): Integer;
var
  Buffer: String;
begin
  // Free Space Percent 1 Byte
  Buffer := Chr(Percent);
  Result := TransmitCommand($20, $2B, Buffer, Length(Buffer));
end;

function TWMDCCClient.RecordCueWithData(ID, StartTC, DurationTC: String): Integer; 
var
  Buffer: String;
  Hour, Minute, Second, Frame: Word;
begin
  Buffer := Chr(Length(ID)) + ID;

  DecodeTimeCode(StartTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  Result := TransmitCommand($A0, $2C, Buffer, Length(Buffer));
end;

function TWMDCCClient.Preset: Integer;
begin
  Result := TransmitCommand($20, $30, '', 0);
end;

function TWMDCCClient.SystemBitRate(BitRate: Integer): Integer;
var
  Buffer: String;
begin
  Buffer := IntToPChar(BitRate);
  Result := TransmitCommand($20, $31, Buffer, Length(Buffer));
end;

function TWMDCCClient.VideoStandard(Value: Byte): Integer;
var
  Buffer: String;
begin
  // NTSC = 0, PAL = 1
  Buffer := Chr(Value);
  Result := TransmitCommand($20, $3D, Buffer, Length(Buffer));
end;

function TWMDCCClient.VertLineInfo(Nbr, Line, Field: Byte): Integer;
var
  Buffer: String;
begin
  // NBR = 1~6
  // LINE = 0, 7~22
  // FIELD = 1, 2
  Buffer := Chr(Nbr) + Chr(Line) + Chr(Field);
  Result := TransmitCommand($20, $3F, Buffer, Length(Buffer));
end;

function TWMDCCClient.SetGPI(Value: Byte): Integer;
var
  Buffer: String;
begin
  // GPI Disable = 0, GPI Enable = 1
  Buffer := Chr(Value);
  Result := TransmitCommand($20, $40, Buffer, Length(Buffer));
end;

function TWMDCCClient.SubcarrierAdjust(BurstPhase, HuePhase: SmallInt): Integer;
var
  Buffer: String;
begin
  // BURST PHASE = -1800~1800
  // HUE PHASE = -1800~1800
  Buffer := SmallIntToPChar(BurstPhase) + SmallIntToPChar(HuePhase);
  Result := TransmitCommand($20, $41, Buffer, Length(Buffer));
end;

function TWMDCCClient.HorizentalSyncTiming(Value: Byte): Integer;
var
  Buffer: String;
begin
  // Horizental Sync Offset = 0~8191
  Buffer := Chr(Value);
  Result := TransmitCommand($20, $42, Buffer, Length(Buffer));
end;

function TWMDCCClient.LouthCopy(SourceID: String; SourceNode, TargetNode: Byte): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(SourceID)) + SourceID + Chr(SourceNode) + Chr(TargetNode);
  Result := TransmitCommand($A0, $50, Buffer, Length(Buffer));
end;

function TWMDCCClient.CopyTerminate(TargetNode: Byte; ID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(TargetNode) + Chr(Length(ID)) + ID;
  Result := TransmitCommand($A0, $52, Buffer, Length(Buffer));
end;

function TWMDCCClient.Copy(SourceNode: Byte; SourceID: String; BitMask, TargetNode: Byte; TargetID: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(SourceNode) + Chr(Length(SourceID)) + SourceID +
            Chr(BitMask) +
            Chr(TargetNode) + Chr(Length(TargetID)) + TargetID;
  Result := TransmitCommand($A0, $53, Buffer, Length(Buffer));
end;

function TWMDCCClient.UserInfoOpen(Mode: Byte; ID: String): Integer;
var
  Buffer: String;
begin
  // Mode Read = 1, Write = 2, Read/Write = 3
  Buffer := Chr(Mode) + Chr(Length(ID)) + ID;
  Result := TransmitCommand($A0, $60, Buffer, Length(Buffer));
end;

function TWMDCCClient.UserInfoClose: Integer;
begin
  Result := TransmitCommand($A0, $61, '', 0);
end;

function TWMDCCClient.UserInfoAdd(KeyWord, Value: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(KeyWord)) + KeyWord +
            Chr(Length(Value)) + Value;
  Result := TransmitCommand($A0, $62, Buffer, Length(Buffer));
end;

function TWMDCCClient.UserInfoModify(KeyWord, Value: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(KeyWord)) + KeyWord +
            Chr(Length(Value)) + Value;
  Result := TransmitCommand($A0, $63, Buffer, Length(Buffer));
end;

function TWMDCCClient.UserInfoDelete(KeyWord: String): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(KeyWord)) + KeyWord;
  Result := TransmitCommand($A0, $64, Buffer, Length(Buffer));
end;

function TWMDCCClient.EmbeddedAudio(Value: Byte): Integer;
var
  Buffer: String;
begin
  // Disable = 0, Enable = 1
  Buffer := Chr(Value);
  Result := TransmitCommand($20, $65, Buffer, Length(Buffer));
end;

function TWMDCCClient.GenLockMode(Value: Byte): Integer;
var
  Buffer: String;
begin
  // OFF = 0, ON = 1
  Buffer := Chr(Value);
  Result := TransmitCommand($20, $70, Buffer, Length(Buffer));
end;

function TWMDCCClient.DecoderConfiguration(Value: Integer): Integer;
var
  Buffer: String;
begin
  // Last frame fades to black = 0, Last frame freezes unless stopped off = 1
  Buffer := IntToPChar(Value);
  Result := TransmitCommand($20, $71, Buffer, Length(Buffer));
end;

function TWMDCCClient.DropFrame(Value: Byte): Integer;
var
  Buffer: String;
begin
  // None Drop Frame = 0, Drop Frame = 1
  Buffer := Chr(Value);
  Result := TransmitCommand($20, $72, Buffer, Length(Buffer));
end;

function TWMDCCClient.EncoderAutoStop(Value: Byte): Integer;
var
  Buffer: String;
begin
  // Auto Stop Disable = 0, Enable = 1
  Buffer := Chr(Value);
  Result := TransmitCommand($20, $73, Buffer, Length(Buffer));
end;

function TWMDCCClient.TimeDelayRecordCue(ID, DurationTC, MaxTimeTC: String): Integer;
var
  Buffer: String;
  Hour, Minute, Second, Frame: Word;
begin
  Buffer := Chr(Length(ID)) + ID;

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  DecodeTimeCode(MaxTimeTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  Result := TransmitCommand($A0, $74, Buffer, Length(Buffer));
end;

function TWMDCCClient.TimeDelayRecordCueWithData(ID, StartTC, DurationTC, MaxTimeTC: String): Integer;
var
  Buffer: String;
  Hour, Minute, Second, Frame: Word;
begin
  Buffer := Chr(Length(ID)) + ID;

  DecodeTimeCode(StartTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  DecodeTimeCode(MaxTimeTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  Result := TransmitCommand($A0, $75, Buffer, Length(Buffer));
end;

function TWMDCCClient.TimeDelay(ID: String; DecoderPort: Byte; TimeDelayTC, MarkInTC, DurationTC: String): Integer;
var
  Buffer: String;
  Hour, Minute, Second, Frame: Word;
begin
  Buffer := Chr(Length(ID)) + ID + Chr(DecoderPort);

  DecodeTimeCode(TimeDelayTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  DecodeTimeCode(MarkInTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  DecodeTimeCode(DurationTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  Result := TransmitCommand($A0, $76, Buffer, Length(Buffer));
end;

function TWMDCCClient.CancelTimeDelay(ID: String; DecoderPort: Byte): Integer;
var
  Buffer: String;
begin
  Buffer := Chr(Length(ID)) + ID + Chr(DecoderPort);
  Result := TransmitCommand($A0, $77, Buffer, Length(Buffer));
end;

function TWMDCCClient.AudioCue(Value1, Value2: Byte): Integer; 
var
  Buffer: String;
begin
  // Value1
  // 0 = audio cueing off.
  // 12 = play the 1/3 sec. of audio after the paused frame
  // -12 = play the 1/3 sec. of audio before the paused frame
  // 34 = play the 1 sec. of audio after the paused frame
  // -34 = play the 1 sec. of audio before the paus ed frame

  // Value2
  // Audio Cue Continuously = 1, only play it once = 0
  Buffer := Chr(Value1) + Chr(Value2);
  Result := TransmitCommand($20, $78, Buffer, Length(Buffer));
end;

function TWMDCCClient.MediaParameters(Cmd, Parameter: Byte): Integer;
var
  Buffer: String;
begin
  // CMD	PARAMETER	    OPT PARAM	  DESCRIPTION
  // 0	  0		                      Clear all intermediate settings since the last set
  //                                (MPRM 255.0) command.
  // 1	  Media Format		          Media Formats: 2 = Mpeg420.3 = Mpeg 422
  // 2	  Media Subformat           For Mpeg formats: Subformat 0=IBP.1 =IB.2=1 only
  // 255	0		                      Check and set the intermediate parameters entered.
  Buffer := Chr(Cmd) + Chr(Parameter);
  Result := TransmitCommand($20, $79, Buffer, Length(Buffer));
end;

function TWMDCCClient.AudioFormat(PairID, Format, Value: Byte): Integer;
var
  Buffer: String;
begin
  // FORMAT	  VALUE	  DESCRIPTION
  // 0	      0	      Audio OFF.
  // 1	      1	      MPEG L2(Musicam):256,000 bps (default)
  // 1	      2	      MPEG L2(Musicam): 384,000bps
  // 2	      0	      AC3 640Kb/s
  // 3	      1	      Uncompressed audio: 16 bit @ 48kHz
  // 3	      2	      Uncompressed audio: 20 bit @ 48kHz
  // 4	      1	      Data:  16 bit @ 48kHz.
  // 4	      2	      Data:  20 bit @ 48kHz.
  Buffer := Chr(PairID) + Chr(Format) + Chr(Value);
  Result := TransmitCommand($20, $7A, Buffer, Length(Buffer));
end;

function TWMDCCClient.SetStartOfClip(ID, StartTC: String): Integer;
var
  Buffer: String;
  Hour, Minute, Second, Frame: Word;
begin
  Buffer := Chr(Length(ID)) + ID;

  DecodeTimeCode(StartTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));

  Result := TransmitCommand($A0, $7F, Buffer, Length(Buffer));
end;

{ Sense Queries }

function TWMDCCClient.Open(PortNumber: Integer; LockMode: Byte): Integer;
var
  Buffer: String;
begin
  Result := D_ERROR;

  Buffer := Chr(PortNumber) + Chr(LockMode);
  if TransmitCommand($30, $01, Buffer, Length(Buffer)) = D_OK then
  begin
    case Ord(FReceiveData[1]) of
      0: Result := D_ERROR;
      1: Result := D_OK;
      else Result := D_ERROR;
    end;  
  end;
end;

function TWMDCCClient.Next(Count: Integer; var IDList: TStringList): Integer;
var
  IDs: String;
  IDLen: Integer;
  ID: String;
begin
  Result := D_ERROR;
  if IDList = nil then exit;

  Result := TransmitCommand($B0, $02, '', 0);

  IDList.Clear;
  if Result = D_OK then
  begin
    IDs := FReceiveData;
    while Length(IDs) > 0 do
    begin
      IDLen := Ord(IDs[1]);
      ID := System.Copy(IDs, 2, IDLen);
      IDList.Add(ID);

      IDs := System.Copy(IDs, IDLen + 2, Length(IDs));
    end;
  end;
end;

// PortStatus 1
function TWMDCCClient.PortStateStatus(var PortStateStatus: TPinnaclePortStateStatus): Integer;
var
  Buffer: String;
begin
  Result := D_ERROR;

  Buffer := Chr($01);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));

  ZeroMemory(@PortStateStatus, SizeOf(TPinnaclePortStateStatus));
  if Result = D_OK then
  begin
    PortStateStatus.Idle        := (Ord(FReceiveData[1]) and $01) > 0;
    PortStateStatus.Cue         := (Ord(FReceiveData[1]) and $02) > 0;
    PortStateStatus.PlayRecord  := (Ord(FReceiveData[1]) and $04) > 0;
    PortStateStatus.Still       := (Ord(FReceiveData[1]) and $08) > 0;
    PortStateStatus.Jog         := (Ord(FReceiveData[1]) and $10) > 0;
    PortStateStatus.Shuttle     := (Ord(FReceiveData[1]) and $20) > 0;
    PortStateStatus.PortBusy    := (Ord(FReceiveData[1]) and $40) > 0;
    PortStateStatus.CueDone     := (Ord(FReceiveData[1]) and $80) > 0;
  end;
end;

// PortStatus 2, 7
function TWMDCCClient.PortSystemStatus(var PortSystemStatus: TPinnaclePortSystemStatus; Extend: Boolean = True): Integer;
var
  Buffer: String;
begin
  Result := D_ERROR;

  if Extend then Buffer := Chr($42)
  else Buffer := Chr($02);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));

  ZeroMemory(@PortSystemStatus, SizeOf(TPinnaclePortSystemStatus));
  if Result = D_OK then
  begin
    PortSystemStatus.IDsDeleted         := (Ord(FReceiveData[1]) and $02) > 0;
    PortSystemStatus.IDsDeleted         := (Ord(FReceiveData[1]) and $04) > 0;
    PortSystemStatus.IDsAddedToPeerArch := (Ord(FReceiveData[1]) and $08) > 0;

    if Extend then
      PortSystemStatus.NoTimeCode := (Ord(FReceiveData[2]) and $01) > 0
    else PortSystemStatus.NoTimeCode := False;
  end;
end;

// PortStatus 3
function TWMDCCClient.PortErrorStatus(var PortErrorStatus: TPinnaclePortErrorStatus): Integer;
var
  Buffer: String;
begin
  Result := D_ERROR;

  Buffer := Chr($04);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));

  ZeroMemory(@PortErrorStatus, SizeOf(TPinnaclePortErrorStatus));
  if Result = D_OK then
  begin
    PortErrorStatus.SystemError         := (Ord(FReceiveData[1]) and $01) > 0;
    PortErrorStatus.IllegalValue        := (Ord(FReceiveData[1]) and $02) > 0;
    PortErrorStatus.InvalidPort         := (Ord(FReceiveData[1]) and $04) > 0;
    PortErrorStatus.WrongPortType       := (Ord(FReceiveData[1]) and $08) > 0;
    PortErrorStatus.PortLocked          := (Ord(FReceiveData[1]) and $10) > 0;
    PortErrorStatus.NotEnoughDiskSpace  := (Ord(FReceiveData[1]) and $20) > 0;
    PortErrorStatus.CmdWhileBusy        := (Ord(FReceiveData[1]) and $40) > 0;
    PortErrorStatus.NotSupported        := (Ord(FReceiveData[1]) and $80) > 0;

    PortErrorStatus.InvalidID           := (Ord(FReceiveData[2]) and $01) > 0;
    PortErrorStatus.IDNotFound          := (Ord(FReceiveData[2]) and $02) > 0;
    PortErrorStatus.IDAleadyExists      := (Ord(FReceiveData[2]) and $04) > 0;
    PortErrorStatus.IDStillRecording    := (Ord(FReceiveData[2]) and $08) > 0;
    PortErrorStatus.IDCuedOrPlaying     := (Ord(FReceiveData[2]) and $10) > 0;
    PortErrorStatus.XFerFailed          := (Ord(FReceiveData[2]) and $20) > 0;
    PortErrorStatus.XFerComplete        := (Ord(FReceiveData[2]) and $40) > 0;
    PortErrorStatus.IDDeleteProtected   := (Ord(FReceiveData[2]) and $80) > 0;

    PortErrorStatus.NotInCueState       := (Ord(FReceiveData[3]) and $01) > 0;
    PortErrorStatus.CueNotDone          := (Ord(FReceiveData[3]) and $02) > 0;
    PortErrorStatus.PortNotIdle         := (Ord(FReceiveData[3]) and $04) > 0;
    PortErrorStatus.PortActive          := (Ord(FReceiveData[3]) and $08) > 0;
    PortErrorStatus.PortIdle            := (Ord(FReceiveData[3]) and $10) > 0;
    PortErrorStatus.OperationFailed     := (Ord(FReceiveData[3]) and $20) > 0;

    PortErrorStatus.SystemReboot        := (Ord(FReceiveData[3]) and $80) > 0;
  end;
end;

// PortStatus 4
function TWMDCCClient.PortSettings(var PortSettings: TPinnaclePortSettings): Integer;
var
  Buffer: String;
begin
  Result := D_ERROR;

  Buffer := Chr($10);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));

  ZeroMemory(@PortSettings, SizeOf(TPinnaclePortSettings));
  if Result = D_OK then
  begin
    PortSettings.Off        := (Ord(FReceiveData[1]) and $01) > 0;
    PortSettings.Composite  := (Ord(FReceiveData[1]) and $02) > 0;
    PortSettings.SVideo     := (Ord(FReceiveData[1]) and $04) > 0;
    PortSettings.YUV        := (Ord(FReceiveData[1]) and $08) > 0;
    PortSettings.D1         := (Ord(FReceiveData[1]) and $10) > 0;
    PortSettings.GPIEnabled := (Ord(FReceiveData[1]) and $80) > 0;
  end;
end;

// PortStatus 5
function TWMDCCClient.PortSupportedMediaFormats(var PortSupportedMediaFormats: TPinnaclePortSupportedMediaFormats): Integer;
var
  Buffer: String;
begin
  Result := D_ERROR;

  Buffer := Chr($20);
  Result := TransmitCommand($30, $05, Buffer, Length(Buffer));

  ZeroMemory(@PortSupportedMediaFormats, SizeOf(TPinnaclePortSupportedMediaFormats));
  if Result = D_OK then
  begin
    PortSupportedMediaFormats.JPEG    := (Ord(FReceiveData[1]) and $01) > 0;
    PortSupportedMediaFormats.MPEG420 := (Ord(FReceiveData[2]) and $01) > 0;
    PortSupportedMediaFormats.MPEG422 := (Ord(FReceiveData[3]) and $01) > 0;
  end;
end;

function TWMDCCClient.PositionRequest(PositionType: TPinnaclePositionType; TC: String): Integer; // 0X30.06
var
  Buffer: String;
  Hour, Minute, Second, Frame: Word;
begin
  Result := D_ERROR;

  case PositionType of
    ptRemain: Buffer := Chr($00);
    ptCurrent: Buffer := Chr($01);
    else Buffer := Chr($00);
  end;
    
  Result := TransmitCommand($30, $06, Buffer, Length(Buffer));
  if Result = D_OK then
  begin
    Hour := BCDToInt





    
    TC := EncodeTimeCode()

 begin
  Buffer := Chr(Length(ID)) + ID;

  DecodeTimeCode(StartTC, Hour, Minute, Second, Frame);
  Buffer := Buffer +
            Chr(IntToBCD(Frame)) +
            Chr(IntToBCD(Second)) +
            Chr(IntToBCD(Minute)) +
            Chr(IntToBCD(Hour));
   Result := '';
    For i := 3 downto 0 do begin
        if i <> 0 then
            Result := Result + IntToHex(Ord(Rxbuf[i + 3]), 2) + ':'
        else
            Result := Result + IntToHex(Ord(Rxbuf[i + 3]), 2);
    end;
end;

function TWMDCCClient.GetPositionInFrame(value:Byte;var iPos:integer):string; //3X.06
var buffer : string;
    i : integer;
begin
   buffer := Chr(value);                                                     // '0'은 timeremaining, '1'은 currentposition
   TransmitCommand(buffer, 1, $30, $06);
   Result := '';
   iPos := 0;
   for i := 3 downto 0 do begin
      if i <> 0 then
         Result := Result + IntToHex(Ord(Rxbuf[i + 3]), 2) + ':'
      else
         Result := Result + IntToHex(Ord(Rxbuf[i + 3]), 2);
      case i of
        0   : iPos := iPos + StrToInt(IntToHex(Ord(Rxbuf[i + 3]), 2));
        1   : iPos := iPos + StrToInt(IntToHex(Ord(Rxbuf[i + 3]), 2)) * 30;
        2,3 : iPos := iPos + StrToInt(IntToHex(Ord(Rxbuf[i + 3]), 2)) * 60;
      end;
   end;                                                                       // Ord(Rxbuf[i+3])을 최소 2자리의 hexadecimal로 변환.
end;


function TWMDCCClient.GetActiveID:string; //3X.07
begin
    TransmitCommand('', 0, $30, $07);
    if Ord(Rxbuf[2]) = 0 then begin
        Result := '';
        MessageDlg('Port not active', mtWarning, [mbOk], 0);
    end
    else
        Result := String(Rxbuf + 3);
end;

function  TWMDCCClient.GetTotalRem:string; //3X.10
var buffer:string;
    i:integer;
begin
    buffer := #1;
    TransmitCommand(buffer, 1, $30, $10);
    Result := '';
    For i := 3 downto 0 do begin
        if i <> 0 then
            Result := Result + IntToHex(Ord(Rxbuf[i + 3]), 2) + ':'
        else
            Result := Result + IntToHex(Ord(Rxbuf[i + 3]), 2);
    end;
end;

function  TWMDCCClient.GetLargestID:string; //3X.10
var buffer:string;
    i:integer;
begin
    buffer := #1;
    TransmitCommand(buffer, 1, $30, $10);
    Result := '';
    For i := 3 downto 0 do begin
        if i <> 0 then
            Result := Result + IntToHex(Ord(Rxbuf[i + 7]), 2) + ':'
        else
            Result := Result + IntToHex(Ord(Rxbuf[i + 7]), 2);
    end;
end;

function  TWMDCCClient.GetNumOfIDs:integer; //3X.10
var buffer:string;
begin
    buffer := Chr($02);
    TransmitCommand(buffer, 1, $30, $10);
    Result := atoi2(Rxbuf + 3);
end;

function  TWMDCCClient.GetDiskStatus:Byte; //3X.10
var buffer:string;
begin
    buffer := Chr($04);
    TransmitCommand(buffer, 1, $30, $10);
    Result := Ord(Rxbuf[3]);
end;

function  TWMDCCClient.GetSubSystemStatus:SmallInt; //3X.10
var buffer:string;
begin
    buffer := Chr($08);
    TransmitCommand(buffer, 1, $30, $10);
    Result := atoi2(Rxbuf + 3);
end;

function TWMDCCClient.GetList(value:Byte; var s:array of string):pchar; //3X.11
var buffer: string;
    i, j:integer;
    p:pchar;
begin
     buffer := Chr(value);
     buffer := '';
     if TransmitCommand(buffer, 0, $30, $11) = $0 then   exit;
     nMovieNO := atoi2(RxBuf + 2);
     p := rxbuf + 4;
     For i := 0 to 9 do begin
        if nMovieNo < i then break;
        s[i] := '';
        For j := 0 to 7 do
            s[i] := s[i] + p[i*8 + j];
     end;
     Result := RxBuf + 4;
end;

function  TWMDCCClient.GetSize(value:string):integer; //3X.14
var buffer:string;
    i:integer;
begin
    buffer := value;
    for i := length(value) to 7 do
        buffer := buffer + #0;
    TransmitCommand(buffer, 8, $30, $14);
end;

function  TWMDCCClient.GetIDAddedtoArchive(var s:array of string):pchar; //3X.15
var i, j:integer;
begin
     if TransmitCommand('', 0, $30, $15) = $0 then   exit;
     nMovieNO := atoi2(RxBuf + 2);
     Result := RxBuf + 4;
     For i := 1 to 10 do begin
        if nMovieNo < i then break;
        s[i] := '';
        For j := 0 to 7 do
            s[i] := s[i] + Result[(i - 1)*8 + j];
     end;

end;

function TWMDCCClient.GetIDStatus(value:string):Byte; //3X.16
var buffer:string;
begin
    buffer := value;
    TransmitCommand(buffer, 8, $30, $16);
    Result := Byte(Ord(Rxbuf[2]));
end;

function  TWMDCCClient.GetAudioSampleRate:SmallInt; //3X.17
var buffer:string;
begin
    buffer := Chr($02);
    TransmitCommand(buffer, 1, $30, $17);
    Result := atoi2(Rxbuf + 3);
end;

function  TWMDCCClient.GetSystemBitRate:integer; //3X.17
var buffer:string;
begin
    buffer := Chr($04);
    TransmitCommand(buffer, 1, $30, $17);
    Result := atoi(Rxbuf + 3);
end;

function  TWMDCCClient.GetVideoBitRate:integer;  //3X.17
var buffer:string;
begin
    buffer := Chr($04);
    TransmitCommand(buffer, 1, $30, $17);
    Result := atoi(Rxbuf + 7);
end;

function  TWMDCCClient.GetAudioBitRate:SmallInt; //3X.17
var buffer:string;
begin
    buffer := Chr($04);
    TransmitCommand(buffer, 1, $30, $17);
    Result := atoi(Rxbuf + 11);
end;

function  TWMDCCClient.GetVideoStandard:Byte; //3X.17
var buffer:string;
begin
    buffer := Chr($20);
    TransmitCommand(buffer, 1, $30, $17);
    Result := atoi(Rxbuf + 3);
end;

function TWMDCCClient.GetHorizontal:SmallInt; //3X.17
var buffer:string;
begin
    buffer := Chr($20);
    TransmitCommand(buffer, 1, $30, $17);
    Result := atoi2(Rxbuf + 4);
end;

function TWMDCCClient.GetVertical:SmallInt; //3X.17
var buffer:string;
begin
    buffer := Chr($20);
    TransmitCommand(buffer, 1, $30, $17);
    Result := atoi2(Rxbuf + 6);
end;

function TWMDCCClient.GetClosedCaption:SmallInt; //3X.17
var buffer:string;
begin
    buffer := Chr($40);
    TransmitCommand(buffer, 1, $30, $17);
    Result := atoi2(Rxbuf + 3);
end;

function TWMDCCClient.GetIDsAdded(var s:array of string):pchar; //3X.18
var i, j:integer;
begin
     if TransmitCommand('', 0, $30, $18) = $0 then   exit;
     nMovieNO := atoi2(RxBuf + 2);
     Result := RxBuf + 4;
     For i := 1 to 10 do begin
        if nMovieNo < i then break;
        s[i] := '';
        For j := 0 to 7 do
            s[i] := s[i] + Result[(i - 1)*8 + j];
     end;
end;

function TWMDCCClient.GetIDsDeleted(var s:array of string):pchar; //3X.19
var i, j:integer;
begin
     if TransmitCommand('', 0, $30, $19) = $0 then   exit;
     nMovieNO := atoi2(RxBuf + 2);
     Result := RxBuf + 4;
     For i := 1 to 10 do begin
        if nMovieNo < i then break;
        s[i] := '';
        For j := 0 to 7 do
            s[i] := s[i] + Result[(i - 1)*8 + j];
     end;

end;

function TWMDCCClient.GetDecoderSettings(value:Byte):Byte; //3X.23
var buffer:string;
begin
    buffer := Chr($20);
    TransmitCommand('', 0, $30, $23);
    Result := Ord(Rxbuf[3]);
end;

Procedure TWMDCCClient.GetIDByteCount(value:string; var IdByte:array of integer); //3X.71
var buffer:string;
    i:integer;
begin
    buffer := value;
    for i := length(value) to 7 do
        buffer := buffer + #0;
    TransmitCommand(buffer, 8, $30, $71);
    IdByte[0] := atoi(Rxbuf + 3);
    IdByte[1] := atoi(Rxbuf + 7);
end;

function TWMDCCClient.GetAutoStop:Byte; //3X.75
begin
     TransmitCommand('', 0, $30, $75);
     Result := Ord(Rxbuf[2]);
end;

function  TWMDCCClient.GetDropFrame:Byte; //3X.76
begin
     TransmitCommand('', 0, $30, $76);
     Result := Ord(Rxbuf[2]);
end;

function TWMDCCClient.GetAudioCue:SmallInt; //3X.77
begin
     TransmitCommand('', 0, $30, $77);
     Result := atoi2(Rxbuf + 2);
end;

function TWMDCCClient.GetVideoStd:Byte; //3X.78
begin
     TransmitCommand('', 0, $30, $78);
     Result := Ord(Rxbuf[2]);
end;

function  TWMDCCClient.GetGenLockMode:Byte; //3x.79
begin
     TransmitCommand('', 0, $30, $79);
     Result := Ord(Rxbuf[2]);
end;

procedure TWMDCCClient.GetSubCarrier(var SubCarrier:array of SmallInt); //3X.7A
begin
     TransmitCommand('', 0, $30, $7A);
     SubCarrier[0] := atoi2(Rxbuf + 2);
     SubCarrier[1] := atoi2(Rxbuf + 4);
end;

function  TWMDCCClient.GetHorizontalSync:Byte; //3X.7B
begin
     TransmitCommand('', 0, $30, $7B);
     Result := Ord(Rxbuf[2]);
end;

function  TWMDCCClient.GetVerticalSync:Byte; //3X.7C
begin
     TransmitCommand('', 0, $30, $7C);
     Result := Ord(Rxbuf[2]);
end;

procedure TWMDCCClient.GetDiskStorage(var Dsize:array of Integer); //3X.7D
begin
     TransmitCommand('', 0, $30, $7D);
     DSize[0] := atoi(Rxbuf + 2);
     DSize[1] := atoi(Rxbuf + 6);
end;

function TWMDCCClient.GetProtocol:Byte;
begin
    TransmitCommand('', 0, $30, $7E);
    Result := Byte(Ord(Rxbuf[2]));
end;

function TWMDCCClient.GetAudioLevel(value:Byte):integer;
var buffer:string;
begin
    buffer := chr(value);
    TransmitCommand(buffer, 1, $30, $7F);
    Result := Ord(Rxbuf[3]);
end;

//
//
// System Control
//
//

function  TWMDCCClient.GetDeviceType:SmallInt; //0X.11
begin
     TransmitCommand('', 0, $00, $11);
     Result := atoi(Rxbuf + 2);
end;

procedure TWMDCCClient.ArchiveDelete(value:string); //0X.14
var buffer:string;
    i:integer;
begin
    buffer := value;
    for i := length(value) to 7 do
        buffer := buffer + #0;
    TransmitCommand(buffer, 8, $00, $14);
end;

procedure TWMDCCClient.DeleteProtect(value:string); //0X.15
var buffer:string;
    i:integer;
begin
    buffer := value;
    for i := length(value) to 7 do
        buffer := buffer + #0;
    TransmitCommand(buffer, 8, $00, $15);
end;

procedure TWMDCCClient.DeleteUnProtect(value:string); //0X.16
var buffer:string;
    i:integer;
begin
    buffer := value;
    for i := length(value) to 7 do
        buffer := buffer + #0;
    TransmitCommand(buffer, 8, $00, $16);
end;

end.
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                