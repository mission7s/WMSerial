// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMGVGRNP.pas' rev: 24.00 (Windows)

#ifndef WmgvgrnpHPP
#define WmgvgrnpHPP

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

namespace Wmgvgrnp
{
//-- type declarations -------------------------------------------------------
struct DECLSPEC_DRECORD TMatrix
{
public:
	int Level;
	int XptOut;
	int XptIn;
	bool Protect;
};


typedef TMatrix *PMatrix;

enum DECLSPEC_DENUM TRouterFormat : unsigned char { rfAnalogueVideo, rfSDSdiVideo, rfHDSdiVideo, rfAnalogueAudio = 8, rfAESAudio, rf422Ported = 16, rf422Oriented };

class DELPHICLASS TWMGVGRNP;
class PASCALIMPLEMENTATION TWMGVGRNP : public Wmserial::TWMSerial
{
	typedef Wmserial::TWMSerial inherited;
	
private:
	System::UnicodeString FCaption;
	System::Word FDeviceID;
	System::UnicodeString FLastCmd;
	int FLastDataSize;
	System::Word FLevelCount;
	System::Word FXptOutCount;
	System::Classes::TList* FMatrixList;
	System::Syncobjs::TCriticalSection* FCriticalSection;
	int __fastcall GetXptInput(int ALevel, int AXptOut);
	bool __fastcall GetProtected(int ALevel, int AXptOut);
	void __fastcall SetCaption(System::UnicodeString AValue);
	void __fastcall SetDeviceID(System::Word AValue);
	void __fastcall SetLevelCount(System::Word AValue);
	void __fastcall SetXptOutCount(System::Word AValue);
	void __fastcall SetXptInput(int ALevel, int AXptOut, int AXptIn);
	void __fastcall SetProtected(int ALevel, int AXptOut, bool AProtected);
	void __fastcall ClearMatrixList(void);
	int __fastcall SendCommand(System::UnicodeString Cmd, System::UnicodeString DataBuf, int DataSize);
	
protected:
	virtual void __fastcall DataEvent(void);
	
public:
	__fastcall virtual TWMGVGRNP(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMGVGRNP(void);
	int __fastcall TransmitCommand(System::UnicodeString Cmd, System::UnicodeString DataBuf, int DataSize);
	int __fastcall TakeInput(int Output, int Input, int Level = 0xffffffff);
	int __fastcall DisplayInputsInUse(int OutputFrom = 0xffffffff, int OutputTo = 0xffffffff, int Level = 0xffffffff);
	int __fastcall DisplayProtectedOutputs(int Output = 0xffffffff);
	int __fastcall SetProtectedOutputs(int Output);
	int __fastcall ClearProtectedOutputs(int Output);
	__property int MatrixXpt[int ALevel][int AXptOut] = {read=GetXptInput, write=SetXptInput};
	__property bool MatrixProtected[int ALevel][int AXptOut] = {read=GetProtected, write=SetProtected};
	
__published:
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property System::Word DeviceID = {read=FDeviceID, write=SetDeviceID, nodefault};
	__property System::Word LevelCount = {read=FLevelCount, write=SetLevelCount, nodefault};
	__property System::Word XptOutCount = {read=FXptOutCount, write=SetXptOutCount, nodefault};
};


//-- var, const, procedure ---------------------------------------------------
static const System::Int8 GVGRNP_NAK_UNRECOGNIZED_COMMAND = System::Int8(0x1);
static const System::Int8 GVGRNP_NAK_OUTPUT_BIG_INVALID_FORMAT = System::Int8(0x2);
static const System::Int8 GVGRNP_NAK_LEVEL_BIG_INVALID_FORMAT = System::Int8(0x4);
static const System::Int8 GVGRNP_NAK_INPUT_BIG_INVALID_FORMAT = System::Int8(0x7);
static const System::Int8 GVGRNP_NAK_OUTPUT_NUMBER_REQUIRED = System::Int8(0x12);
static const System::Int8 GVGRNP_NAK_INPUT_NUMBER_REQUIRED = System::Int8(0x13);
static const System::Int8 GVGRNP_NAK_OUTPUT_PROTECTED = System::Int8(0x75);
}	/* namespace Wmgvgrnp */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMGVGRNP)
using namespace Wmgvgrnp;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmgvgrnpHPP
