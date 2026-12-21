/*
    Fonksiyon: RTI_fnc_flashFrame
    Çalışma yeri: İstemci

    Kendi atışımda TEK KARELİK sensör doygunluğu: gerçek termal kameralarda namlu alevi sensörü bir an doyurur;
    görüntünün üstünden ya da altından bir bant beyaza (siyah sıcakta siyaha) taşar ve hemen kaybolur.
    Yumuşak sönme YOK: bant 1 kare (ayar: 1-3 kare) görünür, sonra silinir.
      - Yön: rastgele üst ya da alt
      - Yükseklik: ekranın ~%35-75'i, şiddetle (kalibre / susturucu) ve "Bant kaplaması" ayarıyla büyür
      - Kenar: kenardan içeri doğru solan 16 şerit (sert bir dikdörtgen değil)
      - Hafif yatay kayma: her atış biraz farklı

    Ekran öğesi (HUD) olarak çizilir: termal görüntünün ve nişangah maskesinin ÜSTÜNDE görünür
    (ekran öğeleri her zaman 3B sahnenin ve optik modelinin üstündedir; altına almak mümkün değil).
    Maskenin altında kalan biçim için RTI_fnc_flashUnder.

    Parametreler:
        0: NUMBER - şiddet 0..1 (RTI_fnc_flashIntensity)
    Dönüş: yok
*/

params [["_intensity", 0.5, [0]]];


private _disp = findDisplay 46;
if (isNull _disp) exitWith {};

private _gain = RTI_flash_ownGain;
private _peak = (((0.55 + (0.4 * _intensity)) * _gain) min 0.97) max 0;
if (_peak <= 0.02) exitWith {};

// Paletin en sıcak rengi: beyaz sıcakta beyaz, siyah sıcakta siyah, yeşil / kırmızı palette o rengin açığı.
(call RTI_fnc_hotColor) params ["_r", "_g", "_b"];

private _top = (random 1) < 0.5;
private _height = (safeZoneH * (0.35 + (random 0.2) + (0.2 * _intensity)) * RTI_flash_cover) min safeZoneH;
private _strips = 16;
private _stripH = _height / _strips;
private _shift = (random 0.04) - 0.02;

private _ctrls = [];

for "_i" from 0 to (_strips - 1) do {
    // Kenarda en parlak, içeri doğru hızla söner.
    private _a = _peak * ((1 - (_i / _strips)) ^ 1.3);
    private _y = if (_top) then {safeZoneY + (_i * _stripH)} else {(safeZoneY + safeZoneH) - ((_i + 1) * _stripH)};

    private _c = _disp ctrlCreate ["RscText", -1];
    _c ctrlSetPosition [safeZoneX + ((_shift - 0.03) * safeZoneW), _y, safeZoneW * 1.06, _stripH + 0.002];
    _c ctrlSetBackgroundColor [_r, _g, _b, _a];
    _c ctrlSetText "";
    _c ctrlCommit 0;
    _ctrls pushBack _c;
};

// N kare sonra sil (execNextFrame zinciri).
private _frames = (round RTI_flash_frames) max 1;

// Kontroller kaydedilemez: CBA'nın kare kuyruğu (missionNamespace) yerine uiNamespace'te tutulur, kuyruğa yalnız
// anahtar gider (oyun tam o anda kaydederse "does not support serialization" hatası çıkmasın).
private _key = format ["RTI_flash_ctrls_%1", diag_frameNo];
uiNamespace setVariable [_key, (uiNamespace getVariable [_key, []]) + _ctrls];

private _delete = {
    params ["_key", "_left", "_self"];
    if (_left <= 0) exitWith {
        {ctrlDelete _x} forEach (uiNamespace getVariable [_key, []]);
        uiNamespace setVariable [_key, nil];
    };
    [_self, [_key, _left - 1, _self]] call CBA_fnc_execNextFrame;
};

[_delete, [_key, _frames, _delete]] call CBA_fnc_execNextFrame;
