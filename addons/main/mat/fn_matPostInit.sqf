/*
    Fonksiyon: RTI_fnc_matPostInit
    Çalışma yeri: İstemci (XEH_postInit.sqf çağırır)

    Ölüm zamanını kaydeder ve 1 sn'lik giysi malzemesi döngüsünü başlatır.

    Parametreler: yok
    Dönüş: yok
*/

RTI_mat_units = [];

addMissionEventHandler ["EntityKilled", {
    params ["_unit"];
    if (_unit isKindOf "CAManBase" && {isNil {_unit getVariable "RTI_deathT"}}) then {_unit setVariable ["RTI_deathT", time]};
}];

[{call RTI_fnc_matTick}, 1] call CBA_fnc_addPerFrameHandler;
