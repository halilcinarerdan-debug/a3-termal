/*
    Fonksiyon: RTI_fnc_tiLook
    Çalışma yeri: İstemci (görüş modu / kamera görünümü olayı, zorlama tuşu, ayar değişimi)

    Gerçek termal nişangah dokusu: sensör gürültüsü (FilmGrain) + hafif yumuşaklık (DynamicBlur).
    Yalnızca termal nişangahın İÇİNDEyken açık; nişangahtan çıkınca ya da termal kapanınca ANINDA kapanır.
    Kontrast / parlaklık DEĞİŞTİRİLMEZ (1.0.2'deki kararma kaldırıldı).

    Not: DynamicBlur 0.4 civarında termal ekranı karartmıştı (0.4.x). Burada çok küçük değerler kullanılır
    (ayar 1 = 0.25). Kararma görürsen "Bulanıklık" ayarını 0 yap.

    Parametreler:
        0: BOOL - true termal nişangahta, false değil
    Dönüş: yok
*/

params [["_on", false, [false]]];

private _skip = (RTI_cap_a3ti && {!RTI_ti_withA3TI}) || {[player] call RTI_fnc_excluded};
if (_skip) then {_on = false};

// [değişken, efekt, öncelik, değer, ppEffectAdjust]
private _grain = (RTI_ti_noise max 0) min 1;
private _blur = (RTI_ti_blur max 0) min 1;
{
    _x params ["_var", "_type", "_prio", "_amount", "_adjust"];
    private _handle = missionNamespace getVariable [_var, -1];
    if (!_on || {_amount <= 0}) then {
        if (_handle >= 0) then {_handle ppEffectEnable false};
    } else {
        if (_handle < 0) then {
            for "_i" from 0 to 20 do {
                _handle = ppEffectCreate [_type, _prio + _i];
                if (_handle >= 0) exitWith {};
            };
            missionNamespace setVariable [_var, _handle];
        };
        if (_handle >= 0) then {
            _handle ppEffectEnable true;
            _handle ppEffectAdjust _adjust;
            _handle ppEffectCommit 0;
        };
    };
} forEach [
    // FilmGrain: [şiddet, keskinlik, tane boyu, koyu tonda şiddet, açık tonda şiddet, tek renk]
    ["RTI_pp_grain", "FilmGrain", 2050, _grain, [0.04 + (0.26 * _grain), 1.25, 1.6, 0.9, 0.6, true]],
    // DynamicBlur: [bulanıklık]
    ["RTI_pp_blur", "DynamicBlur", 450, _blur, [0.25 * _blur]]
];

if (RTI_core_debug) then {
    diag_log format ["[RTI][LOOK] acik=%1 gurultu=%2 bulaniklik=%3", _on, _grain, _blur];
};
