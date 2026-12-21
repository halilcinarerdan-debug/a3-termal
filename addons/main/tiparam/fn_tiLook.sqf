/*
    Fonksiyon: RTI_fnc_tiLook
    Çalışma yeri: İstemci (görüş modu / kamera görünümü olayı, zorlama tuşu, ayar değişimi)

    Gerçek termal nişangah dokusu: sensör gürültüsü (FilmGrain) + hafif yumuşaklık (DynamicBlur) + kenar yumuşatma (RadialBlur) +
    kontrast ve isteğe bağlı pastel (ColorCorrections).
    Yalnızca termal nişangahın İÇİNDEyken açık; nişangahtan çıkınca ya da termal kapanınca ANINDA kapanır.
    Kontrast orta griyi sabit tutar: siyahlar koyulaşır, beyazlar açılır; nişangah dışına taşmaz.

    Not: DynamicBlur 0.4 civarında termal ekranı karartmıştı (0.4.x; o zaman başka efektlerle birlikteydi).
    1.0.4'te 0.1 fark edilmedi; ayar 1 = 0.6. Kararma görürsen "Bulanıklık" ayarını düşür.

    Parametreler:
        0: BOOL - true termal nişangahta, false değil
        1: BOOL - true ise açık efektler yok edilip sıfırdan kurulur (ateş modu / silah / zoom / menü değişimi:
           oyun bu anlarda bulanıklığı düşürüyordu, 1.0.6)
    Dönüş: yok
*/

params [["_on", false, [false]], ["_rebuild", false, [false]]];

private _skip = (RTI_cap_a3ti && {!RTI_ti_withA3TI}) || {[player] call RTI_fnc_excluded};
if (_skip) then {_on = false};

// [değişken, efekt, öncelik, değer, ppEffectAdjust]
private _grain = (RTI_ti_noise max 0) min 1;
private _blur = (RTI_ti_blur max 0) min 1;
private _pastel = (RTI_ti_pastel max 0) min 1;
private _contrast = (RTI_ti_contrast max 0) min 1;
private _edge = (RTI_ti_edge max 0) min 1;
private _gsize = (RTI_ti_grainSize max 1) min 4;
// Ton: kontrast (orta gri merkezli germe) ve pastel (soldurma) tek ColorCorrections'ta.
private _k = (1 + (0.8 * _contrast)) * (1 - (0.35 * _pastel));
private _tone = _contrast max _pastel;
{
    _x params ["_var", "_type", "_prio", "_amount", "_adjust"];
    private _handle = missionNamespace getVariable [_var, -1];
    if (_rebuild && {_handle >= 0}) then {
        _handle ppEffectEnable false;
        ppEffectDestroy _handle;
        _handle = -1;
        missionNamespace setVariable [_var, -1];
    };
    if (!_on || {_amount <= 0}) then {
        // Kapat VE yok et: bir sonraki girişte sıfırdan oluşturulur (kapatılıp yeniden açılan DynamicBlur'ün ikinci
        // girişte görünmediği gözlendi, 1.0.4).
        if (_handle >= 0) then {
            _handle ppEffectEnable false;
            ppEffectDestroy _handle;
            missionNamespace setVariable [_var, -1];
        };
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
    ["RTI_pp_grain", "FilmGrain", 2050, _grain, [0.04 + (0.26 * _grain), 1.25, _gsize, 0.9, 0.6, true]],
    // DynamicBlur: [bulanıklık]
    ["RTI_pp_blur", "DynamicBlur", 450, _blur, [0.6 * _blur]],
    // Kenar yumuşatma: RadialBlur [gücX, gücY, net merkez X, net merkez Y]: merkez net, kenara doğru bulanıklık artar.
    ["RTI_pp_edge", "RadialBlur", 470, _edge, [0.02 * _edge, 0.02 * _edge, 0.22, 0.22]],
    // Ton: kontrast siyahı koyulaştırıp beyazı açar (orta gri sabit); pastel açık griye karıştırıp soldurur.
    // Yalnızca termal nişangahta: nişangahtan çıkınca anında kapanır.
    ["RTI_pp_tone", "ColorCorrections", 1530, _tone, [1, _k, 0.06 * _pastel, [0.62, 0.62, 0.62, 0.4 * _pastel], [1, 1, 1, 1], [0.299, 0.587, 0.114, 0]]]
];

if (RTI_core_debug) then {
    diag_log format ["[RTI][LOOK] acik=%1 yeniden=%6 gurultu=%2 bulaniklik=%3 pastel=%4 kontrast=%5 kenar=%7 tane=%8", _on, _grain, _blur, _pastel, _contrast, _rebuild, _edge, _gsize];
};
