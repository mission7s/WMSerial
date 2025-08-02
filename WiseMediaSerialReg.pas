unit WiseMediaSerialReg;

interface

uses SysUtils, Classes, Dialogs,
{$IFDEF WIN32}
  DesignIntf, DesignEditors,
{$ENDIF}
  TypInfo, Forms,
  Controls, Registry, Windows, ShlObj, WMSerial, WMDCCTools, WMDCCPinnacle,
  WMDCCSonyVCR, WMDCCOtariReel, WMDCCMatrox, WMDCCNewsScroll, WMDCCLouth, WMClient,
  WMPinnacle, WMSonyVCR, WMOtariReel, WMMatrox, WMNewsScroll, WMLocal,
  WMLouth, WMGVGM2100, WMVikinX, WMGVGRNP, WMLyric, WMIStore, WMNVision,
  WMIconLogo;

procedure Register;

implementation

{$IFDEF WIN32}
{ TComPortProperty }

type
  TComPortProperty = class(TIntegerProperty)
  private
    FComPortNames: TStringList;
  protected
    function ValidateComPort(ComPort: PChar): Boolean; virtual;
    procedure GetComPortNames(List: TStrings; OnlyAvail: Boolean = False); virtual;
  public
    constructor Create(const ADesigner: IDesigner; APropCount: Integer); override;
    destructor Destroy; override;

    function GetAttributes: TPropertyAttributes; override;
    function GetValue: string; override;
    procedure GetValues(Proc: TGetStrProc); override;
    procedure SetValue(const Value: string); override;
  end;

constructor TComPortProperty.Create(const ADesigner: IDesigner;
  APropCount: Integer);
begin
  inherited Create(ADesigner, APropCount);
  FComportNames := TStringList.Create;
  GetComPortNames(FComportNames);
end;

destructor TComPortProperty.Destroy;
begin
  if FComportNames <> nil then FComportNames.Free;
end;

function TComPortProperty.ValidateComPort(ComPort: PChar): Boolean;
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

procedure TComPortProperty.GetComPortNames(List: TStrings; OnlyAvail: Boolean = False);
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

function TComPortProperty.GetAttributes: TPropertyAttributes;
begin
  Result := [paMultiSelect, paValueList, paSortList, paRevertable];
end;

function TComPortProperty.GetValue: string;
var
  ComPortName: String;
begin
  ComPortName := Format('COM%d', [GetOrdValue]);
  if FComPortNames.IndexOf(ComPortName) >= 0 then
    Result := ComPortName;
end;

procedure TComPortProperty.GetValues(Proc: TGetStrProc);
var
  I: Integer;
begin
  for I := 0 to FComportNames.Count - 1 do Proc(FComportNames[I]);
end;

procedure TComPortProperty.SetValue(const Value: string);
var
  NewValue: Longint;
begin
  if FComPortNames.IndexOf(Value) >= 0 then
  begin
    NewValue := StrToInt(Copy(Value, 4, Length(Value)));
    SetOrdValue(NewValue);
  end
  else inherited SetValue(Value);
end;

{ TLogPathProperty }

type
  TLogPathProperty = class(TStringProperty)
  protected
    function SelectFolderDlg(DlgHandle: THandle; DlgTitle: PChar; FolderName: WideString): WideString;
  public
    procedure Edit; override;
    function GetAttributes: TPropertyAttributes; override;
  end;

var
  InitFolder: WideString;

function BrowseCallBackProc(Wnd: HWND; uMsg: UINT; lParam: LPARAM; dwData: LPARAM): Integer; stdcall;
begin
  if (uMsg = BFFM_INITIALIZED) then
  // 다이얼로그가 막 초기화 되었을때
  begin
    // 초기 폴더를 지정
    // 두번째 인자로 True를 넣으면 세번째 인자가 디렉토리라는 뜻이고,
    // 두번째 인자로 False를 넣으면 세번째 인자가 PIDL이라는 뜻입니다.
    SendMessage(Wnd, BFFM_SETSELECTION, Longint(true), Longint(Pointer(InitFolder)));
//    Result := 0;
  end;
  Result := 0;
end;

function TLogPathProperty.SelectFolderDlg(DlgHandle: THandle; DlgTitle: PChar; FolderName: WideString): WideString;
var
  BrowseInfo: TBrowseInfo;
  PIDL: PItemIDList;
  DisplayName: array[0..MAX_PATH] of Char;
begin
  Result := FolderName;

  InitFolder := FolderName;

  FillChar(BrowseInfo, SizeOf(BrowseInfo), #0);
  BrowseInfo.hwndOwner := DlgHandle;
  BrowseInfo.pszDisplayName := @DisplayName[0];
  BrowseInfo.lpfn := BrowseCallBackProc;
  BrowseInfo.lpszTitle := DlgTitle;
  BrowseInfo.ulFlags := BIF_RETURNONLYFSDIRS;
  PIDL := SHBrowseForFolder(BrowseInfo);
  if Assigned(PIDL) then
  begin
    if SHGetPathFromIDList(PIDL, DisplayName) then
    begin
      Result := StrPas(DisplayName);
    end;
  end;
end;

procedure TLogPathProperty.Edit;
var
  FolderName: WideString;
begin
  FolderName := SelectFolderDlg(Application.Handle, 'Select Log Folder', GetValue);

  if GetValue <> FolderName then SetValue(FolderName);
end;

function TLogPathProperty.GetAttributes: TPropertyAttributes;
begin
  Result := [paDialog {$IFDEF WIN32}, paRevertable {$ENDIF}];
end;
{$ENDIF}

procedure Register;
begin
  RegisterComponents('Wise Midea Serial', [TWMSerial,
                                           TWMDCCSerial, TWMDCCPinnacle, TWMDCCSonyVCR, TWMDCCOtariReel, TWMDCCMatrox, TWMDCCNewsScroll, TWMDCCLouth,
                                           TWMClient, TWMPinnacle, TWMLouth, TWMSonyVCR, TWMOtariReel, TWMMatrox, TWMNewsScroll, TWMLocal,
                                           TWMGVGM2100, TWMVikinX, TWMGVGRNP, TWMLyric, TWMIStore, TWMNVision,
                                           TWMIconLogo]);
{$IFDEF WIN32}
  RegisterPropertyEditor(TypeInfo(Integer), TWMSerial, 'ComPort', TComPortProperty);
  RegisterPropertyEditor(TypeInfo(String), TWMSerial, 'LogPath', TLogPathProperty);
{$ENDIF}
end;

end.
