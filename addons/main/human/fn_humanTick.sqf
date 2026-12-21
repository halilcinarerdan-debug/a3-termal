/*
    Fonksiyon: RTI_fnc_humanTick
    Çalışma yeri: İstemci (1 sn'lik CBA PFH)

    Kameranın yakınındaki askerlerin termal çarpanlarını [canlılık, hareket, metabolizma] yazar (görüş modundan bağımsız,
    nesnede kalır; nişangah ve Zeus aynı görünür).

    Taban: askeri ilk gördüğümüzde oyunun kendi değeri okunur (RTI_humBase) ve her şey ona GÖRE ölçeklenir; böylece
    oyunun yakın plandaki iyi görüntüsü korunur, yalnızca zamanla değişim eklenir.

    Model (tahmini, gerçek fizyolojiye göre):
      efor E (0..1): hıza göre hedef (koşu ~6.5 m/s = 1), ısınma tau 90 sn, soğuma tau 240 sn
      canlılık    = taban * ölüSoğuma
      hareket     = E (ölüde 0)
      metabolizma = taban * (dinlenme + (1 - dinlenme) * E) * ölüSoğuma
      ölüSoğuma   = 0.5 ^ (ölümden beri geçen süre / yarı-ömür); ölüm zamanı bilinmiyorsa (JIP) soğuk kabul edilir

    Parametreler: yok
    Dönüş: yok
*/

if (!RTI_human_enabled) exitWith {};

private _cam = positionCameraToWorld [0, 0, 0];
private _units = (_cam nearEntities [["CAManBase"], RTI_human_dist]) + (allDeadMen select {(_x isKindOf "CAManBase") && {(_x distance _cam) < RTI_human_dist}});

_units = _units arrayIntersect _units;

if ((count _units) > 60) then {
    _units = ([_units, [], {_x distance _cam}, "ASCEND"] call BIS_fnc_sortBy) select [0, 60];
};

private _now = time;
private _half = (RTI_human_deadHalf max 1) * 60;

{
    private _u = _x;

    private _base = _u getVariable ["RTI_humBase", []];
    if (_base isEqualTo []) then {
        _base = [_u] call RTI_getTIPars;
        if !(_base isEqualType [] && {(count _base) >= 3}) then {_base = [1, 1, 1]};
        _u setVariable ["RTI_humBase", _base];
    };
    _base params ["_bA", "_bM", "_bMet"];

    private _pars = [];

    if (alive _u) then {
        (_u getVariable ["RTI_humE", [0, _now]]) params ["_e", "_t"];

        private _dt = (_now - _t) max 0;
        private _target = (((vectorMagnitude (velocity _u)) / 6.5) min 1) max 0;
        private _tau = [240, 90] select (_target > _e);
        _e = _e + ((_target - _e) * (1 - (exp (-(_dt / _tau)))));
        _u setVariable ["RTI_humE", [_e, _now]];

        _pars = [_bA, _e, _bMet * (RTI_human_restMet + ((1 - RTI_human_restMet) * _e))];
    } else {
        private _deathT = _u getVariable ["RTI_deathT", -1e9];
        private _cool = 0.5 ^ (((_now - _deathT) max 0) / _half);
        _pars = [_bA * _cool, 0, _bMet * RTI_human_restMet * _cool];
    };

    _pars = _pars apply {(round (_x * 50)) / 50};

    (_u getVariable ["RTI_humLast", [[], -99]]) params ["_lastPars", "_lastT"];
    if ((_lastPars isNotEqualTo _pars) || {(diag_tickTime - _lastT) > 10}) then {
        [_u, _pars] call RTI_setTIPars;
        _u setVariable ["RTI_humLast", [_pars, diag_tickTime]];
    };
} forEach _units;
