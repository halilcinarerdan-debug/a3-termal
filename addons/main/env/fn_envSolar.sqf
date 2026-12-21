/*
    Fonksiyon: RTI_fnc_envSolar
    Çalışma yeri: İstemci (saf hesap; RTI_fnc_envUpdate çağırır)

    GERÇEK VERİYE GÖRE güneş yüklemesi. Yüzey sıcaklığı güneşi gecikmeli izler:
      - Ölçüm (çöl, hava 49 °C, 14:10): kaya 77, asfalt 74, kum 62 °C -> yüzey havadan ~13..28 °C sıcak.
      - Tepe 14:00-16:00 (güneş öğlesinden ~2 sa sonra). Sabah erken yüzey hava sıcaklığına yakın.
      - Güneş batınca kum hızlı, kaya yavaş soğur (ısıl atalet).
    Model:
      I(t) = güneş yüksekliği (enlem, tarih, saat) -> sin(yükseklik), bulutluluk azaltır
      L(t) = I'nın son 8 saatinin üstel ağırlıklı ortalaması (tau 2.5 sa) -> gecikme ve akşam sönümü
      (33° enlem, haziran: 07:30 0.28 | 10:00 0.71 | 13-15 1.0 | 18:00 0.64 | 21:00 0.18)
      zemin farkı = 28 * L  (°C, açık çöl tepe değeri ~20-23)
    Oyunun kendi güneş ısınması güneş doğar doğmaz tam güçte görünüyor (Sefrou-Ramal 07:30 testinde kayalar bembeyaz).
    Fazlalık = oyunun yükü (sunOrMoon) - gerçek yük L; sabah büyük, öğleden sonra ~0, akşam 0.

    Parametreler: yok
    Dönüş: ARRAY [I (anlık güneş 0..1), L (gerçek yük 0..1), fazlalık 0..1, zeminFarkı °C, oyunYükü 0..1]
*/

private _lat = abs (getNumber (configFile >> "CfgWorlds" >> worldName >> "latitude"));
if (_lat < 1) then {_lat = 40};
_lat = _lat min 70;
if (RTI_env_hemisphere == 1) then {_lat = -_lat};

private _date = date;
private _doy = (((_date select 1) - 1) * 30.4) + (_date select 2);
private _decl = -23.44 * (cos ((360 / 365) * (_doy + 10)));
private _cloud = 1 - (0.7 * overcast);

private _sunAt = {
    params ["_hour"];
    private _sinEl = ((sin _lat) * (sin _decl)) + ((cos _lat) * (cos _decl) * (cos (15 * (_hour - 12))));
    (_sinEl max 0) * _cloud
};

private _now = dayTime;
private _sum = 0;
private _wsum = 0;

for "_k" from 0 to 16 do {
    private _w = exp (-(_k * 0.5) / 2.5);
    _sum = _sum + (_w * ([_now - (_k * 0.5)] call _sunAt));
    _wsum = _wsum + _w;
};

private _inst = [_now] call _sunAt;
// Ortalama, tam güneşte bile 1'e ulaşmaz (geçmiş saatler daha düşük): 1.2 ile öğleden sonra tepesi ~1'e ölçeklenir.
private _load = ((_sum / _wsum) * 1.2) min 1;

private _engine = ((sunOrMoon max 0) min 1) * _cloud;
private _excess = ((_engine - _load) max 0) min 1;

[_inst, _load, _excess, 28 * _load, _engine]
