/*
    Fonksiyon: RTI_fnc_tiPostInit
    Çalışma yeri: İstemci (XEH_postInit.sqf çağırır)

    Oturum başında oyunun termal parametrelerini okur (geri dönüş için RTI_ti_defaults), RPT'ye yazar, ayarlar açıksa uygular
    ve canlı ayar tuşlarını kaydeder (Ctrl + Shift ile: Yukarı/Aşağı, Sağ/Sol, H, End, Delete) ve otomatik kalibrasyon döngüsünü başlatır.

    Parametreler: yok
    Dönüş: yok
*/

RTI_ti_defaults = +(call RTI_getTIParams);
diag_log format ["[RTI][TI] oyunun baslangic termal parametreleri: %1 | imza: %2", RTI_ti_defaults, missionNamespace getVariable ["RTI_tiSig", []]];

call RTI_fnc_tiApply;

{
    _x params ["_id", "_name", "_dik", "_which", "_dir"];

    [
        "RTI - Gerçekçi Termal",
        _id,
        [_name, "Termal motor canlı ayarı: termale bakarken değiştir, End ile değerleri panoya kopyala ve bana yapıştır."],
        compile format ["[""%1"", %2] call RTI_fnc_tiAdjust; true", _which, _dir],
        {},
        [_dik, [true, true, false]]
    ] call CBA_fnc_addKeybind;
} forEach [
    ["RTI_tiStartUp",   "Termal: aralık başlangıcı +0.05", 200, "s", 1],
    ["RTI_tiStartDown", "Termal: aralık başlangıcı -0.05", 208, "s", -1],
    ["RTI_tiWidthUp",   "Termal: aralık genişliği +0.05",  205, "w", 1],
    ["RTI_tiWidthDown", "Termal: aralık genişliği -0.05",  203, "w", -1],
    ["RTI_tiHistogram", "Termal: otomatik histogram aç/kapat", 35, "h", 0],
    ["RTI_tiReport",    "Termal: değerleri yaz / panoya kopyala", 207, "report", 0],
    ["RTI_tiResume",    "Termal: canlı ayarı bırak, otomatiğe dön", 211, "resume", 0]
];

// Otomatik sabah / akşam kalibrasyonu (gerçek güneş verisi).
[{call RTI_fnc_tiAuto}, 2] call CBA_fnc_addPerFrameHandler;
