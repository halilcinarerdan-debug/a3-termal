/*
    Fonksiyon: RTI_fnc_tiGet
    Çalışma yeri: İstemci

    getTIParameters çıktısından adı verilen parametrenin şu anki değerini okur (ad büyük/küçük harf duyarsız).

    Parametreler:
        0: STRING - parametre adı (ör. "OutputRangeStart")
        1: ANY    - bulunamazsa dönecek değer

    Dönüş: ANY
*/

params ["_name", ["_default", -1]];

private _found = (call RTI_getTIParams) select {_x isEqualType [] && {(count _x) >= 2} && {(_x select 0) == _name}};

if (_found isEqualTo []) exitWith {_default};

(_found select 0) select 1
