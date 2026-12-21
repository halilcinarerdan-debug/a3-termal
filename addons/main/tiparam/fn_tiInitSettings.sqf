/*
    Fonksiyon: RTI_fnc_tiInitSettings
    Çalışma yeri: TÜM makineler (XEH_preInit.sqf çağırır)

    Termal görüntü ayarları (hepsi kişisel tercih):
      - Genel: ince doku, işleme çözünürlüğü (2K / 4K), termalde çimen, A3TI.
      - Nişan göstergesi: hedefin üstündeyken renk değiştiren küçük nokta.
      - Genel + 3 PROFİL: her birinin kendi doku ayarları (gürültü, bulanıklık, kenar, kontrast, pastel, dinamik odak).
          Genel     : hiçbir profile düşmeyen her şey (kapatırsan bunlarda efekt yok)
          Profil 1-3: sınıf adı listesine yazılanlar: araç (üst sınıflar dahil, isKindOf), silah, optik, dürbün
          Profil 3 ayrıca "Tüm hava araçları" seçeneğiyle listede olmayan hava araçlarını da alabilir.
        Değişken adları geriye uyum için RTI_s1..RTI_s4 (s1 = Genel, s2-s4 = Profil 1-3).

    Parametreler: yok
    Dönüş: yok
*/

private _category = ["RTI - Gerçekçi Termal", "Termal görüntü"];
private _apply = {
    RTI_slotSig = [];
    if (hasInterface && {!isNil "RTI_ti_defaults"}) then {call RTI_fnc_tiApply};
};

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

// ---------------------------------------------------------------------------------------------------------------
// Nişan göstergesi
// ---------------------------------------------------------------------------------------------------------------
private _catAim = ["RTI - Gerçekçi Termal", "Nişan göstergesi"];

[
    "RTI_aim_mode",
    "LIST",
    ["Nişan göstergesi", "Optiklerin artı işareti (retikül) modelin parçası; rengi script ile değiştirilemiyor. Onun yerine retikülün hemen altına minicik bir nokta konur. Hedef: nişan alınan yerde canlı / araç varsa yeşil, yoksa kırmızı. Kontrast: nişan alınan yere göre ters renk (sıcak hedefte koyu, zeminde açık), gerçek termal nişangahlardaki otomatik retikül rengi gibi."],
    _catAim,
    [[0, 1, 2], ["Kapalı", "Hedef (kırmızı / yeşil)", "Kontrast (siyah / beyaz)"], 1],
    false
] call CBA_settings_fnc_init;

[
    "RTI_aim_size",
    "SLIDER",
    ["Nokta boyu (piksel)", "Noktanın ekrandaki boyu."],
    _catAim,
    [2, 12, 4, 0],
    false
] call CBA_settings_fnc_init;

[
    "RTI_aim_offset",
    "SLIDER",
    ["Nokta konumu (merkezden aşağı)", "0 = tam merkez (retikülün ortası). Odağı bozmasın diye varsayılan biraz aşağıda."],
    _catAim,
    [0, 0.3, 0.06, 3],
    false
] call CBA_settings_fnc_init;

// ---------------------------------------------------------------------------------------------------------------
// Genel + 3 profil: [no, başlık, sınıf listesi var mı, varsayılanlar [aktif, gürültü, tane, bulanıklık, kenar, kontrast, pastel, odak]]
// ---------------------------------------------------------------------------------------------------------------
{
    _x params ["_n", "_title", "_hasList", "_def"];
    _def params ["_dOn", "_dNoise", "_dGrain", "_dBlur", "_dEdge", "_dContrast", "_dPastel", "_dFocus"];
    private _cat = ["RTI - Gerçekçi Termal", _title];
    private _p = format ["RTI_s%1_", _n];

    [_p + "on", "CHECKBOX", ["Aktif", "Kapalıysa buna düşen optiklerde gürültü / bulanıklık / ton uygulanmaz (oyunun kendi termali)."], _cat, _dOn, false, _apply] call CBA_settings_fnc_init;
    if (_hasList) then {
        [_p + "classes", "EDITBOX", ["Sınıf adları", "Virgülle ayrılmış sınıf adları; araç, silah, optik ya da dürbün olabilir. Araçta üst sınıf da olur (ör. Tank, Wheeled_APC_F). Örnek: rhsusf_acc_anpas13gv1, optic_Nightstalker, B_MBT_01_cannon_F. Boş = bu profile hiçbir şey düşmez."], _cat, "", false, _apply] call CBA_settings_fnc_init;
    };
    if (_n == 4) then {
        [_p + "allAir", "CHECKBOX", ["Tüm hava araçları", "Hiçbir profilin listesinde olmayan her hava aracı (Air) da bu profili kullanır."], _cat, true, false, _apply] call CBA_settings_fnc_init;
    };
    [_p + "noise", "SLIDER", ["Sensör gürültüsü", "Tanecikli görüntü (FilmGrain). 0 = kapalı."], _cat, [0, 1, _dNoise, 2], false, _apply] call CBA_settings_fnc_init;
    [_p + "grain", "SLIDER", ["Gürültü tanesi", "1 = ince kum, 4 = iri benekli doku."], _cat, [1, 4, _dGrain, 1], false, _apply] call CBA_settings_fnc_init;
    [_p + "blur", "SLIDER", ["Bulanıklık", "Sensörün yumuşak görüntüsü (DynamicBlur; 1 = 0.6). Ekran kararırsa düşür."], _cat, [0, 1, _dBlur, 2], false, _apply] call CBA_settings_fnc_init;
    [_p + "edge", "SLIDER", ["Kenar yumuşatma", "Merkez net, dört kenar (üst, alt, sağ, sol) bulanık ve harmanlı (RadialBlur)."], _cat, [0, 1, _dEdge, 2], false, _apply] call CBA_settings_fnc_init;
    [_p + "contrast", "SLIDER", ["Kontrast", "Siyah koyulaşır, beyaz açılır, orta gri sabit."], _cat, [0, 1, _dContrast, 2], false, _apply] call CBA_settings_fnc_init;
    [_p + "pastel", "SLIDER", ["Pastel (soluk görüntü)", "Açık griye karıştırır, siyahları kaldırır."], _cat, [0, 1, _dPastel, 2], false, _apply] call CBA_settings_fnc_init;
    [_p + "focus", "SLIDER", ["Dinamik odak", "Nişan alınan yerin mesafesi değişince (yakın daldan uzak tarlaya geçiş gibi) görüntü bir an bulanıklaşır, odak mesafeye yetişince netleşir. Mesafe ölçen optiklerin otomatik odağı gibi. 0 = kapalı."], _cat, [0, 1, _dFocus, 2], false, _apply] call CBA_settings_fnc_init;
} forEach [
    [1, "Doku: Genel (profilsizler)", false, [true, 1, 2.2, 0.6, 0.6, 1, 0.5, 0.5]],
    [2, "Doku: Profil 1", true, [true, 1, 2.2, 0.6, 0.6, 1, 0.5, 0.7]],
    [3, "Doku: Profil 2", true, [true, 1, 2.2, 0.6, 0.6, 1, 0.5, 0.7]],
    [4, "Doku: Profil 3", true, [true, 0.6, 2, 0.4, 0.4, 0.8, 0.3, 0.6]]
];
