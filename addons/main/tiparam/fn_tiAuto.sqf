/*
    Fonksiyon: RTI_fnc_tiAuto
    Çalışma yeri: İstemci (2 sn'lik CBA PFH, RTI_fnc_tiPostInit)

    OTOMATİK SABAH / AKŞAM KALİBRASYONU (gerçek güneş verisine göre).
    Oyun güneş doğar doğmaz yüzeyleri tam ısıtıyor; gerçekte zemin güneşi ~2 sa gecikmeyle izler (RTI_fnc_envSolar).
    Aradaki fazlalık kadar, motorun termal çıkışında ılık tonları siyaha doğru kırpar; en sıcaklar (insan, motor) beyaz kalır.

    Varsayım (oyunda gözlem + parametre adı): OutputRangeStart / OutputRangeWidth ÇIKIŞ seviyeleridir
    (gri = başlangıç + genişlik * giriş; başlangıcı yükseltince görüntü beyazladı). Kırpma eşiği b için:
        başlangıç = s0 - w0 * b / (1 - b)      genişlik = w0 / (1 - b)
    b = 0'da oyunun kendi değerleri; girişi b'nin altında kalan her şey siyah, giriş 1 hâlâ beyaz.
    b = fazlalık * "Sabah kırpma şiddeti" (en çok 0.6).

    Çalışmaz: elle "Termal motor ayarlarını uygula" açıkken, canlı ayar (Ctrl+Shift) kullanılırken
    (Ctrl+Shift+Delete ile otomatiğe dön), termal kapalıyken (son uygulanan kalır; oyun dışında etkisi yok).

    Parametreler: yok
    Dönüş: yok
*/

if !(missionNamespace getVariable ["RTI_cap_setTIParameter", false]) exitWith {};
if (missionNamespace getVariable ["RTI_ti_enabled", false]) exitWith {};
if (missionNamespace getVariable ["RTI_ti_hold", false]) exitWith {};
if (isNil "RTI_ti_defaults") exitWith {};
// Isı halesi (Blur): termal açık olmasa da yazılabilir; yalnızca değişince.
if ((missionNamespace getVariable ["RTI_ti_haloLast", -2]) isNotEqualTo RTI_ti_halo) then {
    RTI_ti_haloLast = RTI_ti_halo;
    private _blur = if (RTI_ti_halo < 0) then {["Blur", 1] call RTI_fnc_tiGetDefault} else {RTI_ti_halo};
    ["Blur", _blur] call RTI_setTIParam;
    diag_log format ["[RTI][TI] isi halesi (Blur) = %1", _blur];
};

// İşleme çözünürlüğü (MaxResolution): yalnızca değişince.
if ((missionNamespace getVariable ["RTI_ti_maxResLast", -2]) isNotEqualTo RTI_ti_maxRes) then {
    RTI_ti_maxResLast = RTI_ti_maxRes;
    private _res = if (RTI_ti_maxRes < 0) then {["MaxResolution", -1] call RTI_fnc_tiGetDefault} else {RTI_ti_maxRes};
    ["MaxResolution", _res] call RTI_setTIParam;
    diag_log format ["[RTI][TI] MaxResolution = %1 | simdi: %2", _res, call RTI_getTIParams];
};

// Termal dışında son uygulanan değer kalır (normal görüşe etkisi yok); girince en geç 2 sn'de güncellenir.
if !(call RTI_fnc_inThermal) exitWith {};

private _defStart = ["OutputRangeStart", 0.1] call RTI_fnc_tiGetDefault;
private _defWidth = ["OutputRangeWidth", 0.8] call RTI_fnc_tiGetDefault;

private _b = 0;

if (RTI_ti_auto && {RTI_env_enabled}) then {
    [] call RTI_fnc_envUpdate;
    _b = (((RTI_env_solar select 2) * RTI_ti_autoClip) max 0) min 0.6;
};

// Küçük değişiklikleri yazma (her 2 sn'de motor çağrısı olmasın).
private _last = missionNamespace getVariable ["RTI_ti_autoLast", -1];
if ((abs (_b - _last)) < 0.02) exitWith {};
RTI_ti_autoLast = _b;

private _start = _defStart - ((_defWidth * _b) / (1 - _b));
private _width = _defWidth / (1 - _b);

["OutputRangeStart", _start] call RTI_setTIParam;
["OutputRangeWidth", _width] call RTI_setTIParam;

if (RTI_core_debug) then {
    diag_log format [
        "[RTI][TI-AUTO] saat %1 | gercek yuk %2 oyun %3 fazlalik %4 -> kirpma %5 | OutputRangeStart %6 OutputRangeWidth %7",
        dayTime toFixed 2, (RTI_env_solar select 1) toFixed 2, (RTI_env_solar select 4) toFixed 2,
        (RTI_env_solar select 2) toFixed 2, _b toFixed 2, _start toFixed 3, _width toFixed 3
    ];
};
