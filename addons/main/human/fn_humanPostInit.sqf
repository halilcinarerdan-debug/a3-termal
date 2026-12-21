/*
    Fonksiyon: RTI_fnc_humanPostInit
    Çalışma yeri: İstemci (XEH_postInit.sqf çağırır)

    Ölüm zamanını yerel kaydeder (EntityKilled her makinede tetiklenir) ve 1 sn'lik vücut ısısı döngüsünü başlatır.

    Parametreler: yok
    Dönüş: yok
*/

if (!RTI_cap_setVehicleTIPars) exitWith {
    diag_log "[RTI][HUMAN] setVehicleTIPars yok: insan vucut isisi modeli kapali.";
};

addMissionEventHandler ["EntityKilled", {
    params ["_unit"];
    if (_unit isKindOf "CAManBase" && {isNil {_unit getVariable "RTI_deathT"}}) then {_unit setVariable ["RTI_deathT", time]};
}];

[{call RTI_fnc_humanTick}, 1] call CBA_fnc_addPerFrameHandler;
