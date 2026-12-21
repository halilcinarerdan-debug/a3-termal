/*
    Fonksiyon: RTI_fnc_coreInitSettings
    Çalışma yeri: TÜM makineler (XEH_preInit.sqf çağırır)

    Genel CBA ayarları: günlük, palet kutbu, PiP optik istisnası.

    Parametreler: yok
    Dönüş: yok
*/

private _category = ["RTI - Gerçekçi Termal", "Genel"];

[
    "RTI_core_debug",
    "CHECKBOX",
    ["Ayrıntılı günlük (RPT)", "Açıkken [RTI] satırlarını RPT'ye yazar. Normal oyunda kapalı tut."],
    _category,
    false,
    false
] call CBA_settings_fnc_init;

// Namlu alevinin rengi ve yönü paletin kutbuna bağlı. "Otomatik": optiğin thermalMode[] listesi + oyunun bildirdiği
// FLIR indeksiyle o an görülen palet bulunur (RTI_fnc_palette): beyaz sıcakta beyaz, siyah sıcakta siyah alev.

[
    "RTI_polarity",
    "LIST",
    ["Termal palet", "Namlu alevi ve kontrast noktası paletin sıcak rengiyle çizilir. Otomatik: optiğin o an kullandığı paletten okunur (beyaz sıcakta beyaz alev, siyah sıcakta siyah alev, yeşil / kırmızı palette o renk). Okuma yanlışsa elle seç."],
    _category,
    [[0, 1, 2], ["Hep beyaz sıcak", "Hep siyah sıcak", "Otomatik (optiğin paletinden)"], 2],
    false
] call CBA_settings_fnc_init;

// Render-target (PiP) mercekli optiklerde ana ekran normal görüntüdür; ekran efekti onları bozar.
[
    "RTI_excludeOptics",
    "EDITBOX",
    ["Efekt uygulanmayacak optikler", "Virgülle ayrılmış sınıf adları (PiP / render-target mercekli optikler için). Boş bırak."],
    _category,
    "",
    false
] call CBA_settings_fnc_init;
