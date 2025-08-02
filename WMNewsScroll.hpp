// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMNewsScroll.pas' rev: 24.00 (Windows)

#ifndef WmnewsscrollHPP
#define WmnewsscrollHPP

#pragma delphiheader begin
#pragma option push
#pragma option -w-      // All warnings off
#pragma option -Vx      // Zero-length empty class member 
#pragma pack(push,8)
#include <System.hpp>	// Pascal unit
#include <SysInit.hpp>	// Pascal unit
#include <Vcl.Forms.hpp>	// Pascal unit
#include <Winapi.Windows.hpp>	// Pascal unit
#include <Winapi.Messages.hpp>	// Pascal unit
#include <System.SysUtils.hpp>	// Pascal unit
#include <System.Classes.hpp>	// Pascal unit
#include <WMSerial.hpp>	// Pascal unit
#include <System.SyncObjs.hpp>	// Pascal unit
#include <Vcl.Dialogs.hpp>	// Pascal unit

//-- user supplied -----------------------------------------------------------

namespace Wmnewsscroll
{
//-- type declarations -------------------------------------------------------
enum DECLSPEC_DENUM TLocType : unsigned char { ltBottom, ltTop };

enum DECLSPEC_DENUM TLoopMode : unsigned char { lmInterval, lmDelay, lmNoLoop };

enum DECLSPEC_DENUM TScrollMode : unsigned char { smCount, smTime };

struct DECLSPEC_DRECORD TPortStatus
{
public:
	bool Play;
	bool Scroll1;
	bool Scroll1Cue;
	bool Logo1;
	bool Logo1Cue;
	bool Logo2;
	bool Logo2Cue;
	bool Clock;
	bool ClockCue;
	bool Title;
	bool TitleCue;
	bool Grtade;
	bool GrtadeCue;
	bool Cut;
	bool CutCue;
	bool AutoScroll1;
	bool Box;
	bool BoxCue;
	System::Byte Scroll1Speed;
	TLoopMode AutoScroll1LoopMode;
	TScrollMode AutoScroll1Mode;
	System::Word AutoScroll1MinInterval;
	System::Byte AutoScroll1SecInterval;
	System::Word AutoScroll1MinDelay;
	System::Byte AutoScroll1SecDelay;
	System::Word AutoScroll1Count;
	System::Word AutoScroll1MinTerm;
	System::Byte AutoScroll1SecTerm;
	TScrollMode AutoScroll1AllMode;
	System::Byte AutoScroll1AllCount;
	System::Byte AutoScroll1AllHourTerm;
	System::Byte AutoScroll1AllMinTerm;
	System::Byte AutoScroll1AllSecTerm;
	bool AutoScroll1AllFinish;
	bool Scheduller;
	bool Scroll2;
	bool Scroll2Cue;
	System::Byte Scroll2Speed;
	bool AutoScroll2;
	TLoopMode AutoScroll2LoopMode;
	TScrollMode AutoScroll2Mode;
	System::Word AutoScroll2MinInterval;
	System::Byte AutoScroll2SecInterval;
	System::Word AutoScroll2MinDelay;
	System::Byte AutoScroll2SecDelay;
	System::Word AutoScroll2Count;
	System::Word AutoScroll2MinTerm;
	System::Byte AutoScroll2SecTerm;
	TScrollMode AutoScroll2AllMode;
	System::Byte AutoScroll2AllCount;
	System::Byte AutoScroll2AllHourTerm;
	System::Byte AutoScroll2AllMinTerm;
	System::Byte AutoScroll2AllSecTerm;
	bool AutoScroll2AllFinish;
	bool Scroll1Pause;
	bool Scroll2Pause;
	bool Scroll1Standup;
	bool Scroll2Standup;
	bool Scroll1Play1;
	bool Scroll2Play1;
	bool Scroll1Mask;
	bool Scroll2Mask;
	TLocType ScrollLoc;
	bool ScrollMoveEnabled;
	TLocType BoxLoc;
};


class DELPHICLASS TWMNewsScroll;
class PASCALIMPLEMENTATION TWMNewsScroll : public Wmserial::TWMSerial
{
	typedef Wmserial::TWMSerial inherited;
	
private:
	System::UnicodeString FCaption;
	System::Word FDeviceID;
	System::Syncobjs::TCriticalSection* FCriticalSection;
	void __fastcall SetCaption(System::UnicodeString AValue);
	void __fastcall SetDeviceID(System::Word AValue);
	int __fastcall SendCommand(System::Byte Cmd, System::UnicodeString DataBuf, int DataSize);
	
protected:
	virtual void __fastcall DataEvent(void);
	
public:
	__fastcall virtual TWMNewsScroll(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMNewsScroll(void);
	bool __fastcall CheckSum(System::AnsiString AValue);
	int __fastcall TransmitCommand(System::Byte Cmd, System::UnicodeString DataBuf, int DataSize);
	int __fastcall TransmitResponse(System::Byte Cmd, System::UnicodeString DataBuf, int DataSize);
	int __fastcall ConnectNewsScroll(void);
	int __fastcall DisconnectNewsScroll(void);
	int __fastcall GetPortStatus(TPortStatus &PortStatus);
	int __fastcall SetCutTemplete(System::UnicodeString TempleteName);
	int __fastcall SetScroll1Templete(System::UnicodeString TempleteName);
	int __fastcall SetScroll2Templete(System::UnicodeString TempleteName);
	int __fastcall Play(void);
	int __fastcall Stop(void);
	int __fastcall SetScroll1(bool Value);
	int __fastcall SetLogo1(bool Value);
	int __fastcall SetLogo2(bool Value);
	int __fastcall SetColck(bool Value);
	int __fastcall SetTitle(bool Value);
	int __fastcall SetGrade(bool Value);
	int __fastcall SetAutoScroll1(bool Value);
	int __fastcall SetAutoScroll1Mode(TScrollMode ScrollMode, System::Word Minute, System::Word Count, System::Word Term);
	int __fastcall SetBox(bool Value);
	int __fastcall SetScroll1Speed(System::Byte Speed);
	int __fastcall SetScheduller(bool Value);
	int __fastcall SetScroll1Pause(bool Value);
	int __fastcall SetScroll1Standup(bool Value);
	int __fastcall PlayScroll1One(bool Pause);
	int __fastcall SetScroll1Data(System::UnicodeString FileName);
	int __fastcall SetScroll1Mask(bool Value);
	int __fastcall SetTitleData(System::UnicodeString Data);
	int __fastcall SetScroll2(bool Value);
	int __fastcall SetAutoScroll2(bool Value);
	int __fastcall SetAutoScroll2Mode(TScrollMode ScrollMode, System::Word Minute, System::Word Count, System::Word Term);
	int __fastcall SetScroll2Speed(System::Byte Speed);
	int __fastcall SetScroll2Pause(bool Value);
	int __fastcall SetScroll2Standup(bool Value);
	int __fastcall PlayScroll2One(bool Pause);
	int __fastcall SetScroll2Data(System::UnicodeString FileName);
	int __fastcall SetScroll2Mask(bool Value);
	int __fastcall SetLogFile1(System::UnicodeString LogoFileName);
	int __fastcall SetLogFile2(System::UnicodeString LogoFileName);
	int __fastcall SetGradeFile(System::UnicodeString GradeFileName);
	int __fastcall SetColockFile(System::UnicodeString ColockFileName);
	int __fastcall SetBoxFile(System::UnicodeString BoxFileName);
	int __fastcall PlayCut(void);
	int __fastcall StopCut(void);
	int __fastcall SetScrollLocType(TLocType LocType, bool &ScrollMoveEnabled);
	int __fastcall SetBoxLocType(TLocType LocType);
	int __fastcall PlayCutAll(void);
	
__published:
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property System::Word DeviceID = {read=FDeviceID, write=SetDeviceID, nodefault};
};


//-- var, const, procedure ---------------------------------------------------
static const System::Int8 NEWSSCROLL_NAK_UNDEFINED = System::Int8(0x1);
static const System::Int8 NEWSSCROLL_NAK_SYNTAX = System::Int8(0x2);
static const System::Int8 NEWSSCROLL_NAK_CHECKSUM = System::Int8(0x4);
static const System::Int8 NEWSSCROLL_NAK_PARITY = System::Int8(0x10);
static const System::Int8 NEWSSCROLL_NAK_OVERRUN = System::Int8(0x20);
static const System::Int8 NEWSSCROLL_NAK_FRAMING = System::Int8(0x40);
static const System::Byte NEWSSCROLL_NAK_TIMEOUT = System::Byte(0x80);
}	/* namespace Wmnewsscroll */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMNEWSSCROLL)
using namespace Wmnewsscroll;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmnewsscrollHPP
