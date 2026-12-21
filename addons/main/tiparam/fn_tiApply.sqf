/*
    Fonksiyon: RTI_fnc_tiApply
    Çalışma yeri: İstemci (oturum başında ve ayar değişince)

    SICAK HEDEF VURGUSU: OutputRangeStart / OutputRangeWidth motorun ÇIKIŞ seviyeleri olarak davranıyor
    (gri = başlangıç + genişlik * giriş; oyunda başlangıcı yükseltince görüntü beyazladı). Vurgu b için:
        başlangıç = s0 - w0 * b / (1 - b)      genişlik = w0 / (1 - b)
    Giriş 1 (en sıcak) aynı griye düşer (s0 + w0), giriş b'nin altı siyaha kırpılır, arası koyulaşır.
    Yani insan / motor aynı parlaklıkta kalır, ılık çevre kısılır: hedef ile çevre arasındaki fark büyür.
    Otomatik histogram (oyunun AGC'si) açık kalır, en sıcak cisim yine üst uca oturur.

    MaxResolution: "Oyun" seçiliyse oturum başında okunan değere döner.

    A3TI yüklüyse (ve "A3TI yüklüyken de uygula" kapalıysa) oyunun başlangıç değerlerine döner, başka bir şey yapmaz.

    Parametreler: yok
    Dönüş: yok
*/

if (!hasInterface || {!(missionNamespace getVariable ["RTI_cap_setTIParameter", false])}) exitWith {};
if (isNil "RTI_ti_defaults") exitWith {};

private _s0 = ["OutputRangeStart", 0.1] call RTI_fnc_tiGetDefault;
private _w0 = ["OutputRangeWidth", 0.8] call RTI_fnc_tiGetDefault;
private _r0 = ["MaxResolution", -1] call RTI_fnc_tiGetDefault;

private _b = (RTI_ti_emphasis max 0) min 0.6;
private _res = [RTI_ti_maxRes, _r0] select (RTI_ti_maxRes < 0);

if (RTI_cap_a3ti && {!RTI_ti_withA3TI}) then {
    _b = 0;
    _res = _r0;
};

private _start = _s0 - ((_w0 * _b) / (1 - _b));
private _width = _w0 / (1 - _b);

["OutputRangeStart", _start] call RTI_setTIParam;
["OutputRangeWidth", _width] call RTI_setTIParam;
["MaxResolution", _res] call RTI_setTIParam;

diag_log format ["[RTI][TI] vurgu %1 -> OutputRangeStart %2 OutputRangeWidth %3 | MaxResolution %4 | simdi: %5",
    _b toFixed 2, _start toFixed 3, _width toFixed 3, _res, call RTI_getTIParams];
