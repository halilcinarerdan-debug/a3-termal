/*
    Fonksiyon: RTI_fnc_polarity
    Çalışma yeri: İstemci

    Termal paletin kutbu: 0 = beyaz sıcak (sıcak = parlak), 1 = siyah sıcak (sıcak = koyu).
    Ayar "Otomatik" ise oyunun bildirdiği FLIR indeksine bakılır (currentVisionMode [birim] -> [mod, flirIndeksi]).
    İndeks -> palet eşlemesi (RTI_blackHotIndices) doğrulanmadı; yanlışsa ayarı elle seç.

    Parametreler: yok
    Dönüş: NUMBER - 0 ya da 1
*/

if (RTI_polarity != 2) exitWith {RTI_polarity};

private _flir = (currentVisionMode [player]) param [1, 0];
parseNumber (_flir in RTI_blackHotIndices)
