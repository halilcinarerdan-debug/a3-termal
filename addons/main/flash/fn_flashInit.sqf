/*
    Fonksiyon: RTI_fnc_flashInit
    Çalışma yeri: İstemci (XEH_preInit.sqf çağırır; sunucuda / HC'de kayıt yapılmaz)

    Yerel birimlerin ve araçların "fired" olayına flaş işleyicisini bağlar. Fired olayı yalnızca atıcının yerel
    olduğu makinede çalışır; işleyici yalnızca atıcı bu makinedeki oyuncuysa (ya da oyuncunun kullandığı araç
    silahıysa) iş yapar. CBA sınıf olayları nesneler oluşmadan önce (preInit) eklenmeli.

    Parametreler: yok
    Dönüş: yok
*/

if (!hasInterface) exitWith {};

{
    [_x, "fired", {
        _this call RTI_fnc_flashOnFired;
    }] call CBA_fnc_addClassEventHandler;
} forEach ["CAManBase", "LandVehicle", "Air", "Ship"];
