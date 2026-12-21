/*
    Fonksiyon: RTI_fnc_palette
    Çalışma yeri: İstemci

    Şu an görülen termal paletin kimliği (setCamUseTI numaraları):
        0 beyaz sıcak, 1 siyah sıcak, 2 açık yeşil sıcak, 3 siyah sıcak / yeşil soğuk,
        4 açık kırmızı sıcak, 5 siyah sıcak / kırmızı soğuk, 6 beyaz sıcak / kırmızı soğuk, 7 renkli termal.
    Oyunun bildirdiği FLIR indeksi bir palet numarası DEĞİL, optiğin kendi thermalMode[] listesindeki sıradır
    (ör. thermalMode[] = {0, 1}: indeks 0 beyaz sıcak, indeks 1 siyah sıcak; {5, 6}: indeks 0 = 5). Bu yüzden liste
    optiğin yapılandırmasından okunur:
      - yaya: optik eklentisi (ItemInfo >> OpticsModes), yoksa silahın kendisi (dürbün, tümleşik optik)
      - araç: koltuğun taret yapılandırması (OpticsIn / ViewOptics), sürücüde aracın ViewOptics'i
    Liste bulunamazsa -1 döner (çağıran FLIR indeksine göre tahmin eder). Sonuç durum değişene kadar önbellekte.

    Parametreler: yok
    Dönüş: NUMBER - palet kimliği ya da -1
*/

(call RTI_fnc_visionMode) params ["", "_flir", "_path"];
private _veh = vehicle player;
private _weapon = currentWeapon player;
private _key = [_veh, _path, _weapon, primaryWeaponItems player, handgunItems player, secondaryWeaponItems player, _flir];
if (_key isEqualTo (missionNamespace getVariable ["RTI_paletteKey", []])) exitWith {RTI_paletteCache};

// Bir yapılandırma ağacında ilk termal mod listesini bulur (kendisi, sonra bilinen optik alt sınıfları).
private _find = {
    params ["_cfg"];
    if (isArray (_cfg >> "thermalMode") && {(getArray (_cfg >> "thermalMode")) isNotEqualTo []}) exitWith {getArray (_cfg >> "thermalMode")};
    private _out = [];
    {
        private _sub = _cfg >> _x;
        if (isClass _sub) then {
            {
                if (isArray (_x >> "thermalMode") && {(getArray (_x >> "thermalMode")) isNotEqualTo []}) exitWith {_out = getArray (_x >> "thermalMode")};
            } forEach ("true" configClasses _sub);
            if (_out isEqualTo [] && {isArray (_sub >> "thermalMode")}) then {_out = getArray (_sub >> "thermalMode")};
        };
        if (_out isNotEqualTo []) exitWith {};
    } forEach ["OpticsModes", "OpticsIn", "ViewOptics"];
    _out
};

private _modes = [];
if (_veh isEqualTo player || {_path isEqualTo []}) then {
    private _items = switch (true) do {
        case (_weapon isEqualTo primaryWeapon player): {primaryWeaponItems player};
        case (_weapon isEqualTo handgunWeapon player): {handgunItems player};
        case (_weapon isEqualTo secondaryWeapon player): {secondaryWeaponItems player};
        default {[]};
    };
    private _optic = _items param [2, ""];
    if (_optic isNotEqualTo "") then {
        _modes = [configFile >> "CfgWeapons" >> _optic >> "ItemInfo"] call _find;
        if (_modes isEqualTo []) then {_modes = [configFile >> "CfgWeapons" >> _optic] call _find};
    };
    if (_modes isEqualTo []) then {_modes = [configFile >> "CfgWeapons" >> _weapon] call _find};
} else {
    private _cfg = configOf _veh;
    if (_path isNotEqualTo [-1]) then {
        {
            private _turrets = "true" configClasses (_cfg >> "Turrets");
            _cfg = _turrets param [_x, configNull];
        } forEach _path;
    };
    if (!isNull _cfg) then {_modes = [_cfg] call _find};
};

private _id = -1;
if (_modes isNotEqualTo []) then {
    _id = _modes param [_flir, _modes select 0];
    if !(_id isEqualType 0) then {_id = -1};
};

RTI_paletteKey = _key;
RTI_paletteCache = _id;
if (RTI_core_debug) then {
    diag_log format ["[RTI][PALET] flir %1 liste %2 -> palet %3 | %4 %5", _flir, _modes, _id, typeOf _veh, _weapon];
};
_id
