/*
    Fonksiyon: RTI_fnc_vehViewTick
    Çalışma yeri: İstemci (1 sn'lik CBA PFH)

    Kameranın (oyuncu, Zeus, araç) yakınındaki araçların güncel motor / tekerlek / namlu ısısını
    yayınlanmış durumdan hesaplar ve iki yoldan uygular:
      1) setVehicleTIPars (komut varsa): oyunun kendi termal parametreleri
      2) Sıcak noktalar (spot modülü): motor / egzoz / namlu üstünde ısıya göre parlayan leke
         (yalnızca en yakın RTI_spot_maxVehicles araç)
    Yayınlanmış durumu olmayan araca dokunmaz (oyunun kendi değerleri kalır).

    1) her zaman yazılır (görüş modundan bağımsız); 2) yalnızca termaldeyken. Termal kapalıyken sıcak noktalar
    silinir (normal görüşte leke görünmesin).

    Parametreler: yok
    Dönüş: yok
*/

if (!RTI_veh_enabled) exitWith {RTI_veh_applyList = []};

// Oyunun araç termal parametresi (setVehicleTIPars) görüş modundan BAĞIMSIZ yazılır: nesnede kalır, termal hangi
// kameradan açılırsa açılsın (nişangah, Zeus, araç optiği) aynı araç aynı görünür. Sıcak nokta lekeleri ise normal
// görüşte de göründüğü için yalnızca termaldeyken üretilir.
private _thermal = call RTI_fnc_inThermal;

if (!_thermal) then {
    call RTI_fnc_spotClearAll;
};

// Ortam modeli (20 sn'de bir yenilenir) -> güneşte duran araç gövdesi motor kapalıyken de ısınmış sayılır
// (gerçek güneş yükü: gecikmeli, öğleden sonra tepe; RTI_fnc_envSolar).
[] call RTI_fnc_envUpdate;

private _solarFloor = if (RTI_env_enabled) then {(RTI_env_k select 3) * RTI_env_vehSolar} else {0};

private _now = serverTime;
private _map = RTI_veh_parMapArr;
private _k = RTI_veh_coolMult / 0.6931;
private _cam = positionCameraToWorld [0, 0, 0];

// En yakından uzağa: [uzaklık, indeks] çiftleri sayısal sıralanır (nesne karşılaştırması yok).
private _list = _cam nearEntities [["LandVehicle", "Air", "Ship"], RTI_veh_viewDist];
private _order = [];

{
    _order pushBack [_cam distance _x, _forEachIndex];
} forEach _list;

_order sort true;

private _seen = [];
private _apply = [];

{
    _x params ["_dist", "_index"];

    private _veh = _list select _index;

    private _stEng = _veh getVariable ["RTI_eng", []];
    private _stWhl = _veh getVariable ["RTI_whl", []];
    private _stWpn = _veh getVariable ["RTI_wpn", []];

    if !((_stEng isEqualTo []) && {_stWhl isEqualTo []} && {_stWpn isEqualTo []}) then {
        private _profile = [_veh] call RTI_fnc_vehProfile;
        _profile params ["_engUp", "_engHalf", "_whlUp", "_whlHalf", "_wpnHalf"];

        private _eng = if (_stEng isEqualTo []) then {0} else {[_stEng, _now, _engUp, _engHalf * _k] call RTI_fnc_vehHeat};
        private _whl = if (_stWhl isEqualTo []) then {0} else {[_stWhl, _now, _whlUp, _whlHalf * _k] call RTI_fnc_vehHeat};
        private _wpn = if (_stWpn isEqualTo []) then {0} else {[_stWpn, _now, _wpnHalf * _k, _wpnHalf * _k] call RTI_fnc_vehHeat};

        if (RTI_cap_setVehicleTIPars) then {
            private _pars = [0, 0, 0];
            // Gövde: motor ısısının yalnızca "gövde payı" kadarı (bölgesel ısı sıcak nokta lekesiyle verilir) + güneş tabanı.
            // Sıcak nokta (spot) gerçek motor ısısını kullanır.
            // Ölçek: oyun değeri ~0.1'de tam beyaz (ölçüldü). Model 0..1 -> oyun 0..RTI_veh_parScale, 0.001 adım.
            private _sc = RTI_veh_parScale;
            _pars set [_map select 0, (round (((_eng * RTI_veh_bodyShare) max _solarFloor) * _sc * 1000)) / 1000];
            _pars set [_map select 1, (round (_whl * _sc * 1000)) / 1000];
            _pars set [_map select 2, (round (_wpn * _sc * 1000)) / 1000];

            // Oyun aracın termal değerini kendi simülasyonunda sürekli geri yazıyor (gözlem 0.11.0: tek seferlik yazım
            // uzaklaşınca / hareket edince kayboluyor). Bu yüzden değer burada yalnızca HESAPLANIR; her karede
            // RTI_fnc_vehApplyFrame yazar.
            _apply pushBack [_veh, _pars];
        };

        if (_thermal && {RTI_spot_enabled} && {(count _seen) < RTI_spot_maxVehicles} && {alive _veh}) then {
            _seen pushBack _veh;
            [_veh, _eng, _wpn, _dist] call RTI_fnc_spotUpdate;
        };
    };
} forEach _order;

// Her karede yazılacak liste (en yakın 30 araç).
RTI_veh_applyList = _apply select [0, 30];

// Menzilden çıkan, sıcak nokta limitine takılan ya da yok olan araçların noktalarını kaldır.
{
    if !(_x in _seen) then {[_x] call RTI_fnc_spotClear};
} forEach +RTI_spot_vehicles;
