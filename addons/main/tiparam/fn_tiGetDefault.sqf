/*
    Fonksiyon: RTI_fnc_tiGetDefault
    Çalışma yeri: İstemci

    Oturum başında okunan oyun değerinden (RTI_ti_defaults) bir termal parametreyi verir.

    Parametreler:
        0: STRING - parametre adı
        1: ANY    - bulunamazsa dönecek değer

    Dönüş: değer
*/

params ["_name", "_fallback"];

private _i = (missionNamespace getVariable ["RTI_ti_defaults", []]) findIf {_x isEqualType [] && {(_x param [0, ""]) == _name}};

if (_i < 0) exitWith {_fallback};

((RTI_ti_defaults select _i) param [1, _fallback])
