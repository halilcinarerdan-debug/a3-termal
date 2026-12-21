/*
    Fonksiyon: RTI_fnc_flashOnFired
    Çalışma yeri: atıcının YEREL olduğu istemci (CBA sınıf olayı "fired")

    Atıcı bu makinedeki oyuncuysa (yaya ya da araç silahı) ve termaldeyse:
      - biçime göre tek karelik bant (nişangahın üstünde) ve/veya tüm görüntü parlaması (nişangah maskesinin altında)
      - geri tepme bulanıklığı
    Başka birimlerin atışında hiçbir şey yapılmaz.

    Parametreler: CBA/BIS "Fired" olayı ile aynı
        0: OBJECT - atıcı (birim ya da araç)
        1: STRING - silah
        4: STRING - mühimmat
        7: OBJECT - atan kişi (araç silahında nişancı)
    Dönüş: yok
*/

params ["_unit", "_weapon", "", "", "_ammo", "", "", ["_gunner", objNull]];

if (!RTI_flash_enabled || {!RTI_flash_own} || {isNull player}) exitWith {};
if !((_unit isEqualTo player) || {_gunner isEqualTo player}) exitWith {};
if !(call RTI_fnc_inThermal) exitWith {};
// PiP mercekli optik: ana ekran normal görüntüdür.
if ([player] call RTI_fnc_excluded) exitWith {};

private _intensity = [_unit, _weapon, _ammo] call RTI_fnc_flashIntensity;

if (RTI_flash_style in [0, 2]) then {[_intensity] call RTI_fnc_flashFrame};
if (RTI_flash_style in [1, 2]) then {[_intensity] call RTI_fnc_flashUnder};
[_intensity] call RTI_fnc_flashSoft;
[_intensity] call RTI_fnc_flashRecoil;

if (RTI_core_debug) then {
    diag_log format ["[RTI][FLASH] %1 | %2 | siddet %3", typeOf _unit, _ammo, _intensity toFixed 2];
};
