/*
    Fonksiyon: RTI_fnc_tiParsLadder
    Çalışma yeri: İstemci (debug konsolu)

    ÖLÇÜM: seçili araca (Zeus'ta tıklayıp seç; nişangahta imleç) setVehicleTIPars ile adım adım değer yazar,
    her adımı 4 sn tutar ve sohbete yazar. İlk ölçüm (0.10.1): 0.1'de tank tamamen beyaz. Adımlar artık 0..0.1 arası
    ince: gri tonların hangi değerlere düştüğü görülür.
    Test süresince modun araç ısı yazımı durur (RTI_veh_enabled = false), sonunda eski haline döner.

    Kullanım (termalden araca bakarken):
        [0] call RTI_fnc_tiParsLadder;     // 0. değer (motor + gövde)
        [1] call RTI_fnc_tiParsLadder;     // 1. değer (tekerlek / palet)
        [2] call RTI_fnc_tiParsLadder;     // 2. değer (ana silah)

    Parametreler:
        0: NUMBER - değiştirilecek indeks (0, 1, 2)
        1: OBJECT - hedef (varsayılan RTI_fnc_target)

    Dönüş: yok
*/

params [["_index", 0, [0]], ["_veh", objNull, [objNull]]];

if (isNull _veh) then {_veh = call RTI_fnc_target};
if (isNull _veh) exitWith {systemChat "[RTI] tiParsLadder: hedef yok (Zeus'ta aracı tıklayıp seç, nişangahta imleci araca tut)."};

private _before = getVehicleTIPars _veh;
private _vehWas = RTI_veh_enabled;
RTI_veh_enabled = false;

systemChat format ["[RTI] tiParsLadder: %1 | indeks %2 | baslangic getVehicleTIPars=%3 | 4 sn'de bir adim", typeOf _veh, _index, _before];
diag_log format ["[RTI][PARS] %1 indeks %2 baslangic %3", typeOf _veh, _index, _before];

[_veh, _index, _before, _vehWas] spawn {
    params ["_veh", "_index", "_before", "_vehWas"];

    {
        private _pars = [0, 0, 0];
        _pars set [_index, _x];
        _veh setVehicleTIPars _pars;

        systemChat format ["[RTI] adim %1/7: setVehicleTIPars %2 -> okunan %3", _forEachIndex + 1, _pars, getVehicleTIPars _veh];
        diag_log format ["[RTI][PARS] %1 -> %2", _pars, getVehicleTIPars _veh];

        // Oyun değeri geri yazıyor: adım boyunca sürekli yaz.
        private _t = diag_tickTime;
        while {(diag_tickTime - _t) < 4 && {!isNull _veh}} do {
            _veh setVehicleTIPars _pars;
            uiSleep 0.01;
        };
    } forEach [0, 0.01, 0.02, 0.03, 0.05, 0.07, 0.1];

    _veh setVehicleTIPars [0, 0, 0];
    _veh setVariable ["RTI_parsLast", nil];
    RTI_veh_enabled = _vehWas;

    systemChat "[RTI] tiParsLadder bitti: hangi adimda arac beyazladi? (0 / 0.01 / 0.02 / 0.03 / 0.05 / 0.07 / 0.1)";
};
