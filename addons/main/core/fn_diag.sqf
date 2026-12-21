/*
    Fonksiyon: RTI_fnc_diag
    Çalışma yeri: İstemci (debug konsolu, Local Exec:  call RTI_fnc_diag;)

    Sürüm, komut desteği, ayarlar ve motorun termal parametrelerini sohbete ve RPT'ye yazar, panoya kopyalar.

    Parametreler: yok
    Dönüş: STRING - rapor
*/

private _lines = [
    format ["RTI %1 | termalde=%2 zorlama=%3 palet kutbu=%4 | A3TI=%5 %6",
        getText (configFile >> "CfgPatches" >> "rti_main" >> "versionStr"),
        call RTI_fnc_inThermal,
        missionNamespace getVariable ["RTI_forced", false],
        call RTI_fnc_polarity,
        RTI_cap_a3ti, RTI_a3tiPatches],
    format ["komutlar | setTIParameter=%1 (imza %2) getTIParameters=%3 getTerrainGrid=%4",
        RTI_cap_setTIParameter, RTI_tiSig, RTI_cap_getTIParameters, RTI_cap_getTerrainGrid],
    format ["namlu alevi | aktif=%1 kendi=%2 bicim=%3 kaplama=%4 kare=%5 siddet=%6 geri tepme=%7 | PiP istisnasi=%8",
        RTI_flash_enabled, RTI_flash_own, RTI_flash_style, RTI_flash_cover, RTI_flash_frames,
        RTI_flash_ownGain, format ["%1 yumusak=%2/%3sn", RTI_flash_recoilBlur, RTI_flash_soft, RTI_flash_softDecay], [player] call RTI_fnc_excluded],
    format ["doku | termal durum=%1 | gurultu handle=%2 acik=%3 | bulaniklik handle=%4 acik=%5 | kamera=%6",
        missionNamespace getVariable ["RTI_thermalState", "?"],
        missionNamespace getVariable ["RTI_pp_grain", -1],
        ((missionNamespace getVariable ["RTI_pp_grain", -1]) >= 0) && {ppEffectEnabled RTI_pp_grain},
        missionNamespace getVariable ["RTI_pp_blur", -1],
        ((missionNamespace getVariable ["RTI_pp_blur", -1]) >= 0) && {ppEffectEnabled RTI_pp_blur},
        cameraView],
    format ["profil | %1 (1 genel / 2-4 profil 1-3, aktif, gurultu, tane, bulaniklik, kenar, kontrast, pastel, odak)", if (call RTI_fnc_inThermal) then {call RTI_fnc_tiSlot} else {"termalde degil"}],
    format ["nisan | mesafe=%1 m hedef=%2 gosterge=%3 | odak=%4", round RTI_aimDist, RTI_aimTarget, RTI_aim_mode, missionNamespace getVariable ["RTI_focusL", "-"]],
    format ["genel | ince doku=%1 cozunurluk=%2 cimen=%3 (yedek %4, simdi %5, saklanan %6)",
        RTI_ti_fineDetail, RTI_ti_maxRes, RTI_ti_grass, RTI_ti_grassRestore,
        call RTI_getTerrainGrid, missionNamespace getVariable ["RTI_ti_gridSaved", -1]],
    format ["TI parametreleri | simdi: %1", call RTI_getTIParams],
    format ["TI parametreleri | oyunun baslangic: %1", missionNamespace getVariable ["RTI_ti_defaults", "?"]],
    format ["gorus modu: %1 | palet: %2 | alev rengi: %3", call RTI_fnc_visionMode, call RTI_fnc_palette, call RTI_fnc_hotColor]
];

private _text = _lines joinString endl;
{
    systemChat ("[RTI] " + _x);
    diag_log ("[RTI][DIAG] " + _x);
} forEach _lines;
copyToClipboard _text;
systemChat "[RTI] Rapor panoya kopyalandi.";
_text
