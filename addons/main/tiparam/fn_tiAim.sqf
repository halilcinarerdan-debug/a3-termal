/*
    Fonksiyon: RTI_fnc_tiAim
    Çalışma yeri: İstemci (termal nişangahtayken saniyede ~20 kez, RTI_fnc_corePostInit)

    Nişangahın merkezinden ileri bir ışın atar (lineIntersectsSurfaces, en çok 4000 m):
      - RTI_aimDist   : nişan alınan yerin mesafesi (gökyüzü = 4000) -> dinamik odak
      - RTI_aimTarget : orada canlı bir insan ya da araç var mı -> nişan göstergesi
    Göstergeyi (minicik nokta) oluşturur / günceller.

    Parametreler:
        0: BOOL - true termal nişangahta; false ise gösterge silinir
    Dönüş: yok
*/

params [["_on", false, [false]]];

// Kontroller kaydedilemez: missionNamespace yerine uiNamespace (1.1.2 "does not support serialization" hatası).
private _ctrl = uiNamespace getVariable ["RTI_aim_ctrl", controlNull];
if (!_on || {RTI_aim_mode == 0 && {RTI_look_focus <= 0}}) exitWith {
    if (!isNull _ctrl) then {ctrlDelete _ctrl};
    uiNamespace setVariable ["RTI_aim_ctrl", controlNull];
};

private _start = AGLToASL (positionCameraToWorld [0, 0, 0]);
private _end = AGLToASL (positionCameraToWorld [0, 0, 4000]);
private _hits = lineIntersectsSurfaces [_start, _end, vehicle player, player, true, 1, "VIEW", "FIRE"];

private _dist = 4000;
private _target = false;
if (_hits isNotEqualTo []) then {
    (_hits select 0) params ["_pos", "", "_obj", "_parent"];
    _dist = _start distance _pos;
    if (!isNull _parent) then {_obj = _parent};
    _target = !isNull _obj && {alive _obj} && {
        (_obj isKindOf "CAManBase") || {_obj isKindOf "LandVehicle"} || {_obj isKindOf "Air"} || {_obj isKindOf "Ship"} || {_obj isKindOf "StaticWeapon"}
    };
};
RTI_aimDist = _dist;
RTI_aimTarget = _target;

if (RTI_aim_mode == 0) exitWith {
    if (!isNull _ctrl) then {ctrlDelete _ctrl};
    uiNamespace setVariable ["RTI_aim_ctrl", controlNull];
};

if (isNull _ctrl) then {
    private _disp = findDisplay 46;
    if (isNull _disp) exitWith {};
    _ctrl = _disp ctrlCreate ["RscText", -1];
    _ctrl ctrlSetText "";
    uiNamespace setVariable ["RTI_aim_ctrl", _ctrl];
};
if (isNull _ctrl) exitWith {};

private _w = RTI_aim_size * pixelW;
private _h = RTI_aim_size * pixelH;
_ctrl ctrlSetPosition [0.5 - (_w / 2), 0.5 + (RTI_aim_offset * safeZoneH) - (_h / 2), _w, _h];

private _color = if (RTI_aim_mode == 1) then {
    [[1, 0.12, 0.12, 0.9], [0.15, 1, 0.15, 0.9]] select _target
} else {
    // Kontrast: beyaz sıcakta sıcak hedef parlak -> koyu nokta; zemin koyu -> açık nokta. Siyah sıcakta tersi.
    private _dark = _target isEqualTo ((call RTI_fnc_polarity) isNotEqualTo 1);
    [[1, 1, 1, 0.9], [0, 0, 0, 0.9]] select _dark
};
_ctrl ctrlSetBackgroundColor _color;
_ctrl ctrlCommit 0;
