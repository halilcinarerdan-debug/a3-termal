/*
    Fonksiyon: RTI_fnc_polarity
    Çalışma yeri: İstemci

    Termal paletin kutbu: 0 = sıcak parlak (beyaz / yeşil / kırmızı sıcak), 1 = sıcak koyu (siyah sıcak).
    Ayar "Otomatik" ise optiğin paletinden okunur (RTI_fnc_palette); palet bulunamazsa FLIR indeksinden tahmin
    edilir (çoğu optikte thermalMode[] = {0, 1}: indeks 1 siyah sıcak).

    Parametreler: yok
    Dönüş: NUMBER - 0 ya da 1
*/

if (RTI_polarity != 2) exitWith {RTI_polarity};

private _id = call RTI_fnc_palette;
if (_id < 0) exitWith {
    parseNumber (((call RTI_fnc_visionMode) select 1) isEqualTo 1)
};
parseNumber (_id in [1, 3, 5])
