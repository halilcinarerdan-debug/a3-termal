/*
    Fonksiyon: RTI_fnc_flashInitSettings
    Çalışma yeri: TÜM makineler (XEH_preInit.sqf çağırır)

    Namlu flaşı ayarları. "Aktif", "başkalarının flaşı" ve "azami mesafe" global
    (sunucu zorlayabilir); kendi ekran flaşım kişisel tercihtir.

    Parametreler: yok
    Dönüş: yok
*/

private _category = ["RTI - Gerçekçi Termal", "Namlu flaşı"];

[
    "RTI_flash_enabled",
    "CHECKBOX",
    ["Namlu flaşı sistemi aktif", "Kapalıysa atış olayı hiç işlenmez (sıfır maliyet)."],
    _category,
    true,
    true
] call CBA_settings_fnc_init;

[
    "RTI_flash_own",
    "CHECKBOX",
    ["Kendi silahım: termalde namlu alevi", "Termal optikteyken ateş edince sensör bir an doyar (gerçek termal kameralarda olduğu gibi). Dünya geometrisine bağlı değildir; kendi silahında en güvenilir yöntemdir."],
    _category,
    true,
    false
] call CBA_settings_fnc_init;

[
    "RTI_flash_style",
    "LIST",
    ["Kendi namlu alevi: biçim", "Tek kare: görüntünün üstünden ya da altından (rastgele) bir bant tek kare beyaza taşar ve kaybolur, yumuşak sönme yok. Yumuşak: tüm ekran kısa süre aydınlanıp söner (eski)."],
    _category,
    [[0, 1], ["Tek kare (üst / alt bant)", "Yumuşak (tüm ekran)"], 0],
    false
] call CBA_settings_fnc_init;

[
    "RTI_flash_frames",
    "SLIDER",
    ["Tek kare: süre (kare)", "Bandın kaç kare görüneceği. 1 = en gerçekçi (çok yüksek FPS'te görmekte zorlanırsan 2-3)."],
    _category,
    [1, 3, 1, 0],
    false
] call CBA_settings_fnc_init;

[
    "RTI_flash_recoilBlur",
    "SLIDER",
    ["Geri tepme bulanıklığı", "Atışta ~40 ms dikey ağırlıklı bulanıklık, ~80 ms'de söner (RadialBlur). 0 = kapalı."],
    _category,
    [0, 2, 1, 2],
    false
] call CBA_settings_fnc_init;

[
    "RTI_flash_ownGain",
    "SLIDER",
    ["Kendi flaşım: şiddet çarpanı", "1 = varsayılan. Susturuculu silahta ve düşük kalibrede flaş zaten daha zayıftır."],
    _category,
    [0, 2, 1, 2],
    false
] call CBA_settings_fnc_init;

[
    "RTI_flash_ownDecay",
    "SLIDER",
    ["Kendi flaşım: sönme süresi (sn)", "Parlamanın ne kadar sürede normale döneceği."],
    _category,
    [0.03, 0.6, 0.15, 2],
    false
] call CBA_settings_fnc_init;

[
    "RTI_flash_ownParticle",
    "CHECKBOX",
    ["Kendi silahım: namlu ucunda sıcak gaz bulutu", "Gerçek termalde namlu alevi, namlunun önünde ~0.05-0.1 sn süren parlak bir sıcak gaz bulutu olarak görünür. Açıkken kendi atışında da namlu ucuna kısa ömürlü sıcak parçacık bırakılır (ekran flaşından ayrı). Varsayılan kapalı: parçacığın termalde görünmesi doğrulanmadı."],
    _category,
    false,
    false
] call CBA_settings_fnc_init;

[
    "RTI_flash_others",
    "CHECKBOX",
    ["Başkalarının namlu ateşi termalde parlasın (deneysel)", "Diğer oyuncu / YZ atışlarında namlu ucuna kısa ömürlü sıcak parçacık bırakır. Yalnızca termaldeki oyunculara ağ olayı gider. Parçacığın TI'de parlak çizilip çizilmediği oyunda doğrulanmalı (debug konsolu: call RTI_fnc_testHeatSpot)."],
    _category,
    true,
    true
] call CBA_settings_fnc_init;

[
    "RTI_flash_maxDist",
    "SLIDER",
    ["Başkalarının flaşı: azami mesafe (m)", "Bu mesafenin ötesindeki atışlar için olay gönderilmez ve parçacık üretilmez."],
    _category,
    [100, 3000, 1200, 0],
    true
] call CBA_settings_fnc_init;
