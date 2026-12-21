/*
    Fonksiyon: RTI_fnc_tiMatTest
    Çalışma yeri: İstemci (debug konsolu)

    DENEY: Bir askerin (ya da aracın) giysi / gövde MALZEMESİNİ yerel olarak kendi termal malzememizle değiştirir,
    süre bitince geri alır. Soru: Arma 3'te giysi serin, yüz / eller sıcak görünümü malzeme değişimiyle yapılabilir mi?

      Malzemeler (\z\rti\addons\main\data\):
        "cool" : metabolizma 0.30 (serin giysi)     "warm" : 0.65     "hot" : her kanal 1 (tam sıcak, kontrol)
      Yüz / kafa ayrı modeldir ve değiştirilmez -> "cool" ile giysi kararıp yüz parlak kalıyorsa yöntem çalışıyor.

    Kullanım (imleç askerde / araçta, TERMALDEN bakarken):
        ["cool"] call RTI_fnc_tiMatTest;            // tüm hiddenSelections, 20 sn
        ["hot", 30] call RTI_fnc_tiMatTest;          // kontrol: asker bembeyaz olmalı
        ["cool", 20, 0] call RTI_fnc_tiMatTest;      // yalnızca 0. seçim

    Parametreler:
        0: STRING - "cool" / "warm" / "hot"
        1: NUMBER - süre (sn), varsayılan 20
        2: NUMBER - seçim indeksi, -1 = hepsi (varsayılan)
        3: OBJECT - hedef, varsayılan RTI_fnc_target (Zeus: seçili nesne, yoksa imleç)

    Dönüş: yok
*/

params [["_variant", "cool", [""]], ["_seconds", 20, [0]], ["_index", -1, [0]], ["_obj", objNull, [objNull]]];

if (isNull _obj) then {_obj = call RTI_fnc_target};

if (isNull _obj) exitWith {systemChat "[RTI] tiMatTest: hedef yok (Zeus: askeri tıklayıp seç; nişangah: imleci askere tut)."};

private _sel = getArray (configOf _obj >> "hiddenSelections");
private _orig = getObjectMaterials _obj;
private _tex = getObjectTextures _obj;

diag_log format ["[RTI][MAT] %1 | hiddenSelections=%2 | malzemeler=%3 | dokular=%4", typeOf _obj, _sel, _orig, _tex];

if (_sel isEqualTo []) exitWith {
    systemChat format ["[RTI] tiMatTest: %1 için hiddenSelections yok, malzeme değiştirilemez.", typeOf _obj];
};

private _mat = format ["\z\rti\addons\main\data\rti_ti_%1.rvmat", _variant];
private _idx = if (_index < 0) then {
    private _a = [];
    for "_i" from 0 to ((count _sel) - 1) do {_a pushBack _i};
    _a
} else {[_index]};

{
    _obj setObjectMaterial [_x, _mat];
} forEach _idx;

systemChat format ["[RTI] tiMatTest: %1 -> '%2', seçimler %3 (%4), %5 sn. Termalden bak: giysi değişti mi, yüz aynı mı?", typeOf _obj, _variant, _idx, _idx apply {_sel param [_x, "?"]}, _seconds];

[{
    params ["_obj", "_idx", "_orig"];
    if (isNull _obj) exitWith {};
    {
        _obj setObjectMaterial [_x, _orig param [_x, ""]];
    } forEach _idx;
    systemChat "[RTI] tiMatTest: malzemeler geri alındı.";
}, [_obj, _idx, _orig], _seconds] call CBA_fnc_waitAndExecute;
