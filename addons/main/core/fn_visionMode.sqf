/*
    Fonksiyon: RTI_fnc_visionMode
    Çalışma yeri: İstemci

    Oyuncunun şu an kullandığı görüşün modu ve FLIR indeksi. Araçtaysa oturduğu koltuğun (sürücü / taret) görüşü
    sorulur (vehicle currentVisionMode turretPath), yayaysa silahın / optiğin (currentVisionMode [birim]).

    Parametreler: yok
    Dönüş: ARRAY [görüşModu (0 normal, 1 NVG, 2 termal), flirIndeksi, taretYolu (yayada [])]
*/

private _veh = vehicle player;
if (_veh isEqualTo player) exitWith {
    ((currentVisionMode [player]) select [0, 2]) + [[]]
};

private _role = assignedVehicleRole player;
private _path = switch (toLower (_role param [0, ""])) do {
    case "driver": {[-1]};
    case "turret": {_role param [1, []]};
    default {[]};
};
// Yük bölmesinden ateş (FFV) ya da rol okunamadı: birimin kendi görüşü.
if (_path isEqualTo []) exitWith {
    ((currentVisionMode [player]) select [0, 2]) + [[]]
};

private _r = _veh currentVisionMode _path;
if ((_r param [0, -1]) < 0) then {_r = currentVisionMode [player]};
[_r param [0, 0], _r param [1, 0], _path]
