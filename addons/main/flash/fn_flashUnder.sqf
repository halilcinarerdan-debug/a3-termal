/*
    Fonksiyon: RTI_fnc_flashUnder
    Çalışma yeri: İstemci

    Kendi atışımda TEK KARELİK tüm görüntü parlaması, nişangah maskesinin ALTINDA.
    Ekran öğesi (bant) her şeyin üstüne çizilir; bu biçim ise post-process (ColorCorrections) ile görüntünün
    parlaklığını ÇARPAR: siyah nişangah maskesi ve kenarlar siyah kalır (0 x k = 0), yalnızca termal görüntü parlar.
    Beyaz sıcakta görüntü bir kare aydınlanır, siyah sıcakta kararır. N kare sonra efekt kapanır (yumuşak sönme yok).

    Parametreler:
        0: NUMBER - şiddet 0..1 (RTI_fnc_flashIntensity)
    Dönüş: yok
*/

params [["_intensity", 0.5, [0]]];

private _handle = missionNamespace getVariable ["RTI_pp_under", -1];
if (_handle < 0) then {
    for "_i" from 0 to 20 do {
        _handle = ppEffectCreate ["ColorCorrections", 7300 + _i];
        if (_handle >= 0) exitWith {};
    };
    missionNamespace setVariable ["RTI_pp_under", _handle];
};
if (_handle < 0) exitWith {};

private _k = (0.6 + (1.2 * _intensity)) * RTI_flash_ownGain;
// Beyaz sıcak: parlaklık x(1+k), kontrast hafif artar. Siyah sıcak: parlaklık düşer.
private _bright = if ((call RTI_fnc_polarity) isEqualTo 1) then {(1 - (0.35 * _k)) max 0.15} else {1 + _k};

_handle ppEffectEnable true;
_handle ppEffectAdjust [_bright, 1 + (0.15 * _k), 0, [0, 0, 0, 0], [1, 1, 1, 1], [0.299, 0.587, 0.114, 0]];
_handle ppEffectCommit 0;

// Art arda atışta son atış kapatmayı devralır.
private _token = (missionNamespace getVariable ["RTI_under_token", 0]) + 1;
missionNamespace setVariable ["RTI_under_token", _token];

private _frames = (round RTI_flash_frames) max 1;
private _off = {
    params ["_handle", "_token", "_left", "_self"];
    if (_token != (missionNamespace getVariable ["RTI_under_token", 0])) exitWith {};
    if (_left <= 0) exitWith {_handle ppEffectEnable false};
    [_self, [_handle, _token, _left - 1, _self]] call CBA_fnc_execNextFrame;
};
[_off, [_handle, _token, _frames, _off]] call CBA_fnc_execNextFrame;
