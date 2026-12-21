/*
    Fonksiyon: RTI_fnc_tiAdjust
    Çalışma yeri: İstemci (CBA tuş atamaları; konsoldan da: ["s", 1] call RTI_fnc_tiAdjust;)

    CANLI AYAR (motor termali): termale bakarken aralık başlangıcı / genişliği / histogramı değiştirir, ekran ANINDA değişir.
    Varsayılan tuşlar (Ctrl + Shift ile): Yukarı/Aşağı başlangıç ±0.05, Sağ/Sol genişlik ±0.05, H histogram aç/kapat,
    End değerleri sohbete yaz + panoya kopyala (BUNU BANA YAPIŞTIR).

    Not: Bu değerler oturum içinde kalır; kalıcı yapmak için Addon Options > "Termal motor" sürgülerine gir ve
    "Termal motor ayarlarını uygula"yı aç.

    Parametreler:
        0: STRING - "s" (başlangıç), "w" (genişlik), "h" (histogram), "report", "resume" (otomatiğe dön)
        1: NUMBER - yön 1 / -1 (h ve report için yok sayılır)

    Dönüş: yok
*/

params [["_which", "", [""]], ["_dir", 0, [0]]];

if !(missionNamespace getVariable ["RTI_cap_setTIParameter", false]) exitWith {
    systemChat "[RTI] setTIParameter bu oyun surumunde yok.";
};

if (_which isEqualTo "resume") exitWith {
    RTI_ti_hold = false;
    call RTI_fnc_tiApply;
    systemChat "[RTI] termal: canli ayar birakildi, otomatik sabah/aksam kalibrasyonu devrede.";
};

// Canlı ayar kullanılırken otomatik kalibrasyon değerleri ezmesin.
if (_which in ["s", "w", "h"]) then {RTI_ti_hold = true};

switch (_which) do {
    case "s": {
        private _v = ((["OutputRangeStart", 0] call RTI_fnc_tiGet) + (0.05 * _dir)) max -1 min 2;
        ["OutputRangeStart", _v] call RTI_setTIParam;
    };
    case "w": {
        private _v = ((["OutputRangeWidth", 0.8] call RTI_fnc_tiGet) + (0.05 * _dir)) max 0.01 min 3;
        ["OutputRangeWidth", _v] call RTI_setTIParam;
    };
    case "h": {
        private _v = parseNumber ((["UpdateHistogram", 1] call RTI_fnc_tiGet) isEqualTo 0);
        ["UpdateHistogram", _v] call RTI_setTIParam;
    };
    default {};
};

private _text = format [
    "OutputRangeStart=%1 OutputRangeWidth=%2 UpdateHistogram=%3",
    ["OutputRangeStart", "?"] call RTI_fnc_tiGet,
    ["OutputRangeWidth", "?"] call RTI_fnc_tiGet,
    ["UpdateHistogram", "?"] call RTI_fnc_tiGet
];

if (_which isEqualTo "report") exitWith {
    private _all = str (call RTI_getTIParams);
    copyToClipboard (_text + endl + _all);
    systemChat ("[RTI] TERMAL MOTOR (panoya kopyalandi): " + _text);
    diag_log ("[RTI][TI] " + _text + " | tum: " + _all);
};

systemChat ("[RTI] termal: " + _text);
