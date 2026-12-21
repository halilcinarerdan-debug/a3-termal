/*
    Fonksiyon: RTI_fnc_flashSoft
    Çalışma yeri: İstemci

    Kendi atışımda YUMUŞAK parlama (0.13'e kadarki eski namlu alevi): ColorCorrections ile görüntü anında "sıcak"
    yöne (beyaz sıcak: beyaza, siyah sıcak: siyaha) karışır, sonra "sönme süresi" içinde yumuşakça normale döner.
    Tek karelik bandın arkasında onu destekler.

    Parametreler:
        0: NUMBER - şiddet 0..1 (RTI_fnc_flashIntensity)
    Dönüş: yok
*/

params [["_intensity", 0.5, [0]]];

if (RTI_flash_soft <= 0) exitWith {};

private _handle = missionNamespace getVariable ["RTI_pp_soft", -1];
if (_handle < 0) then {
    for "_i" from 0 to 20 do {
        _handle = ppEffectCreate ["ColorCorrections", 7350 + _i];
        if (_handle >= 0) exitWith {};
    };
    missionNamespace setVariable ["RTI_pp_soft", _handle];
};
if (_handle < 0) exitWith {};

private _alpha = ((_intensity * RTI_flash_soft * RTI_flash_ownGain) * 0.45) min 0.9;
private _tone = parseNumber ((call RTI_fnc_polarity) isNotEqualTo 1);

_handle ppEffectEnable true;
_handle ppEffectAdjust [1, 1, 0, [_tone, _tone, _tone, _alpha], [1, 1, 1, 1], [0.299, 0.587, 0.114, 0]];
_handle ppEffectCommit 0;

// Art arda atışta son atış sönmeyi devralır.
private _token = (missionNamespace getVariable ["RTI_soft_token", 0]) + 1;
missionNamespace setVariable ["RTI_soft_token", _token];

[{
    params ["_handle", "_token", "_tone"];
    if (_token != (missionNamespace getVariable ["RTI_soft_token", 0])) exitWith {};
    _handle ppEffectAdjust [1, 1, 0, [_tone, _tone, _tone, 0], [1, 1, 1, 1], [0.299, 0.587, 0.114, 0]];
    _handle ppEffectCommit RTI_flash_softDecay;
    [{
        params ["_handle", "_token"];
        if (_token != (missionNamespace getVariable ["RTI_soft_token", 0])) exitWith {};
        _handle ppEffectEnable false;
    }, [_handle, _token], RTI_flash_softDecay + 0.05] call CBA_fnc_waitAndExecute;
}, [_handle, _token, _tone], 0.03] call CBA_fnc_waitAndExecute;
