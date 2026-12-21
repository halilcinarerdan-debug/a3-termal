/*
    Fonksiyon: RTI_fnc_humanInitSettings
    Çalışma yeri: TÜM makineler (XEH_preInit.sqf çağırır)

    İnsan vücut ısısı modeli ayarları. Hepsi kişisel tercih (yalnızca bu istemcinin görüntüsü, yerel etki).

    Parametreler: yok
    Dönüş: yok
*/

private _category = ["RTI - Gerçekçi Termal", "İnsan vücut ısısı"];

[
    "RTI_human_enabled",
    "CHECKBOX",
    ["İnsan vücut ısısı modeli", "Oyunun askere verdiği termal çarpanları (setVehicleTIPars: canlılık, hareket, metabolizma) gerçeğe göre sürer: koşan / efor sarf eden asker birkaç dakikada ısınır, dinlenince yavaş soğur; ölen askerin cildi saatler içinde ortam sıcaklığına iner. Isının vücuttaki DAĞILIMI üniforma termal dokusundan gelir, buradan değişmez. Kapatınca oyunun değerleri geri gelir. DENEYSEL: ilk testte görünür fark yaratmadı (oyun askerin değerini kendisi yeniden yazıyor ya da komut piyadede etkisiz olabilir), bu yüzden varsayılan kapalı."],
    _category,
    false,
    false,
    {
        if (!_this) then {
            {
                if ((_x getVariable ["RTI_humBase", []]) isNotEqualTo []) then {
                    [_x, _x getVariable "RTI_humBase"] call RTI_setTIPars;
                    _x setVariable ["RTI_humLast", nil];
                };
            } forEach allUnits + allDeadMen;
        };
    }
] call CBA_settings_fnc_init;

[
    "RTI_human_restMet",
    "SLIDER",
    ["Dinlenirken metabolizma", "Hareketsiz / yürüyen askerin metabolizma çarpanı, oyunun kendi değerine göre (1 = oyun). Gerçekte dinlenen insanın giysili gövdesi cildinden ~5-10 °C serindir; efor sarf edince ısınır."],
    _category,
    [0.3, 1, 0.8, 2],
    false
] call CBA_settings_fnc_init;

[
    "RTI_human_deadHalf",
    "SLIDER",
    ["Ölü soğuma yarı-ömrü (dakika)", "Ölen askerin termal izinin yarıya inme süresi (oyun saati). Ceset yüzeyi ilk saatlerde ~1-2 °C/saat soğur; termalde 1-2 saat seçilebilir kalır."],
    _category,
    [5, 180, 45, 0],
    false
] call CBA_settings_fnc_init;

[
    "RTI_human_dist",
    "SLIDER",
    ["Etki mesafesi (m)", "Kameradan bu mesafedeki askerlere uygulanır (en yakın 60)."],
    _category,
    [100, 2500, 1000, 0],
    false
] call CBA_settings_fnc_init;
