/*
    Fonksiyon: RTI_fnc_matRestore
    Çalışma yeri: İstemci

    Bir askerin özgün giysi malzemelerini geri koyar ve izleme durumunu temizler.

    Parametreler:
        0: OBJECT - asker

    Dönüş: yok
*/

params ["_u"];

if (!isNull _u) then {
    private _state = _u getVariable ["RTI_matState", []];

    if (_state isNotEqualTo []) then {
        _state params ["", "_orig", "_idx"];
        {
            _u setObjectMaterial [_x, _orig param [_x, ""]];
        } forEach _idx;
    };

    _u setVariable ["RTI_matState", nil];
};

RTI_mat_units = RTI_mat_units - [_u] - [objNull];
