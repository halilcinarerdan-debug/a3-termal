/*
    Fonksiyon: RTI_fnc_tiApply
    Çalışma yeri: İstemci (oturum başında ve ayar değişince)

    Motorun termal parametreleri (setTIParameter):
      - MaxResolution: "Oyun" seçiliyse oturum başında okunan değere döner.
      - OutputRangeStart / OutputRangeWidth: oyunun kendi değerinde tutulur. 1.0.1'de vurgu bunlarla yapılıyordu,
        otomatik histogram açıkken görünür etkisi olmadı.
    Termal açık / kapalı fark etmez: bu değerler yalnızca termal görüntüyü etkiler.

    Parametreler: yok
    Dönüş: yok
*/

if (!hasInterface || {!(missionNamespace getVariable ["RTI_cap_setTIParameter", false])}) exitWith {};
if (isNil "RTI_ti_defaults") exitWith {};

private _r0 = ["MaxResolution", -1] call RTI_fnc_tiGetDefault;
private _res = [RTI_ti_maxRes, _r0] select (RTI_ti_maxRes < 0);
if (RTI_cap_a3ti && {!RTI_ti_withA3TI}) then {_res = _r0};

["MaxResolution", _res] call RTI_setTIParam;

// İnce doku: motorun kendi termal yumuşatması (Blur, oyunda 1) kapatılır; kapalıysa oyunun değerine döner.
private _b0 = ["Blur", 1] call RTI_fnc_tiGetDefault;
private _tiBlur = if (RTI_ti_fineDetail && {!(RTI_cap_a3ti && {!RTI_ti_withA3TI})}) then {0} else {_b0};
["Blur", _tiBlur] call RTI_setTIParam;

diag_log format ["[RTI][TI] MaxResolution %1 Blur %2 | simdi: %3", _res, _tiBlur, call RTI_getTIParams];

// Ayar değişince doku efektini de güncelle.
[call RTI_fnc_inThermal] call RTI_fnc_tiLook;
