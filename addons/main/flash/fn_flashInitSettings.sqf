/*
    Fonksiyon: RTI_fnc_flashInitSettings
    Çalışma yeri: TÜM makineler (XEH_preInit.sqf çağırır)

    Kendi namlu alevim ayarları. "Aktif" global (sunucu zorlayabilir); geri kalanı kişisel tercih.

    Parametreler: yok
    Dönüş: yok
*/

private _category = ["RTI - Gerçekçi Termal", "Namlu alevi"];

[
    "RTI_flash_enabled",
    "CHECKBOX",
    ["Namlu alevi sistemi aktif", "Kapalıysa atış olayı hiç işlenmez."],
    _category,
    true,
    true
] call CBA_settings_fnc_init;

[
    "RTI_flash_own",
    "CHECKBOX",
    ["Kendi silahım: termalde namlu alevi", "Termaldeyken ateş edince sensör bir kare doyar (gerçek termal kameralarda olduğu gibi)."],
    _category,
    true,
    false
] call CBA_settings_fnc_init;

[
    "RTI_flash_style",
    "LIST",
    ["Biçim", "Bant: görüntünün üstünden ya da altından (rastgele) bir bant tek kare beyaza taşar; ekran öğesidir, nişangahın ÜSTÜNDE çizilir. Nişangahın altında: tüm termal görüntü tek kare parlar, siyah nişangah maskesi siyah kalır. İkisi: ikisi birlikte."],
    _category,
    [[0, 1, 2], ["Bant (nişangahın üstünde)", "Tüm görüntü (nişangahın altında)", "İkisi birlikte"], 0],
    false
] call CBA_settings_fnc_init;

[
    "RTI_flash_soft",
    "SLIDER",
    ["Yumuşak parlama (arkadan)", "Bandın arkasında tüm görüntü bir an aydınlanıp yumuşakça söner (eski yumuşak namlu alevi). Biçimden bağımsız çalışır. 0 = kapalı."],
    _category,
    [0, 2, 1, 2],
    false
] call CBA_settings_fnc_init;

[
    "RTI_flash_softDecay",
    "SLIDER",
    ["Yumuşak parlama: sönme süresi (sn)", "Parlamanın ne kadar sürede tamamen sönecegi. Uzun = daha yumuşak."],
    _category,
    [0.05, 1, 0.3, 2],
    false
] call CBA_settings_fnc_init;

[
    "RTI_flash_cover",
    "SLIDER",
    ["Bant kaplaması", "Bandın yüksekliği. 1 = ekranın ~%35-75'i (şiddete göre). 1.5 = neredeyse yarım ekranın tamamı, 2 = tüm ekran."],
    _category,
    [0.5, 2, 1, 2],
    false
] call CBA_settings_fnc_init;

[
    "RTI_flash_frames",
    "SLIDER",
    ["Süre (kare)", "Alevin kaç kare görüneceği. 1 = en gerçekçi (çok yüksek FPS'te görmekte zorlanırsan 2-3)."],
    _category,
    [1, 3, 1, 0],
    false
] call CBA_settings_fnc_init;

[
    "RTI_flash_ownGain",
    "SLIDER",
    ["Şiddet çarpanı", "1 = varsayılan. Susturuculu silahta ve düşük kalibrede alev zaten daha zayıftır."],
    _category,
    [0, 2, 1, 2],
    false
] call CBA_settings_fnc_init;

[
    "RTI_flash_recoilBlur",
    "SLIDER",
    ["Geri tepme bulanıklığı", "Atışta ~50 ms dikey ağırlıklı bulanıklık, ~100 ms'de söner (RadialBlur). 1 = 0.13 sürümünün ~2.5 katı. Termalde ekranı karartırsa 0 yap."],
    _category,
    [0, 3, 2.2, 2],
    false
] call CBA_settings_fnc_init;
