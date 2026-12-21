/*
    Fonksiyon: RTI_fnc_flashRecoil
    Çalışma yeri: İstemci

    Geri tepme bulanıklığı: atışta çok kısa (~50 ms) dikey ağırlıklı radyal bulanıklık (RadialBlur), sonra ~100 ms'de
    söner. Termal nişangah geri tepmeyle sarsıldığında görüntünün dikey "çekilmesini" hissettirir.
    RadialBlur parametreleri: [gücX, gücY, ortaBölgeX, ortaBölgeY] (BI wiki Post Process Effects).
    DynamicBlur KULLANILMAZ: termalde ekranı kararttığı ölçüldü (0.4.6).

    Parametreler:
        0: NUMBER - şiddet 0..1

    Dönüş: yok
*/

params [["_intensity", 0.5, [0]]];

if (RTI_flash_recoilBlur <= 0) exitWith {};

private _handle = missionNamespace getVariable ["RTI_pp_recoil", -1];

if (_handle < 0) then {
    for "_i" from 0 to 20 do {
        _handle = ppEffectCreate ["RadialBlur", 7700 + _i];
        if (_handle >= 0) exitWith {};
    };
    missionNamespace setVariable ["RTI_pp_recoil", _handle];
};

if (_handle < 0) exitWith {};

private _p = (0.01 + (0.025 * _intensity)) * RTI_flash_recoilBlur;

_handle ppEffectEnable true;
_handle ppEffectAdjust [_p * 0.3, _p, 0.08, 0.08];
_handle ppEffectCommit 0;

private _token = (missionNamespace getVariable ["RTI_recoil_token", 0]) + 1;
missionNamespace setVariable ["RTI_recoil_token", _token];

[{
    params ["_handle", "_token"];
    if (_token != (missionNamespace getVariable ["RTI_recoil_token", 0])) exitWith {};

    _handle ppEffectAdjust [0, 0, 0.08, 0.08];
    _handle ppEffectCommit 0.1;

    [{
        params ["_handle", "_token"];
        if (_token != (missionNamespace getVariable ["RTI_recoil_token", 0])) exitWith {};
        _handle ppEffectEnable false;
    }, [_handle, _token], 0.12] call CBA_fnc_waitAndExecute;
}, [_handle, _token], 0.05] call CBA_fnc_waitAndExecute;
