/*
    Fonksiyon: RTI_fnc_coreCaps
    Çalışma yeri: TÜM makineler (XEH_preInit.sqf çağırır)

    Bu oyun sürümünde hangi termal komutlarının var olduğunu çalışma anında tespit eder.
    Komutlar doğrudan yazılmaz; yalnızca varsa derlenen ince sarmalayıcılar kullanılır:
    komut yoksa mod çökmez, ilgili özellik sessizce devre dışı kalır ve RPT'ye yazılır.

    Tanımladığı değişkenler:
        RTI_cap_setVehicleTIPars  BOOL
        RTI_cap_getVehicleTIPars  BOOL
        RTI_setTIPars             CODE   [araç, [a,b,c]] call RTI_setTIPars
        RTI_getTIPars             CODE   [araç] call RTI_getTIPars  -> ARRAY

    Parametreler: yok
    Dönüş: yok
*/

if (!isNil "RTI_cap_ready") exitWith {};

private _info = (supportInfo "") apply {toLower _x};

private _has = {
    params ["_name"];
    (_info findIf {(_x find _name) >= 0}) >= 0
};

RTI_cap_setVehicleTIPars = ["setvehicletipars"] call _has;
RTI_cap_getVehicleTIPars = ["getvehicletipars"] call _has;
RTI_cap_setAperture = ["setaperture"] call _has;

// Motorun termal parametreleri: setTIParameter / getTIParameters. Imza oyundan okunur (tekli dizi mi, ikili mi) ki sozdizimi tahmin edilmesin.
RTI_tiSig = _info select {(_x find "settiparameter") >= 0};
RTI_cap_setTIParameter = RTI_tiSig isNotEqualTo [];
RTI_cap_getTIParameters = ["gettiparameters"] call _has;

RTI_setTIParam = {};
if (RTI_cap_setTIParameter) then {
    RTI_setTIParam = if (((RTI_tiSig select 0) select [0, 2]) isEqualTo "b:") then {
        compile "params ['_n', '_v']; _n setTIParameter _v;"
    } else {
        compile "params ['_n', '_v']; setTIParameter [_n, _v];"
    };
};

// Donus bicimi belgesiz: HashMap ise [ad, deger] ciftlerine cevrilir, degilse oldugu gibi (beklenen: [[ad, deger], ...]).
RTI_getTIParams = if (RTI_cap_getTIParameters) then {
    compile "private _r = getTIParameters; if (_r isEqualType createHashMap) then {(keys _r) apply {[_x, _r get _x]}} else {_r}"
} else {
    {[]}
};

// A3TI (A3 Thermal Improvement) yuklu mu? CfgPatches sinif adini bilmiyoruz: adinda "a3ti" gecen herhangi bir sinif.
RTI_a3tiPatches = (configProperties [configFile >> "CfgPatches", "(toLower (configName _x)) find 'a3ti' >= 0", true]) apply {configName _x};
RTI_cap_a3ti = (count RTI_a3tiPatches) > 0;

RTI_setTIPars = if (RTI_cap_setVehicleTIPars) then {
    compile "params ['_v', '_a']; _v setVehicleTIPars _a;"
} else {
    {}
};

RTI_getTIPars = if (RTI_cap_getVehicleTIPars) then {
    compile "params ['_v']; getVehicleTIPars _v"
} else {
    {[]}
};

// HDR pozu: komut yoksa mod cokmesin diye compile ile sarilir (-1 = otomatige don).
RTI_setAperture = if (RTI_cap_setAperture) then {
    compile "params ['_v']; setAperture _v;"
} else {
    {}
};

// Motorun kendi ortam / yuzey sicakligi: ambientTemperature -> [hava, siyah yuzey, beyaz yuzey] (°C).
// Imzalar oyundan okunur; bir "set" surumu varsa (belgede yok) diag'da gorunur.
RTI_ambientSig = _info select {(_x find "ambienttemperature") >= 0};
RTI_cap_ambientTemperature = (RTI_ambientSig findIf {(_x find "set") < 0}) >= 0;
RTI_getAmbientTemp = if (RTI_cap_ambientTemperature) then {
    compile "private _r = ambientTemperature; if (_r isEqualType []) then {_r} else {[_r]}"
} else {
    {[]}
};

RTI_cap_ready = true;

diag_log format [
    "[RTI] yetenekler | setVehicleTIPars=%1 getVehicleTIPars=%2 setAperture=%4 | CBA=%3",
    RTI_cap_setVehicleTIPars,
    RTI_cap_getVehicleTIPars,
    isClass (configFile >> "CfgPatches" >> "cba_main"),
    RTI_cap_setAperture
];

diag_log format ["[RTI] A3TI tespiti: %1 | eslesen CfgPatches: %2", RTI_cap_a3ti, RTI_a3tiPatches];
diag_log format ["[RTI] setTIParameter=%1 (imza %2) getTIParameters=%3", RTI_cap_setTIParameter, RTI_tiSig, RTI_cap_getTIParameters];
