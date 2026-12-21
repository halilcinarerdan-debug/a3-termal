/*
    Fonksiyon: RTI_fnc_tiLook
    Çalışma yeri: İstemci (termal durum değişimi, 0.5 sn'de bir yeniden açık tutma, ayar değişimi)

    Gerçek termal nişangah dokusu, aktif slotun ayarlarıyla (RTI_fnc_tiSlot):
      - Sensör gürültüsü (FilmGrain), tane boyu ayarlı
      - Yumuşaklık (DynamicBlur); dinamik odak bunun üstüne her kare ek bulanıklık koyar (RTI_fnc_tiFocus)
      - Kenar yumuşatma (RadialBlur): merkez net, dört kenar bulanık
      - Ton (ColorCorrections): kontrast (orta gri sabit) + pastel
    Yalnızca termal nişangahın İÇİNDEyken açık; çıkınca efektler yok edilir.

    Parametreler:
        0: BOOL - true termal nişangahta, false değil
        1: BOOL - true ise açık efektler yok edilip sıfırdan kurulur (ateş modu / silah / zoom / menü değişimi)
    Dönüş: yok
*/

params [["_on", false, [false]], ["_rebuild", false, [false]]];

private _slot = [0, false, 0, 2, 0, 0, 0, 0, 0];
if (_on) then {_slot = call RTI_fnc_tiSlot};
_slot params ["_n", "_active", "_grain", "_gsize", "_blur", "_edge", "_contrast", "_pastel", "_focus"];

if (!_active || {RTI_cap_a3ti && {!RTI_ti_withA3TI}} || {[player] call RTI_fnc_excluded}) then {_on = false};

private _k = (1 + (0.8 * _contrast)) * (1 - (0.35 * _pastel));
RTI_look_blurBase = 0.6 * _blur;
RTI_look_focus = [0, _focus] select _on;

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
        // Kapat VE yok et: bir sonraki girişte sıfırdan oluşturulur (kapatılıp yeniden açılan DynamicBlur ikinci
        // girişte görünmüyordu, 1.0.4).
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
    // DynamicBlur: taban değer; dinamik odak açıksa efekt taban 0 olsa da kurulur (odak her kare üstüne ekler).
    ["RTI_pp_blur", "DynamicBlur", 450, _blur max _focus, [RTI_look_blurBase]],
    // RadialBlur [gücX, gücY, net merkez X, net merkez Y]. 1.0.8'de yalnız üst / alt bulanıktı: ekran geniş olduğu
    // için yatay güç ve yatay net bölge ayrı ayarlandı (sağ / sol da bulanık).
    ["RTI_pp_edge", "RadialBlur", 470, _edge, [0.045 * _edge, 0.02 * _edge, 0.1, 0.2]],
    // Ton: kontrast siyahı koyulaştırıp beyazı açar (orta gri sabit); pastel açık griye karıştırıp soldurur.
    ["RTI_pp_tone", "ColorCorrections", 1530, _contrast max _pastel, [1, _k, 0.06 * _pastel, [0.62, 0.62, 0.62, 0.4 * _pastel], [1, 1, 1, 1], [0.299, 0.587, 0.114, 0]]]
];

if (RTI_core_debug) then {
    diag_log format ["[RTI][LOOK] acik=%1 yeniden=%2 slot=%3 %4", _on, _rebuild, _n, _slot];
};
