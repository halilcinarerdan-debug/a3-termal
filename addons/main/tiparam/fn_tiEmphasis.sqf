/*
    Fonksiyon: RTI_fnc_tiEmphasis
    Çalışma yeri: İstemci (görüş modu olayı, zorlama tuşu, ayar değişimi)

    SICAK HEDEF VURGUSU, ekran efekti (ColorCorrections) ile. Yalnızca termaldeyken açık, çıkınca kapanır.
    1.0.1'de bu iş motorun çıkış seviyeleriyle (OutputRangeStart / OutputRangeWidth) yapılıyordu: oyunun otomatik
    histogramı (AGC) açıkken görünür etkisi olmadı. ColorCorrections'ın termal görüntünün üstünde çizildiği ise
    oyunda doğrulandı (namlu alevi ve 0.4.x testleri).

    Vurgu v (0..1):
        kontrast = 1 + 0.7 v      (orta gri merkezli germe: ılık çevre koyulaşır, sıcaklar parlar)
        ofset    = -0.08 v         (genel parlaklık aynı oranda kısılır)
    Siyah nişangah maskesi siyah kalır (negatif değerler siyaha kırpılır).
    Bulanıklık YOK (DynamicBlur termal ekranı karartıyordu).

    Parametreler:
        0: BOOL - true termalde, false değil
    Dönüş: yok
*/

params [["_on", false, [false]]];

private _handle = missionNamespace getVariable ["RTI_pp_emph", -1];
private _v = (RTI_ti_emphasis max 0) min 1;

private _skip = (_v <= 0)
    || {RTI_cap_a3ti && {!RTI_ti_withA3TI}}
    || {[player] call RTI_fnc_excluded};

if (!_on || _skip) exitWith {
    if (_handle >= 0) then {_handle ppEffectEnable false};
};

if (_handle < 0) then {
    for "_i" from 0 to 20 do {
        _handle = ppEffectCreate ["ColorCorrections", 1520 + _i];
        if (_handle >= 0) exitWith {};
    };
    missionNamespace setVariable ["RTI_pp_emph", _handle];
};
if (_handle < 0) exitWith {};

_handle ppEffectEnable true;
_handle ppEffectAdjust [1, 1 + (0.7 * _v), -0.08 * _v, [0, 0, 0, 0], [1, 1, 1, 1], [0.299, 0.587, 0.114, 0]];
_handle ppEffectCommit 0;

if (RTI_core_debug) then {
    diag_log format ["[RTI][EMPH] vurgu %1 -> kontrast %2 ofset %3", _v toFixed 2, (1 + (0.7 * _v)) toFixed 2, (-0.08 * _v) toFixed 3];
};
