/*
    Fonksiyon: RTI_fnc_matLevel
    Çalışma yeri: İstemci (saf hesap)

    Bir askerin giysi ısı seviyesi (1..9 -> rti_ti_cloth_<n>.rvmat, metabolizma n/10).

      giysi = taban + 0.3 * efor + hava etkisi
        efor: hız (koşu ~6.5 m/s = 1) ile ısınma tau 90 sn, soğuma tau 240 sn
        hava: soğuk havada giysi yüzeyi serinler (her 10 °C altı için -0.05), sıcakta ısınır
      gizli üniforma (ghillie / Viper / CTRG stealth): 0.1 sabit
      ölü: 0.5 ^ (geçen süre / 45 dk) ile söner

    Parametreler:
        0: OBJECT - asker
        1: NUMBER - şimdiki zaman (time)

    Dönüş: NUMBER - 1..9
*/

params ["_u", "_now"];

private _uniform = toLower (uniform _u);
if (["ghillie", "viper", "stealth", "_ctrg_soldier"] findIf {(_uniform find _x) >= 0} >= 0) exitWith {1};

private _value = 0;

if (alive _u) then {
    (_u getVariable ["RTI_matE", [0, _now]]) params ["_e", "_t"];

    private _dt = (_now - _t) max 0;
    private _target = (((vectorMagnitude (velocity _u)) / 6.5) min 1) max 0;
    private _tau = [240, 90] select (_target > _e);
    _e = _e + ((_target - _e) * (1 - (exp (-(_dt / _tau)))));
    _u setVariable ["RTI_matE", [_e, _now]];

    private _air = RTI_env_k param [4, 15];
    _value = RTI_mat_base + (0.3 * _e) + (((_air - 15) / 10) * 0.05);
} else {
    private _deathT = _u getVariable ["RTI_deathT", -1e9];
    _value = RTI_mat_base * (0.5 ^ (((_now - _deathT) max 0) / 2700));
};

((round (_value * 10)) max 1) min 9
