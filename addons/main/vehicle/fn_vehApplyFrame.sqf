/*
    Fonksiyon: RTI_fnc_vehApplyFrame
    Çalışma yeri: İstemci (her kare, CBA PFH gecikme 0)

    RTI_fnc_vehViewTick'in saniyede bir hesapladığı araç termal değerlerini (RTI_veh_applyList = [[araç, [a,b,c]], ...])
    HER KAREDE setVehicleTIPars ile yazar. Neden: oyun aracın termal değerini kendi simülasyonunda geri yazıyor; tek seferlik
    yazım uzaklaşınca / hareket edince kayboluyordu (0.11.0 gözlemi). En fazla 30 araç.

    Parametreler: yok
    Dönüş: yok
*/

{
    _x params ["_veh", "_pars"];
    if (!isNull _veh) then {_veh setVehicleTIPars _pars};
} forEach RTI_veh_applyList;
