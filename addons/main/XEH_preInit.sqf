/*
    XEH_preInit.sqf
    TÜM makinelerde (sunucu + istemci + HC), objeler oluşmadan önce çalışır.
    - CBA ayarları burada kaydedilir (sunucu da kaydetmek zorunda: global ayarlar sunucudan senkronlanır).
    - CBA sınıf olay işleyicileri (fired) BURADA eklenmeli.
*/

call RTI_fnc_coreInitSettings;
call RTI_fnc_coreCaps;

call RTI_fnc_flashInitSettings;
call RTI_fnc_flashInit;

call RTI_fnc_tiInitSettings;
