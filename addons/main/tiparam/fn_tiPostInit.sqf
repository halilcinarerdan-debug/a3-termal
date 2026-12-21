/*
    Fonksiyon: RTI_fnc_tiPostInit
    Çalışma yeri: İstemci (XEH_postInit.sqf çağırır)

    Oturum başında oyunun termal parametrelerini okur (vurgu hesabı ve geri dönüş için RTI_ti_defaults),
    RPT'ye yazar ve ayarları uygular.

    Parametreler: yok
    Dönüş: yok
*/

RTI_ti_defaults = +(call RTI_getTIParams);
diag_log format ["[RTI][TI] oyunun baslangic termal parametreleri: %1 | imza: %2", RTI_ti_defaults, missionNamespace getVariable ["RTI_tiSig", []]];

call RTI_fnc_tiApply;
