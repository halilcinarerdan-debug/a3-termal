/*
    XEH_postInit.sqf
    Mission başlarken, objeler oluşturulduktan sonra çalışır (JIP dahil).
    Her şey oyuncu ekranıyla ilgili: sunucuda / headless client'ta yapacak iş yok.
*/

if (!hasInterface) exitWith {};

call RTI_fnc_tiPostInit;
call RTI_fnc_corePostInit;
