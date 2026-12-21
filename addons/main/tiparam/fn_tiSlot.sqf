/*
    Fonksiyon: RTI_fnc_tiSlot
    Çalışma yeri: İstemci

    Oyuncunun şu an baktığı optiğin hangi profile düştüğünü bulur ve o profilin ayarlarını döner.
    Sıra: Profil 1 > Profil 2 > Profil 3 (listeleri) > Profil 3 "tüm hava araçları" > Genel.
    Eşleşme: araç sınıfı (isKindOf, üst sınıflar dahil) ya da silah / optik / dürbün / araç silahı sınıf adı.
    Dönüşteki numara: 1 = Genel, 2-4 = Profil 1-3.
    Sonuç aynı durum için önbellekten gelir (RTI_slotSig; ayar değişince sıfırlanır).

    Parametreler: yok
    Dönüş: ARRAY [slot, aktif, gürültü, tane, bulanıklık, kenar, kontrast, pastel, odak]
*/

private _veh = vehicle player;
private _inVeh = _veh isNotEqualTo player;
private _sig = [_veh, currentWeapon player, currentWeapon _veh, primaryWeaponItems player, handgunItems player, secondaryWeaponItems player];
if (_sig isEqualTo (missionNamespace getVariable ["RTI_slotSig", []])) exitWith {RTI_slotCache};

private _names = ([currentWeapon player, binocular player] + (primaryWeaponItems player) + (handgunItems player) + (secondaryWeaponItems player)) apply {toLower _x};
_names = _names - [""];
if (_inVeh) then {
    _names pushBack (toLower (typeOf _veh));
    _names pushBack (toLower (currentWeapon _veh));
};

private _match = {
    params ["_n"];
    private _list = (missionNamespace getVariable [format ["RTI_s%1_classes", _n], ""]) splitString ", ;";
    (_list findIf {((toLower _x) in _names) || {_inVeh && {_veh isKindOf _x}}}) >= 0
};

private _slot = 1;
{
    if (_x call _match) exitWith {_slot = _x};
} forEach [2, 3, 4];
if (_slot == 1 && {_inVeh} && {RTI_s4_allAir} && {_veh isKindOf "Air"}) then {_slot = 4};

private _get = {missionNamespace getVariable [format ["RTI_s%1_%2", _slot, _this], 0]};
RTI_slotCache = [
    _slot,
    "on" call _get,
    (("noise" call _get) max 0) min 1,
    (("grain" call _get) max 1) min 4,
    (("blur" call _get) max 0) min 1,
    (("edge" call _get) max 0) min 1,
    (("contrast" call _get) max 0) min 1,
    (("pastel" call _get) max 0) min 1,
    (("focus" call _get) max 0) min 1
];
RTI_slotSig = _sig;
RTI_slotCache
