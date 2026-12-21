/*
    Fonksiyon: RTI_fnc_tiApply
    Çalışma yeri: İstemci

    "Termal motor ayarlarını uygula" açıksa -1 olmayan değerleri setTIParameter ile uygular; kapalıysa oturum başında
    okunan oyun değerlerine (RTI_ti_defaults) geri döner. Komut yoksa hiçbir şey yapmaz.

    Parametreler: yok
    Dönüş: yok
*/

if (!hasInterface || {!(missionNamespace getVariable ["RTI_cap_setTIParameter", false])}) exitWith {};

RTI_ti_autoLast = -1;
RTI_ti_haloLast = -2;
RTI_ti_maxResLast = -2;

if !(missionNamespace getVariable ["RTI_ti_enabled", false]) exitWith {
    {
        if (_x isEqualType [] && {(count _x) >= 2}) then {[_x select 0, _x select 1] call RTI_setTIParam};
    } forEach (missionNamespace getVariable ["RTI_ti_defaults", []]);
};

private _applied = [];

{
    _x params ["_name", "_value"];

    if (_value isNotEqualTo -1) then {
        [_name, _value] call RTI_setTIParam;
        _applied pushBack [_name, _value];
    };
} forEach [
    ["OutputRangeStart", missionNamespace getVariable ["RTI_ti_start", -1]],
    ["OutputRangeWidth", missionNamespace getVariable ["RTI_ti_width", -1]],
    ["UpdateHistogram", missionNamespace getVariable ["RTI_ti_histogram", -1]],
    ["FilmGrain", missionNamespace getVariable ["RTI_ti_grain", -1]],
    ["Blur", missionNamespace getVariable ["RTI_ti_blur", -1]]
];

diag_log format ["[RTI][TI] uygulandi: %1 | simdi: %2", _applied, call RTI_getTIParams];
