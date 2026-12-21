/*
    Fonksiyon: RTI_fnc_tiApply
    Çalışma yeri: İstemci (oturum başında ve ayar değişince)

    SICAK HEDEF VURGUSU: OutputRangeStart / OutputRangeWidth motorun ÇIKIŞ seviyeleri olarak davranıyor
    (gri = başlangıç + genişlik * giriş; oyunda başlangıcı yükseltince görüntü beyazladı).
    Oyunun sınırı: genişlik 0 ile 1 arasında olmalı ("OutputRangeWidth out of range, needs to be >0 && <1").
    Bu yüzden ılık çevreyi siyaha kırpacak kadar genişletilemiyor; vurgu v (0..1) ile kontrast germe yapılır:
        başlangıç = s0 * (1 - v)                         (siyah ucu: 0.1 -> 0, ılık çevre koyulaşır)
        üst uç    = (s0 + w0) + v * (0.98 - (s0 + w0))   (beyaz ucu: 0.9 -> 0.98, en sıcaklar parlar)
        genişlik  = üst uç - başlangıç                  (en çok 0.98)
    Negatif başlangıç denenmedi (aynı türden bir sınır olabilir), bu yüzden kullanılmaz.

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

private _v = (RTI_ti_emphasis max 0) min 1;
private _res = [RTI_ti_maxRes, _r0] select (RTI_ti_maxRes < 0);

if (RTI_cap_a3ti && {!RTI_ti_withA3TI}) then {
    _v = 0;
    _res = _r0;
};

private _start = ((_s0 * (1 - _v)) max 0) min 0.9;
private _top = ((_s0 + _w0) + (_v * (0.98 - (_s0 + _w0)))) min 0.98;
// Oyunun sınırı: 0 < genişlik < 1.
private _width = ((_top - _start) max 0.05) min 0.98;

["OutputRangeStart", _start] call RTI_setTIParam;
["OutputRangeWidth", _width] call RTI_setTIParam;
["MaxResolution", _res] call RTI_setTIParam;

diag_log format ["[RTI][TI] vurgu %1 -> OutputRangeStart %2 OutputRangeWidth %3 | MaxResolution %4 | simdi: %5",
    _v toFixed 2, _start toFixed 3, _width toFixed 3, _res, call RTI_getTIParams];
