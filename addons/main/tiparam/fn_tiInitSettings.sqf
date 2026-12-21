/*
    Fonksiyon: RTI_fnc_tiInitSettings
    Çalışma yeri: TÜM makineler (XEH_preInit.sqf çağırır)

    Termal görüntü ayarları (hepsi kişisel tercih):
      - Sensör gürültüsü ve bulanıklık: gerçek termal nişangah dokusu (yalnızca nişangah içindeyken).
      - İşleme çözünürlüğü (MaxResolution): isteğe bağlı 2K / 4K.
      - Termalde çimen ayrıntısı (arazi ızgarası).

    Parametreler: yok
    Dönüş: yok
*/

private _category = ["RTI - Gerçekçi Termal", "Termal görüntü"];
private _apply = {
    if (hasInterface && {!isNil "RTI_ti_defaults"}) then {call RTI_fnc_tiApply};
};

[
    "RTI_ti_noise",
    "SLIDER",
    ["Sensör gürültüsü", "Gerçek termal nişangahlardaki tanecikli görüntü (FilmGrain). Yalnızca termal nişangahın içindeyken. 0 = kapalı."],
    _category,
    [0, 1, 1, 2],
    false,
    _apply
] call CBA_settings_fnc_init;

[
    "RTI_ti_blur",
    "SLIDER",
    ["Bulanıklık", "Gerçek termal sensörün yumuşak görüntüsü (DynamicBlur; 1 = 0.6). Yalnızca termal nişangahın içindeyken. Ekran kararırsa düşür. 0 = kapalı."],
    _category,
    [0, 1, 0.6, 2],
    false,
    _apply
] call CBA_settings_fnc_init;

[
    "RTI_ti_contrast",
    "SLIDER",
    ["Kontrast", "Siyah ile beyaz arasındaki farkı artırır: koyu tonlar koyulaşır, sıcaklar açılır, orta gri aynı kalır. Yalnızca termal nişangahın içindeyken (çıkınca anında kapanır). 0 = oyunun kontrastı."],
    _category,
    [0, 1, 1, 2],
    false,
    _apply
] call CBA_settings_fnc_init;

[
    "RTI_ti_pastel",
    "SLIDER",
    ["Pastel (soluk görüntü)", "Kameradan çekilmiş termal ekran gibi soluk, yumuşak görüntü: kontrast düşer, siyahlar griye kalkar, beyazlar yumuşar. Görüntüyü karartmaz. Yalnızca termal nişangahın içindeyken. 0 = kapalı."],
    _category,
    [0, 1, 0.5, 2],
    false,
    _apply
] call CBA_settings_fnc_init;

[
    "RTI_ti_edge",
    "SLIDER",
    ["Kenar yumuşatma", "Görüntünün kenarlarını bulanıklaştırıp harmanlar, merkez net kalır (gerçek termal merceklerde kenar yumuşaklığı gibi; RadialBlur). Yalnızca termal nişangahın içindeyken. 0 = kapalı."],
    _category,
    [0, 1, 0.6, 2],
    false,
    _apply
] call CBA_settings_fnc_init;

[
    "RTI_ti_grainSize",
    "SLIDER",
    ["Gürültü tanesi", "Gürültünün tane boyu. Küçük = ince kum; büyük = iri, lekeli doku (görüntüye benekli bir 'yüzey dokusu' katar). Yalnızca termal nişangahta."],
    _category,
    [1, 4, 2.2, 1],
    false,
    _apply
] call CBA_settings_fnc_init;

[
    "RTI_ti_fineDetail",
    "CHECKBOX",
    ["İnce doku (deneysel)", "Motorun kendi termal yumuşatmasını (setTIParameter Blur) kapatır: nesnelerin termal dokusundaki küçük sıcak/soğuk farklar daha net çıkabilir. Kenar yumuşaklığı ayrıca yukarıdaki bulanıklık ayarlarıyla verilir. Etkisi oyunda doğrulanmadı."],
    _category,
    false,
    false,
    _apply
] call CBA_settings_fnc_init;

[
    "RTI_ti_maxRes",
    "LIST",
    ["İşleme çözünürlüğü (MaxResolution)", "Termal görüntünün işlendiği azami çözünürlük. 'Oyun' = otomatik. 4K'da bazı sistemlerde fark görülmeyebilir (testte görünür fark çıkmadı); performans maliyeti olabilir."],
    _category,
    [[-1, 2048, 4096], ["Oyun (otomatik)", "2K (2048)", "4K (4096)"], 2],
    false,
    _apply
] call CBA_settings_fnc_init;

[
    "RTI_ti_grass",
    "LIST",
    ["Termalde çimen ayrıntısı (arazi ızgarası)", "Termale girerken arazi ızgarasını bu değere çeker, çıkınca eski değere geri yükler. 3.125 = en yoğun çimen ve arazi ayrıntısı; 50 = çimen yok. Çimenin en uzak çizim mesafesi haritanın kendi ayarıdır (clutterDist), script ile uzatılamaz. Izgara değişimi geçişte kısa bir takılma yapabilir."],
    _category,
    [[-1, 3.125, 6.25, 12.5, 25, 50], ["Dokunma", "3.125 (en ayrıntılı)", "6.25", "12.5", "25", "50 (çimen yok)"], 5],
    false,
    {
        if (hasInterface && {!isNull player}) then {
            [false] call RTI_fnc_tiClutter;
            [call RTI_fnc_inThermal] call RTI_fnc_tiClutter;
        };
    }
] call CBA_settings_fnc_init;

[
    "RTI_ti_grassRestore",
    "LIST",
    ["Termalden çıkınca arazi ızgarası (yedek)", "Oyun mevcut değeri okutamıyorsa kullanılır: Video ayarındaki 'Arazi' değerinle aynı olmalı. Ultra = 3.125, Çok yüksek = 6.25, Yüksek = 12.5, Standart = 25, Düşük = 50."],
    _category,
    [[3.125, 6.25, 12.5, 25, 50], ["3.125 (Ultra)", "6.25", "12.5", "25", "50"], 2],
    false
] call CBA_settings_fnc_init;

[
    "RTI_ti_withA3TI",
    "CHECKBOX",
    ["A3TI yüklüyken de uygula", "A3TI (A3 Thermal Improvement) kendi termal görüntüsünü ayarlıyor; çakışmasın diye o yüklüyken gürültü, bulanıklık ve çözünürlük varsayılan olarak uygulanmaz. Namlu alevi bundan etkilenmez."],
    _category,
    false,
    false,
    _apply
] call CBA_settings_fnc_init;
