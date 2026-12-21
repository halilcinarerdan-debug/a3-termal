/*
    Fonksiyon: RTI_fnc_matRestoreAll
    Çalışma yeri: İstemci

    Malzemesi değiştirilmiş tüm askerleri özgün haline döndürür (termalden çıkınca / ayar kapanınca).

    Parametreler: yok
    Dönüş: yok
*/

{
    [_x] call RTI_fnc_matRestore;
} forEach +RTI_mat_units;

RTI_mat_units = [];
