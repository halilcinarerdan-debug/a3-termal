/*
    Fonksiyon: RTI_fnc_coreCaps
    Çalışma yeri: TÜM makineler (XEH_preInit.sqf çağırır)

    Bu oyun sürümünde hangi komutların var olduğunu çalışma anında tespit eder (supportInfo).
    Komutlar doğrudan yazılmaz; yalnızca varsa derlenen ince sarmalayıcılar kullanılır:
    komut yoksa mod çökmez, ilgili özellik sessizce devre dışı kalır ve RPT'ye yazılır.

    Tanımladığı değişkenler:
        RTI_cap_setTIParameter  BOOL    RTI_setTIParam  CODE  ["Ad", değer] call RTI_setTIParam
        RTI_cap_getTIParameters BOOL    RTI_getTIParams CODE  call RTI_getTIParams -> [[ad, değer], ...]
        RTI_cap_getTerrainGrid  BOOL    RTI_getTerrainGrid CODE call RTI_getTerrainGrid -> NUMBER (yoksa -1)
        RTI_cap_a3ti            BOOL    A3TI (A3 Thermal Improvement) yüklü mü

    Parametreler: yok
    Dönüş: yok
*/

if (!isNil "RTI_cap_ready") exitWith {};

private _info = (supportInfo "") apply {toLower _x};
private _has = {
    params ["_name"];
    (_info findIf {(_x find _name) >= 0}) >= 0
};

// Motorun termal parametreleri: setTIParameter / getTIParameters. İmza oyundan okunur (tekli dizi mi, ikili mi).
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

// Dönüş biçimi belgesiz: HashMap ise [ad, değer] çiftlerine çevrilir.
RTI_getTIParams = if (RTI_cap_getTIParameters) then {
    compile "private _r = getTIParameters; if (_r isEqualType createHashMap) then {(keys _r) apply {[_x, _r get _x]}} else {_r}"
} else {
    {[]}
};

// Arazi ızgarası (çimen / clutter ayrıntısı): mevcut değer okunabiliyorsa termalden çıkınca aynen geri yüklenir.
RTI_cap_getTerrainGrid = ["getterraingrid"] call _has;
RTI_getTerrainGrid = if (RTI_cap_getTerrainGrid) then {
    compile "getTerrainGrid"
} else {
    {-1}
};

// A3TI yüklü mü? CfgPatches sınıf adını bilmiyoruz: adında "a3ti" geçen herhangi bir sınıf.
RTI_a3tiPatches = (configProperties [configFile >> "CfgPatches", "(toLower (configName _x)) find 'a3ti' >= 0", true]) apply {configName _x};
RTI_cap_a3ti = RTI_a3tiPatches isNotEqualTo [];

RTI_cap_ready = true;

diag_log format ["[RTI] setTIParameter=%1 (imza %2) getTIParameters=%3 getTerrainGrid=%4 | CBA=%5",
    RTI_cap_setTIParameter, RTI_tiSig, RTI_cap_getTIParameters, RTI_cap_getTerrainGrid,
    isClass (configFile >> "CfgPatches" >> "cba_main")];
diag_log format ["[RTI] A3TI tespiti: %1 | eslesen CfgPatches: %2", RTI_cap_a3ti, RTI_a3tiPatches];
