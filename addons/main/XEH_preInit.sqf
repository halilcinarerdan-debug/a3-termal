/*
    XEH_preInit.sqf
    TÜM makinelerde (sunucu + istemci + HC), objeler oluşmadan önce çalışır.
    - CBA ayarları burada kaydedilir (sunucu da kaydetmek zorunda: global ayarlar
      sunucudan istemcilere senkronlanır).
    - CBA sınıf olay işleyicileri (Fired) BURADA eklenmeli: nesneler oluşmadan önce
      kaydedilmezse mevcut nesnelere uygulanmaz.
*/

// 0. Çekirdek
call RTI_fnc_coreInitSettings;
call RTI_fnc_coreCaps;

// 1. Sensör
call RTI_fnc_sensorInitSettings;

// 1b. Ortam (hava / mevsim): sensör ayarlarından sonra, diğerlerinden önce
call RTI_fnc_envInitSettings;

// 2. Flaş
call RTI_fnc_flashInitSettings;
call RTI_fnc_flashInit;

// 3. Araç
call RTI_fnc_vehInitSettings;
call RTI_fnc_vehInit;

// 4. Sıcak noktalar
call RTI_fnc_spotInitSettings;

// 5. Motorun termal parametreleri (setTIParameter)
call RTI_fnc_tiInitSettings;

// 6. İnsan vücut ısısı
call RTI_fnc_humanInitSettings;

// 7. Giysi termal malzemesi
call RTI_fnc_matInitSettings;
