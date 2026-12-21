/*
    Fonksiyon: RTI_fnc_tiLadder
    Çalışma yeri: İstemci (debug konsolu:  ["start"] call RTI_fnc_tiLadder;)

    ÖLÇÜM: motor termal parametrelerinden birini adım adım dener (her adım 5 sn), sohbete ve RPT'ye ([RTI][TILADDER]) yazar,
    sonunda başlangıç değerlerine döner. Zeus dahil herhangi bir termal görüntüde, ağaç/bina ve bir asker/araç görünürken çalıştır.
    Histogram ölçüm süresince KAPALI tutulur (sabit aralık), yoksa motor aralığı kendisi kaydırır.

    Modlar:
        "start" : OutputRangeStart 0 -> 0.8   (genişlik oyunun değerinde)
        "width" : OutputRangeWidth 0.8 -> 0.05 (başlangıç oyunun değerinde)

    Bana yaz: hangi adımda ağaç/binalar koyulaşıyor, hangi adımda asker/araç da kararmaya başlıyor.

    Parametreler:
        0: STRING - "start" ya da "width"
        1: NUMBER - adım süresi, sn (varsayılan 5)

    Dönüş: yok
*/

params [["_mode", "start", [""]], ["_stepSeconds", 5, [0]]];

if !(missionNamespace getVariable ["RTI_cap_setTIParameter", false]) exitWith {
    systemChat "[RTI] setTIParameter bu oyun surumunde yok.";
};

if (missionNamespace getVariable ["RTI_ladder_running", false]) exitWith {
    systemChat "[RTI] Bir olcum zaten calisiyor; bitmesini bekle.";
};

RTI_ladder_running = true;

[_mode, _stepSeconds] spawn {
    params ["_mode", "_stepSeconds"];

    private _before = +(call RTI_getTIParams);
    private _name = ["OutputRangeStart", "OutputRangeWidth"] select (_mode isEqualTo "width");
    private _steps = [[0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8], [0.8, 0.6, 0.4, 0.3, 0.2, 0.1, 0.05]] select (_mode isEqualTo "width");

    ["UpdateHistogram", 0] call RTI_setTIParam;

    {
        [_name, _x] call RTI_setTIParam;

        private _msg = format ["TERMAL %1: adim %2/%3 -> %4 (histogram kapali)", _name, _forEachIndex + 1, count _steps, _x];
        systemChat ("[RTI] " + _msg);
        diag_log ("[RTI][TILADDER] " + _msg);

        uiSleep _stepSeconds;
    } forEach _steps;

    {
        if (_x isEqualType [] && {(count _x) >= 2}) then {[_x select 0, _x select 1] call RTI_setTIParam};
    } forEach _before;

    systemChat "[RTI] Termal olcumu bitti (baslangic degerlerine donuldu). Agac/bina hangi adimda koyulasti, asker/arac hangi adimda karardi? Yaz.";

    RTI_ladder_running = false;
};
