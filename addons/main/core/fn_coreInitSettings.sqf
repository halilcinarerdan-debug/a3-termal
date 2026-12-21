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

// Flaşın hangi yönde (parlak/koyu) çizileceği paletin kutbuna bağlı. Oyun FLIR indeksini bildiriyor
// (currentVisionMode [birim], 2.08+); "Otomatik" bunu kullanır. Siyah sıcak paletlerin indeksleri (hafızadan; doğrulanmadı):
RTI_blackHotIndices = [1, 3, 5];

[
    "RTI_polarity",
    "LIST",
    ["Termal palet kutbu", "Kullandığın paletle aynı olmalı. Beyaz sıcak: sıcak = parlak. Siyah sıcak: sıcak = koyu. Otomatik: oyunun bildirdiği FLIR indeksinden okur (deneysel). Namlu alevi bu yönde çizilir."],
    _category,
    [[0, 1, 2], ["Beyaz sıcak", "Siyah sıcak", "Otomatik (FLIR indeksi, deneysel)"], 0],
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
