/*
    Fonksiyon: RTI_fnc_testHeatSpot
    Çalışma yeri: İstemci (debug konsolu:  call RTI_fnc_testHeatSpot;)

    Kameranın 25 m önüne 10 sn boyunca İKİ yerel parçacık "sıcak nokta" bırakır:
      SOL  = emissive YOK (yalnız renk)
      SAĞ  = emissive VAR (emissiveColor ~100x; namlu ve araç lekeleri artık bununla)
    TEST: termal optikten bak. Hangisi parlak görünüyor? Bana "sol / sağ / ikisi / hiçbiri" yaz.

    Parametreler:
        0: NUMBER - mesafe, metre (varsayılan 25)

    Dönüş: ARRAY - iki parçacık kaynağı
*/

params [["_dist", 25, [0]]];

private _side = _dist * 0.08;
private _srcs = [];

{
    _x params ["_class", "_dx"];
    private _src = "#particlesource" createVehicleLocal (positionCameraToWorld [_dx, 0, _dist]);
    _src setPosATL (positionCameraToWorld [_dx, 0, _dist]);
    _src setParticleClass _class;
    _src setDropInterval 0.03;
    _srcs pushBack _src;
} forEach [["RTI_HeatSpotTest", -_side], ["RTI_HeatSpotTestE", _side]];

[{{deleteVehicle _x} forEach _this}, _srcs, 10] call CBA_fnc_waitAndExecute;

systemChat format ["[RTI] Test: %1 m onde 10 sn. SOL = emissive yok, SAG = emissive var. Termalde hangisi parlak?", _dist];

_srcs
