// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMVikinX.pas' rev: 24.00 (Windows)

#ifndef WmvikinxHPP
#define WmvikinxHPP

#pragma delphiheader begin
#pragma option push
#pragma option -w-      // All warnings off
#pragma option -Vx      // Zero-length empty class member 
#pragma pack(push,8)
#include <System.hpp>	// Pascal unit
#include <SysInit.hpp>	// Pascal unit
#include <Winapi.Windows.hpp>	// Pascal unit
#include <Winapi.Messages.hpp>	// Pascal unit
#include <System.SysUtils.hpp>	// Pascal unit
#include <System.Classes.hpp>	// Pascal unit
#include <Vcl.Graphics.hpp>	// Pascal unit
#include <Vcl.Controls.hpp>	// Pascal unit
#include <Vcl.Forms.hpp>	// Pascal unit
#include <Vcl.Dialogs.hpp>	// Pascal unit
#include <System.SyncObjs.hpp>	// Pascal unit
#include <WMSerial.hpp>	// Pascal unit

//-- user supplied -----------------------------------------------------------

namespace Wmvikinx
{
//-- type declarations -------------------------------------------------------
struct DECLSPEC_DRECORD TMatrix
{
public:
	int Level;
	int XptOut;
	int XptIn;
};


typedef TMatrix *PMatrix;

enum DECLSPEC_DENUM TRouterFormat : unsigned char { rfAnalogueVideo, rfSDSdiVideo, rfHDSdiVideo, rfAnalogueAudio = 8, rfAESAudio, rf422Ported = 16, rf422Oriented };

class DELPHICLASS TWMVikinX;
class PASCALIMPLEMENTATION TWMVikinX : public Wmserial::TWMSerial
{
	typedef Wmserial::TWMSerial inherited;
	
private:
	System::UnicodeString FCaption;
	System::Word FDeviceID;
	System::Word FLevelCount;
	System::Word FXptOutCount;
	System::Classes::TList* FAudioMatrix;
	System::Classes::TList* FVideoMatrix;
	System::Syncobjs::TCriticalSection* FCriticalSection;
	int __fastcall GetAudioXptInput(int ALevel, int AXptOut);
	int __fastcall GetVideoXptInput(int ALevel, int AXptOut);
	void __fastcall SetCaption(System::UnicodeString AValue);
	void __fastcall SetDeviceID(System::Word AValue);
	void __fastcall SetLevelCount(System::Word AValue);
	void __fastcall SetXptOutCount(System::Word AValue);
	void __fastcall SetAudioXptInput(int ALevel, int AXptOut, int AXptIn);
	void __fastcall SetVideoXptInput(int ALevel, int AXptOut, int AXptIn);
	void __fastcall ClearAudioMatrix(void);
	void __fastcall ClearVideoMatrix(void);
	int __fastcall SendCommand(System::Byte Cmd, System::UnicodeString DataBuf, int DataSize);
	
protected:
	virtual void __fastcall DataEvent(void);
	
public:
	__fastcall virtual TWMVikinX(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMVikinX(void);
	int __fastcall TransmitCommand(System::Byte Cmd, System::UnicodeString DataBuf, int DataSize);
	int __fastcall SetAudioXPoint(System::Byte Address, System::Byte &Output, System::Byte &Input);
	int __fastcall SetVideoXPoint(System::Byte Address, System::Byte Output, System::Byte Input);
	int __fastcall GetXPointStatus(System::Byte Address);
	int __fastcall GetAudioXPoint(System::Byte Address, System::Byte &Output, System::Byte &Input);
	int __fastcall GetVideoXPoint(System::Byte Address, System::Byte &Output, System::Byte &Input);
	int __fastcall OutputLocking(System::Byte Address, System::Byte Output, System::Byte Ack, System::Byte Request, System::Byte AV, bool &Lock);
	int __fastcall RouterRequest(System::Byte Address, System::Byte DataType, System::Byte AV, System::Byte &HighInput, System::Byte &HighOutput, System::Byte &Disconnect, TRouterFormat &Format);
	__property int AudioMatrix[int ALevel][int AXptOut] = {read=GetAudioXptInput, write=SetAudioXptInput};
	__property int VideoMatrix[int ALevel][int AXptOut] = {read=GetVideoXptInput, write=SetVideoXptInput};
	
__published:
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property System::Word DeviceID = {read=FDeviceID, write=SetDeviceID, nodefault};
	__property System::Word LevelCount = {read=FLevelCount, write=SetLevelCount, nodefault};
	__property System::Word XptOutCount = {read=FXptOutCount, write=SetXptOutCount, nodefault};
};


//-- var, const, procedure ---------------------------------------------------
}	/* namespace Wmvikinx */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMVIKINX)
using namespace Wmvikinx;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmvikinxHPP
