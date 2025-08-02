// CodeGear C++Builder
// Copyright (c) 1995, 2012 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMGVGM2100.pas' rev: 24.00 (Windows)

#ifndef Wmgvgm2100HPP
#define Wmgvgm2100HPP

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

namespace Wmgvgm2100
{
//-- type declarations -------------------------------------------------------
enum DECLSPEC_DENUM TNextType : unsigned char { ntUnKnown, ntBackground, ntKey, ntBoth };

struct DECLSPEC_DRECORD TTriggerMod
{
public:
	bool StartVideo;
	bool StartAudio;
	bool InhibitStartRelays;
	bool ZeroPreroll;
};


enum DECLSPEC_DENUM TTransitionType : unsigned char { ttUnKnown, ttTake, ttFadeFade, ttTakeFade, ttMix, ttFadeTake, ttWipe };

enum DECLSPEC_DENUM TRateType : unsigned char { rtRate, rtSlow, rtMidium, rtFast, rtNoRate };

enum DECLSPEC_DENUM TVideoStatus : unsigned char { vsUnKnown, vsQuiescent, vsPreroll, vsTransitional, vsFadingToBlack, vsFadingFromBlack, vsInBlack };

enum DECLSPEC_DENUM TAudioStatus : unsigned char { asUnKnown, asQuiescent, asPreroll, asTransitional, asFadingToSilent, asFadingFromSilent, asInSilent };

enum DECLSPEC_DENUM THoldType : unsigned char { htHoldOff, htHoldOn };

struct DECLSPEC_DRECORD TBusType
{
public:
	bool ProgramBus;
	bool PresetBus;
	bool AudioProcessor1;
	bool AudioProcessor2;
	bool AudioProcessor3;
	bool AudioProcessor4;
	bool Aux1;
	bool Aux2;
	bool Aux3;
	bool Aux4;
};


enum DECLSPEC_DENUM TBreakAway : unsigned char { baUnKnown, baBreakVideo, baBreakAudio };

enum DECLSPEC_DENUM TSqueezeBack : unsigned char { sbNoChange, sbUpperRight, sbUpperLeft, sbLowerRight, sbLowerLeft };

enum DECLSPEC_DENUM TAudioMode : unsigned char { amNoChange, amStereo, amLeftMono, amRightMono };

enum DECLSPEC_DENUM TPhaseReverse : unsigned char { prNomal, prPhaseReverse };

enum DECLSPEC_DENUM TWipePattern : unsigned char { wpVertical, wpHorizental = 16, wpBottom = 4, wpTop = 20 };

struct DECLSPEC_DRECORD TKeyerSelect
{
public:
	bool Keyer1;
	bool Keyer2;
	bool Keyer3;
	bool Keyer4;
	bool SqueezeBack;
};


enum DECLSPEC_DENUM TKeyerStatus : unsigned char { ksOffAir, ksOnAir };

enum DECLSPEC_DENUM TErrorCode : unsigned char { ecNoError, ecCheckSumError, ecCommandError, ecBitFieldError, ecSelectionError, ecRangeError, ecFeatureError, ecInstallError, ecInternalError, ecAutoDisabled, ecOtherError };

enum DECLSPEC_DENUM TExternalMode : unsigned char { emSelf, emExternal };

enum DECLSPEC_DENUM TVideoMode : unsigned char { vmMatte, vmVideo = 0x2 };

enum DECLSPEC_DENUM TLinearMode : unsigned char { lmLinear, lmLuminance = 0x10 };

struct DECLSPEC_DRECORD TKeyModifier
{
public:
	TExternalMode ExternalMode;
	TVideoMode VideoMode;
	bool Boder;
	bool Shadow;
	TLinearMode LinearMode;
};


struct DECLSPEC_DRECORD TAllStopOption
{
public:
	bool CutToFinal;
	bool SetToBackground;
	bool AllRemoved;
	bool ChangeProgramAndBlack;
};


struct DECLSPEC_DRECORD TKeyStatus
{
public:
	TKeyerStatus Keyer1;
	TKeyerStatus Keyer2;
	TKeyerStatus Keyer3;
	TKeyerStatus Keyer4;
	TKeyerStatus SqueezeBack;
};


typedef void __fastcall (__closure *TOnConnectChanged)(System::Classes::TComponent* Sender, bool AConnected);

typedef void __fastcall (__closure *TOnStatusChanged)(System::Classes::TComponent* Sender, TKeyStatus &AKeyStatus);

class DELPHICLASS TWMGVGM2100;
class DELPHICLASS TStatusThread;
class PASCALIMPLEMENTATION TWMGVGM2100 : public Wmserial::TWMSerial
{
	typedef Wmserial::TWMSerial inherited;
	
private:
	TStatusThread* FStatusThread;
	System::UnicodeString FCaption;
	System::Word FDeviceID;
	System::Syncobjs::TCriticalSection* FCriticalSection;
	TKeyStatus FKeyStatus;
	bool FConnected;
	bool FAutoStatus;
	TOnConnectChanged FOnConnectChanged;
	TOnStatusChanged FOnStatusChanged;
	void __fastcall SetCaption(System::UnicodeString AValue);
	void __fastcall SetDeviceID(System::Word AValue);
	void __fastcall SetAutoStatus(bool AValue);
	int __fastcall SendCommand(System::Byte CommandClass, System::Byte CommandType, System::UnicodeString DataBuf, int DataSize);
	
protected:
	virtual void __fastcall DataEvent(void);
	
public:
	__fastcall virtual TWMGVGM2100(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMGVGM2100(void);
	bool __fastcall CheckSum(System::AnsiString AValue);
	int __fastcall TransmitStatus(System::Byte CommandClass, System::Byte CommandType, System::UnicodeString DataBuf, int DataSize);
	int __fastcall TransmitCommand(System::Byte CommandClass, System::Byte CommandType, System::UnicodeString DataBuf, int DataSize);
	System::UnicodeString __fastcall ConvertTC(System::UnicodeString TC, bool DecementDisplay);
	int __fastcall SetTxNext(TNextType Next);
	int __fastcall GetTxNext(TNextType &Next);
	int __fastcall SetTxStart(TTriggerMod Trigger);
	int __fastcall SetTxType(TTransitionType Transition);
	int __fastcall GetTxType(TTransitionType &Transition);
	int __fastcall SetTxRate(TRateType RateType, System::Word Rate);
	int __fastcall GetTxRate(TRateType &RateType, System::Word &Rate);
	int __fastcall GetTxStat(TVideoStatus &VideoStatus, TAudioStatus &AudioStatus1, TAudioStatus &AudioStatus2, TAudioStatus &AudioStatus3, TAudioStatus &AudioStatus4, THoldType &Hold);
	int __fastcall GetTxStat2(TVideoStatus &VideoStatus, TVideoStatus &KeyerStatus, TAudioStatus &AudioStatus1, TAudioStatus &AudioStatus2, TAudioStatus &AudioStatus3, TAudioStatus &AudioStatus4, THoldType &Hold);
	int __fastcall SetXptTake(const TBusType &BusType _ANNOT_ATTR_NC, System::Byte CrossPoint, System::Byte AudioOnly);
	int __fastcall GetXptTake(TBusType &BusType, System::Byte &CrossPoint, System::Byte &AudioOnly);
	int __fastcall SetBreakAway(TBreakAway BreakAway, const TBusType &BusType _ANNOT_ATTR_NC, System::Byte CrossPoint, System::Byte AudioOnly);
	int __fastcall GetBreakAway(TBreakAway &BreakAway, TBusType &BusType, System::Byte &CrossPoint, System::Byte &AudioOnly);
	int __fastcall SetOverSelect(const TBusType &BusType _ANNOT_ATTR_NC, System::Byte OverSelect);
	int __fastcall GetOverSelect(TBusType &BusType, System::Byte &OverSelect);
	int __fastcall SetOverRatio(const TBusType &BusType _ANNOT_ATTR_NC, System::Byte Ratio);
	int __fastcall GetOverRatio(TBusType &BusType, System::Byte &Ratio);
	int __fastcall SetKeyMod(const TKeyerSelect &KeyerSelect _ANNOT_ATTR_NC, const TKeyModifier &KeyMod _ANNOT_ATTR_NC, TSqueezeBack SqueezeBack);
	int __fastcall GetKeyMod(TKeyerSelect &KeyerSelect, TKeyModifier &KeyMod, TSqueezeBack &SqueezeBack);
	int __fastcall SetKeyEnable(const TKeyerSelect &KeyerSelect _ANNOT_ATTR_NC);
	int __fastcall GetKeyEnable(TKeyerSelect &KeyerSelect);
	int __fastcall GetKeyStat(TKeyStatus &KeyStatus);
	int __fastcall GetAutoStat(bool &Enabled);
	int __fastcall SetAllStop(TAllStopOption AllStopOption);
	int __fastcall SetPreroll(System::Word Preroll);
	int __fastcall GetPreroll(System::Word &Preroll);
	int __fastcall SetConfigPreroll(System::Byte CrossPoint, System::Byte AudioOnly, const TKeyerSelect &KeyerSelect _ANNOT_ATTR_NC, System::Word Preroll);
	int __fastcall SetRemainingTime(System::UnicodeString TC, bool DecementDisplay);
	int __fastcall GetSystemStat(System::Word &Status);
	int __fastcall GetSystemConfig(unsigned &Config);
	int __fastcall SetXPTAudioMode(const TBusType &BusType _ANNOT_ATTR_NC, TAudioMode AudioMode, TPhaseReverse PhaseReverse);
	int __fastcall GetXPTAudioMode(TBusType &BusType, TAudioMode &AudioMode, TPhaseReverse &PhaseReverse);
	int __fastcall SetGPI(System::Byte GPI, System::Byte Value);
	int __fastcall GetGPI(System::Byte &GPI, System::Byte &Value);
	int __fastcall SetWipeSel(TWipePattern WipePattern, System::Byte WipeMode, System::Word SoftValue);
	int __fastcall GetWipeSel(TWipePattern &WipePattern, System::Byte &WipeMode, System::Word &SoftValue);
	int __fastcall GetErrorStat(TErrorCode &ErrCode, System::Byte &CommandClass, System::Byte &CommandType, System::Word &BytePos, unsigned &OffendData, System::Byte &Number);
	int __fastcall GetProtoVer(System::Byte &Major, System::Byte &Minor);
	int __fastcall GetSoftwareVer(System::Byte &Major, System::Byte &Minor);
	int __fastcall SetSubscribe(unsigned SubscriptBits);
	int __fastcall GetSubscribe(unsigned &SubscriptBits);
	__property TKeyStatus KeyStatus = {read=FKeyStatus};
	
__published:
	__property System::UnicodeString Caption = {read=FCaption, write=SetCaption};
	__property System::Word DeviceID = {read=FDeviceID, write=SetDeviceID, nodefault};
	__property bool AutoStatus = {read=FAutoStatus, write=SetAutoStatus, nodefault};
	__property TOnConnectChanged OnConnectChanged = {read=FOnConnectChanged, write=FOnConnectChanged};
	__property TOnStatusChanged OnStatusChanged = {read=FOnStatusChanged, write=FOnStatusChanged};
};


class PASCALIMPLEMENTATION TStatusThread : public System::Classes::TThread
{
	typedef System::Classes::TThread inherited;
	
private:
	TWMGVGM2100* FGVG2100;
	NativeUInt FExecuteEvent;
	NativeUInt FCompleteEvent;
	bool FSaveConnected;
	TKeyStatus FSaveStatus;
	void __fastcall DoStatus(void);
	void __fastcall DoControl(void);
	
protected:
	virtual void __fastcall Execute(void);
	
public:
	__fastcall TStatusThread(TWMGVGM2100* ALouth);
	__fastcall virtual ~TStatusThread(void);
};


//-- var, const, procedure ---------------------------------------------------
static const System::Int8 GVGM2100_NAK_UNDEFINED = System::Int8(0x1);
static const System::Int8 GVGM2100_NAK_SYNTAX = System::Int8(0x2);
static const System::Int8 GVGM2100_NAK_CHECKSUM = System::Int8(0x4);
static const System::Int8 GVGM2100_NAK_PARITY = System::Int8(0x10);
static const System::Int8 GVGM2100_NAK_OVERRUN = System::Int8(0x20);
static const System::Int8 GVGM2100_NAK_FRAMING = System::Int8(0x40);
static const System::Byte GVGM2100_NAK_TIMEOUT = System::Byte(0x80);
static const System::Int8 CLASS_CMD = System::Int8(0x1);
static const System::Int8 CLASS_QUERY = System::Int8(0x2);
static const System::Int8 CLASS_STATUS = System::Int8(0x3);
static const System::Int8 CLASS_SUBSCRIPTION = System::Int8(0x4);
static const System::Int8 BREAK_NOCHANGE = System::Int8(0x0);
static const System::Int8 OVER_CLEAROVER = System::Int8(0x0);
static const System::Int8 OVER_RATIO_FULLPGM = System::Int8(0x0);
static const System::Int8 OVER_RATIO_FULLOVER = System::Int8(0x64);
}	/* namespace Wmgvgm2100 */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMGVGM2100)
using namespace Wmgvgm2100;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// Wmgvgm2100HPP
