/*
    Fonksiyon: RTI_fnc_tiInitSettings
    Çalışma yeri: TÜM makineler (XEH_preInit.sqf çağırır)

    Motorun termal görüntü parametreleri (setTIParameter). Post-process'ten farklı olarak bunlar termal görüntünün
    KENDİSİNİ ayarlar: sıcaklığın griye eşlendiği aralık (OutputRangeStart / OutputRangeWidth), otomatik histogram
    (UpdateHistogram), termalin kendi gürültüsü ve bulanıklığı. Zeus kamerası dahil her termal görüntüye uygulanır.

    "Arma 2 tarzı" görünüm (her şey koyu, yalnız canlılar / motorlar beyaz): aralığın başlangıcını yukarı kaydırıp histogramı
    kapatmak (sabit aralık) böylece ortam sıcaklığındaki ağaç/bina aralığın altında kalır. Değerlerin gerçek davranışı
    oyunda ölçülmeli (BI hata kaydı T185536: 2.18'de aralık parametreleri beklendiği gibi davranmayabilir).

    -1 = bu parametreye DOKUNMA (oyunun kendi değeri kalır). Hepsi kişisel tercih.

    Parametreler: yok
    Dönüş: yok
*/

private _category = ["RTI - Gerçekçi Termal", "Termal motor (setTIParameter)"];
private _apply = {
    if (hasInterface && {!isNil "RTI_ti_defaults"}) then {call RTI_fnc_tiApply};
};

[
    "RTI_ti_enabled",
    "CHECKBOX",
    ["Termal motor ayarlarını uygula", "Açıkken aşağıdaki değerler (-1 olmayanlar) her oturumda motorun termal görüntüsüne uygulanır. Kapatınca oyunun başlangıç değerlerine geri döner. Değer bulmak için canlı ayar: Ctrl+Shift+Yukarı/Aşağı (aralık başlangıcı), Ctrl+Shift+Sağ/Sol (aralık genişliği), Ctrl+Shift+H (histogram), Ctrl+Shift+End (değerleri panoya)."],
    _category,
    false,
    false,
    _apply
] call CBA_settings_fnc_init;

[
    "RTI_ti_auto",
    "CHECKBOX",
    ["Otomatik sabah / akşam kalibrasyonu (gerçek güneş verisi)", "Oyun güneş doğar doğmaz kaya / ağaç / zemini tam ısıtıyor; gerçekte yüzey güneşi ~2 saat gecikmeyle izler (çölde tepe 14-16 arası, sabah erken yüzey hava sıcaklığına yakın). Açıkken aradaki fark kadar ılık tonlar siyaha kırpılır, insan ve motor beyaz kalır. Öğleden sonra ve gece etkisizdir. 'Termal motor ayarlarını uygula' açıkken çalışmaz."],
    _category,
    true,
    false,
    {RTI_ti_autoLast = -1}
] call CBA_settings_fnc_init;

[
    "RTI_ti_autoClip",
    "SLIDER",
    ["Sabah kırpma şiddeti", "Sabah fazlalığının ne kadarı kırpılsın. 0.5 = varsayılan; ağaç/kaya hâlâ parlaksa artır, insan da kararıyorsa azalt."],
    _category,
    [0, 1, 0.5, 2],
    false,
    {RTI_ti_autoLast = -1}
] call CBA_settings_fnc_init;

[
    "RTI_ti_halo",
    "LIST",
    ["Isı halesi (termalin kendi bulanıklığı)", "İnsan ve motor gibi sıcak cisimlerin çevresine taşan yayılmış parlama büyük ölçüde motorun termal bulanıklığından (Blur, oyun varsayılanı 1) gelir. Gerçek kamerada sıcak kenar keskindir, hale ince olur. 'Termal motor ayarlarını uygula' açıkken bunun yerine oradaki Blur sürgüsü geçerlidir."],
    _category,
    [[-1, 0, 0.5, 1], ["Dokunma (oyun)", "Kapalı (keskin)", "Yarım", "Tam (oyun varsayılanı)"], 0],
    false,
    {RTI_ti_haloLast = -2}
] call CBA_settings_fnc_init;

[
    "RTI_ti_maxRes",
    "LIST",
    ["Termal işleme çözünürlüğü (MaxResolution)", "Termal görüntünün işlendiği azami çözünürlük (oyun varsayılanı -1 = otomatik). Düşük çözünürlükte işlenip büyütülürse uzaktaki ayrıntı (asker, araç bölgeleri) tek bir lekeye karışır. Yüksek değer uzak netliği artırabilir, performans maliyeti olabilir. Davranışı oyunda doğrulanmadı."],
    _category,
    [[-1, 1024, 2048, 4096], ["Dokunma (oyun)", "1024", "2048", "4096"], 0],
    false,
    {RTI_ti_maxResLast = -2}
] call CBA_settings_fnc_init;

[
    "RTI_ti_start",
    "SLIDER",
    ["Aralık başlangıcı (OutputRangeStart)", "Sıcaklık -> gri eşlemesinin alt ucu. Yükseltmek ılık nesneleri (ağaç, bina, zemin) siyaha iter; yalnız sıcaklar parlak kalır. -1 = dokunma."],
    _category,
    [-1, 1, -1, 2],
    false,
    _apply
] call CBA_settings_fnc_init;

[
    "RTI_ti_width",
    "SLIDER",
    ["Aralık genişliği (OutputRangeWidth)", "Eşleme aralığının genişliği (oyun varsayılanı 0.8). Daraltmak kontrastı artırır. -1 = dokunma."],
    _category,
    [-1, 2, -1, 2],
    false,
    _apply
] call CBA_settings_fnc_init;

[
    "RTI_ti_histogram",
    "LIST",
    ["Otomatik histogram (UpdateHistogram)", "Açıkken motor aralığı sahneye göre kendisi kaydırır (AGC); kapalıyken yukarıdaki aralık SABİT kalır. Arma 2 tarzı için genelde kapalı."],
    _category,
    [[-1, 0, 1], ["Dokunma", "Kapalı (sabit aralık)", "Açık (otomatik)"], 0],
    false,
    _apply
] call CBA_settings_fnc_init;

[
    "RTI_ti_grain",
    "SLIDER",
    ["Termal gürültü (FilmGrain)", "Motorun kendi termal gürültüsü. -1 = dokunma."],
    _category,
    [-1, 1, -1, 2],
    false,
    _apply
] call CBA_settings_fnc_init;

[
    "RTI_ti_blur",
    "SLIDER",
    ["Termal bulanıklık (Blur)", "Motorun kendi termal bulanıklığı (post-process DynamicBlur'den farklı). -1 = dokunma."],
    _category,
    [-1, 1, -1, 2],
    false,
    _apply
] call CBA_settings_fnc_init;
