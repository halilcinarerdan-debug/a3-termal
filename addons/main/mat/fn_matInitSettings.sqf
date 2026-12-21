/*
    Fonksiyon: RTI_fnc_matInitSettings
    Çalışma yeri: TÜM makineler (XEH_preInit.sqf çağırır)

    Giysi termal malzemesi ayarları (kişisel, yalnızca bu istemcinin termal görüntüsü).

    Parametreler: yok
    Dönüş: yok
*/

private _category = ["RTI - Gerçekçi Termal", "Giysi ısısı (yüz sıcak, giysi serin)"];

[
    "RTI_mat_enabled",
    "CHECKBOX",
    ["Giysi termal malzemesi", "Termaldeyken yakındaki askerlerin üniforma malzemesi kendi termal malzememizle değişir: giysi serin (hava ile vücut arası), yüz / kafa oyunun kendi sıcaklığında kalır. Efor ile ısınır, ölünce soğur, kamuflaj / ghillie / Viper / CTRG gizli üniformaları soğuk kalır. Termalden çıkınca özgün malzemeler geri gelir. Yelek, kask, sırt çantası ayrı modeldir, değişmez. DİKKAT: malzememiz düz renklidir; oyunun yakın plandaki ayrıntılı termal dokusunu (yüz, kırışık, gölgelenme) siler. Bu yüzden varsayılan KAPALI."],
    _category,
    false,
    false,
    {if (!_this && {!isNil "RTI_mat_units"}) then {call RTI_fnc_matRestoreAll}}
] call CBA_settings_fnc_init;

[
    "RTI_mat_base",
    "SLIDER",
    ["Dinlenen askerin giysi ısısı", "0..1, metabolizma kanalı (1 = çıplak cilt). Giysi yüzeyi gerçekte havadan sıcak, ciltten serindir; ılıman havada ~0.4-0.5."],
    _category,
    [0.1, 0.9, 0.45, 2],
    false
] call CBA_settings_fnc_init;

[
    "RTI_mat_dist",
    "SLIDER",
    ["Etki mesafesi (m)", "Kameradan bu mesafedeki askerlere uygulanır (en yakın 40). Uzaktaki asker zaten birkaç piksel."],
    _category,
    [100, 2000, 800, 0],
    false
] call CBA_settings_fnc_init;
