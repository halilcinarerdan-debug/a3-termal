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
        RTI_flash_ownGain, RTI_flash_recoilBlur, [player] call RTI_fnc_excluded],
    format ["vurgu efekti | handle=%1 acik=%2", missionNamespace getVariable ["RTI_pp_emph", -1], (missionNamespace getVariable ["RTI_pp_emph", -1]) >= 0 && {ppEffectEnabled (missionNamespace getVariable ["RTI_pp_emph", -1])}],
    format ["termal goruntu | vurgu=%1 cozunurluk=%2 cimen=%3 (yedek %4, simdi %5, saklanan %6)",
        RTI_ti_emphasis, RTI_ti_maxRes, RTI_ti_grass, RTI_ti_grassRestore,
        call RTI_getTerrainGrid, missionNamespace getVariable ["RTI_ti_gridSaved", -1]],
    format ["TI parametreleri | simdi: %1", call RTI_getTIParams],
    format ["TI parametreleri | oyunun baslangic: %1", missionNamespace getVariable ["RTI_ti_defaults", "?"]],
    format ["gorus modu: %1", currentVisionMode [player]]
];

private _text = _lines joinString endl;
{
    systemChat ("[RTI] " + _x);
    diag_log ("[RTI][DIAG] " + _x);
} forEach _lines;
copyToClipboard _text;
systemChat "[RTI] Rapor panoya kopyalandi.";
_text
