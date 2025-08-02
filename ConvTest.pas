unit ConvTest;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, WMSerial, StdCtrls;

type
  TForm1 = class(TForm)
    Button1: TButton;
    procedure Button1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.Button1Click(Sender: TObject);
var
  Temp: String;
begin
//  ShowMessage(IntToStr(PCharToIntR(PChar(IntToPCharR(1)))));

//  ShowMessage(IntToStr(PCharToInt(Chr($01) + Chr($00) + Chr($00) + Chr($00))));
//  ShowMessage(IntToStr(PCharToInt3(Chr($01) + Chr($00) + Chr($00))));
//  ShowMessage(IntToStr(PCharToInt2(Chr($01) + Chr($00))));

//  ShowMessage(IntToPCharR3(1));
//  ShowMessage(IntToStr(PCharToIntR3(Chr($00) + Chr($00) + Chr($01))));
//  ShowMessage(IntToStr(PCharToIntR2(Chr($00) + Chr($01))));
//  ShowMessage(IntToStr(PCharToIntR1(Chr($01))));

//  Temp := IntToPChar(1);
//  ShowMessage(IntToHex(Ord(Temp[1]), 2) + IntToHex(Ord(Temp[2]), 2) + IntToHex(Ord(Temp[3]), 2) + IntToHex(Ord(Temp[4]), 2));
//  Temp := IntToPChar3(1);
//  ShowMessage(IntToHex(Ord(Temp[1]), 2) + IntToHex(Ord(Temp[2]), 2) + IntToHex(Ord(Temp[3]), 2));

//  Temp := IntToPCharR(1);
//  ShowMessage(IntToHex(Ord(Temp[1]), 2) + IntToHex(Ord(Temp[2]), 2) + IntToHex(Ord(Temp[3]), 2) + IntToHex(Ord(Temp[4]), 2));
//  Temp := IntToPCharR3(1);
//  ShowMessage(IntToHex(Ord(Temp[1]), 2) + IntToHex(Ord(Temp[2]), 2) + IntToHex(Ord(Temp[3]), 2));
//  Temp := IntToPCharR2(1);
//  ShowMessage(IntToHex(Ord(Temp[1]), 2) + IntToHex(Ord(Temp[2]), 2));

//  ShowMessage(IntToStr(PCharToWord(Chr($01) + Chr($00))));
//  ShowMessage(IntToStr(PCharToWordR(Chr($00) + Chr($01))));

//  Temp := WordToPChar(1);
//  ShowMessage(IntToHex(Ord(Temp[1]), 2) + IntToHex(Ord(Temp[2]), 2));
//  Temp := WordToPCharR(1);
//  ShowMessage(IntToHex(Ord(Temp[1]), 2) + IntToHex(Ord(Temp[2]), 2));

//  ShowMessage(IntToStr(PCharToIntR3(Chr($D8) + Chr($00) + Chr($00))));
//  ShowMessage(IntToHex(14155776, 3));
//  Temp := IntToPCharR3(14155776);
//  ShowMessage(IntToHex(Ord(Temp[1]), 2) + IntToHex(Ord(Temp[2]), 2) + IntToHex(Ord(Temp[3]), 2));
//  ShowMessage(IntToHex(Ord(Chr(127)), 2));
  ShowMessage(WordToPChar($0101));
end;

end.
