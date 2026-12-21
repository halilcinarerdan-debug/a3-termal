/*
    Fonksiyon: RTI_fnc_tiClutter
    Çalışma yeri: İstemci (görüş modu olayı, zorlama tuşu, ayar değişimi)

    Termale girince arazi ızgarasını "Termalde çimen ayrıntısı" değerine çeker; çıkınca girmeden önceki değere
    (okunabiliyorsa getTerrainGrid, yoksa "yedek" ayar) geri yükler. Aynı durum tekrar gelirse hiçbir şey yapmaz.

    Parametreler:
        0: BOOL - true termalde, false değil
    Dönüş: yok
*/

params [["_on", false, [false]]];

private _applied = missionNamespace getVariable ["RTI_ti_gridSaved", -1];

if (_on) then {
    if (RTI_ti_grass < 0 || {_applied >= 0}) exitWith {};
    private _now = call RTI_getTerrainGrid;
    if (_now <= 0) then {_now = RTI_ti_grassRestore};
    RTI_ti_gridSaved = _now;
    if (_now != RTI_ti_grass) then {setTerrainGrid RTI_ti_grass};
    if (RTI_core_debug) then {diag_log format ["[RTI][GRID] termal: %1 -> %2", _now, RTI_ti_grass]};
} else {
    if (_applied < 0) exitWith {};
    RTI_ti_gridSaved = -1;
    setTerrainGrid _applied;
    if (RTI_core_debug) then {diag_log format ["[RTI][GRID] normal: %1", _applied]};
};
