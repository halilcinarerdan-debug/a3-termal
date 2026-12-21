/*
    Fonksiyon: RTI_fnc_hotColor
    Çalışma yeri: İstemci

    Namlu alevinin çizileceği renk: paletin "en sıcak" rengi. Beyaz sıcakta beyaz, siyah sıcakta siyah,
    yeşil / kırmızı paletlerde o rengin açık tonu. Ayar elle "Beyaz sıcak" / "Siyah sıcak" ise beyaz / siyah.

    Parametreler: yok
    Dönüş: ARRAY [r, g, b]
*/

if (RTI_polarity != 2) exitWith {[[1, 1, 1], [0, 0, 0]] select (RTI_polarity == 1)};

private _id = call RTI_fnc_palette;
if (_id < 0) exitWith {[[1, 1, 1], [0, 0, 0]] select ((call RTI_fnc_polarity) == 1)};

[
    [1, 1, 1],          // 0 beyaz sıcak
    [0, 0, 0],          // 1 siyah sıcak
    [0.8, 1, 0.75],     // 2 açık yeşil sıcak
    [0, 0, 0],          // 3 siyah sıcak / yeşil soğuk
    [1, 0.8, 0.75],     // 4 açık kırmızı sıcak
    [0, 0, 0],          // 5 siyah sıcak / kırmızı soğuk
    [1, 1, 1],          // 6 beyaz sıcak / kırmızı soğuk
    [1, 1, 1]           // 7 renkli termal (canlılar beyaz)
] param [_id, [1, 1, 1]]
