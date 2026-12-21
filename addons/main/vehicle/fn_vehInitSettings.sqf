/*
    Fonksiyon: RTI_fnc_vehInitSettings
    Çalışma yeri: TÜM makineler (XEH_preInit.sqf çağırır)

    Araç ısı modeli ayarları. Model deterministiktir: araç sahibi makine yalnızca
    [ısı, zaman damgası, hedef] üçlüsünü yayınlar; her istemci güncel ısıyı bu üçlüden
    kendi hesaplar. Ağ trafiği yalnızca hedef değişince oluşur.

    Parametreler: yok
    Dönüş: yok
*/

private _category = ["RTI - Gerçekçi Termal", "Araç ısı modeli"];

// Varsayılan; EDITBOX geri çağrısı geçerli bir değer girilince günceller.
RTI_veh_parMapArr = [0, 1, 2];

[
    "RTI_veh_enabled",
    "CHECKBOX",
    ["Araç ısı modeli aktif (deneysel)", "Motor / tekerlek-palet / namlu ısısını zamana yayılı ısınma-soğuma modeliyle setVehicleTIPars'a yazar. Oyun sürümünde komut yoksa otomatik devre dışı kalır. Varsayılan KAPALI: oyunun kendi araç ısı simülasyonu (bölgesel, aracın termal haritasından) yakında zaten ayrıntılı; dışarıdan zorlanan tek değer onu kabalaştırıyordu."],
    _category,
    false,
    true
] call CBA_settings_fnc_init;

[
    "RTI_veh_parScale",
    "SLIDER",
    ["Araç ısı ölçeği (oyun değeri)", "Modelin 0..1 ısısı oyuna bu çarpanla yazılır. ÖLÇÜLDÜ (0.10.1, tiParsLadder): setVehicleTIPars 0.1'de tank tamamen beyaz. 0.08 = tam sıcak (sürülen tankın motoru, ağır ateşlenmiş namlu) beyaza yakın, rölanti / güneş gri tonlarda. Araçlar hep çok parlaksa düşür, hiç ısınmıyorsa artır."],
    _category,
    [0.01, 1, 0.08, 3],
    false,
    {
        {_x setVariable ["RTI_parsLast", nil]} forEach (missionNamespace getVariable ["RTI_spot_vehicles", []]);
    }
] call CBA_settings_fnc_init;

[
    "RTI_veh_bodyShare",
    "SLIDER",
    ["Gövde payı (motor ısısının tüm gövdeye yansıyan kısmı)", "Oyunun araç termal parametresi 'motor + GÖVDE' tektir: motor ısısı oraya tam yazılınca bütün tank bembeyaz olur. Gerçekte rölantideki tankta motor güvertesi ve egzoz sıcak, zırhın geri kalanı hava + güneş sıcaklığına yakındır. Motor bölgesinin ısısı sıcak nokta lekesiyle (motor / egzoz, uzaklaştıkça sönen) verilir; gövdeye yalnızca bu oran yazılır. 1 = eski davranış (tüm gövde)."],
    _category,
    [0, 1, 0.5, 2],
    false
] call CBA_settings_fnc_init;

[
    "RTI_veh_coolMult",
    "SLIDER",
    ["Soğuma süresi çarpanı", "1 = varsayılan yarı-ömürler (tank motoru ~25 dk, kamyon ~8 dk). Kısa görevlerde 0.3-0.5, gerçekçilik için 1+."],
    _category,
    [0.1, 5, 1, 2],
    true
] call CBA_settings_fnc_init;

[
    "RTI_veh_weaponGain",
    "SLIDER",
    ["Namlu ısınma çarpanı", "Her atışın namluya verdiği ısı bu değerle çarpılır. 0 = namlu ısınmaz."],
    _category,
    [0, 3, 1, 2],
    true
] call CBA_settings_fnc_init;

[
    "RTI_veh_viewDist",
    "SLIDER",
    ["Isı güncelleme mesafesi (m)", "Termaldeyken bu mesafedeki araçlar için saniyede bir hesaplanır. Düşürmek CPU'yu rahatlatır."],
    _category,
    [200, 5000, 2500, 0],
    false
] call CBA_settings_fnc_init;

// BI wiki (setVehicleTIPars): [motor+gövde, tekerlek/palet, ana silah] -> varsayılan "0,1,2" doğru.
// Bu ayar yalnızca gözlemde farklı çıkarsa düzeltmek içindir (ör. "1,0,2"); normalde dokunma.
[
    "RTI_veh_parMap",
    "EDITBOX",
    ["TI parametre sırası (motor, tekerlek, silah)", "setVehicleTIPars dizisindeki indeksler. BI wiki sırası [motor+gövde, tekerlek/palet, ana silah] olduğu için varsayılan 0,1,2 doğrudur; yalnızca gözlem farklı çıkarsa değiştir (debug: [] call RTI_fnc_diagTrace)."],
    _category,
    "0,1,2",
    true,
    {
        RTI_veh_parMapArr = [_this] call RTI_fnc_vehParseParMap;
    }
] call CBA_settings_fnc_init;
