/*
    Fonksiyon: RTI_fnc_matTick
    Çalışma yeri: İstemci (1 sn'lik CBA PFH)

    Termaldeyken kameranın yakınındaki askerlerin üniforma malzemesini (hiddenSelections) giysi ısı seviyesine
    göre kendi termal malzememizle değiştirir (setObjectMaterial, YEREL etki: başka oyuncular etkilenmez).
    Termal kapanınca / ayar kapanınca tüm özgün malzemeler geri konur.

    Değiştirilmeyen seçimler: insignia / clan / identity / face (yama ve kimlik). Kafa / yüz ayrı modeldir.
    Durum (askerde, yerel): RTI_matState = [üniforma, özgünMalzemeler, indeksler, sonSeviye]

    Parametreler: yok
    Dönüş: yok
*/

if (!RTI_mat_enabled || {!(call RTI_fnc_inThermal)}) exitWith {
    if (RTI_mat_units isNotEqualTo []) then {call RTI_fnc_matRestoreAll};
};

[] call RTI_fnc_envUpdate;

private _cam = positionCameraToWorld [0, 0, 0];
private _units = (_cam nearEntities [["CAManBase"], RTI_mat_dist]) + (allDeadMen select {(_x isKindOf "CAManBase") && {(_x distance _cam) < RTI_mat_dist}});
_units = _units arrayIntersect _units;

if ((count _units) > 40) then {
    _units = ([_units, [], {_x distance _cam}, "ASCEND"] call BIS_fnc_sortBy) select [0, 40];
};

// Menzilden çıkanları geri al.
{
    if !(_x in _units) then {[_x] call RTI_fnc_matRestore};
} forEach +RTI_mat_units;

private _now = time;

{
    private _u = _x;
    private _state = _u getVariable ["RTI_matState", []];

    // Üniforma değiştiyse (ölüm, giyinme) eski durum geçersiz: yeni üniformanın malzemeleri özgün sayılır.
    if (_state isNotEqualTo [] && {(_state select 0) isNotEqualTo (uniform _u)}) then {
        _state = [];
        _u setVariable ["RTI_matState", nil];
    };

    if (_state isEqualTo []) then {
        private _sel = getArray (configOf _u >> "hiddenSelections");
        private _idx = [];

        {
            private _n = toLower _x;
            if (["insignia", "clan", "identity", "face"] findIf {(_n find _x) >= 0} < 0) then {_idx pushBack _forEachIndex};
        } forEach _sel;

        // Özgün malzeme: önce nesnenin şimdiki malzemesi, boşsa config'teki hiddenSelectionsMaterials (geri dönüşte boş
        // yazmak modelin kendi malzemesine dönmeyebilir; bunu oyunda normal görüşte kontrol et).
        private _cur = getObjectMaterials _u;
        private _cfg = getArray (configOf _u >> "hiddenSelectionsMaterials");
        private _orig = [];
        for "_i" from 0 to ((count _sel) - 1) do {
            private _m = _cur param [_i, ""];
            if (_m isEqualTo "") then {_m = _cfg param [_i, ""]};
            _orig pushBack _m;
        };

        _state = [uniform _u, _orig, _idx, -1];

        if (RTI_core_debug) then {
            diag_log format ["[RTI][MAT] %1 (%2) | secimler %3 -> degisecek %4 | ozgun %5", typeOf _u, uniform _u, _sel, _idx, _state select 1];
        };
    };

    _state params ["", "", "_idx", "_lastLevel"];

    if (_idx isNotEqualTo []) then {
        private _level = [_u, _now] call RTI_fnc_matLevel;

        if (_level != _lastLevel) then {
            private _mat = format ["\z\rti\addons\main\data\rti_ti_cloth_%1.rvmat", _level];
            {
                _u setObjectMaterial [_x, _mat];
            } forEach _idx;
            _state set [3, _level];
        };

        RTI_mat_units pushBackUnique _u;
    };

    _u setVariable ["RTI_matState", _state];
} forEach _units;
