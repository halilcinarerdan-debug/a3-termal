/*
    Fonksiyon: RTI_fnc_inThermal
    Çalışma yeri: İstemci

    Bu istemcide şu an termal görüntü var mı?
      - Oyuncu nişangah / nişancı görünümünde (cameraView "GUNNER") VE görüş modu 2 (termal), YA DA
      - Zorlama açık (Shift + Ctrl + T: Zeus kamerası / test), YA DA
      - Zeus kamerasının kendi görüş modu termal (komut kameraya uygulanabiliyorsa; belgesiz).

    Parametreler: yok
    Dönüş: BOOL
*/

if (isNull player) exitWith {false};

// Görüş modu nişangahtan çıkınca da 2 kalıyor (silahın modu); bu yüzden nişangah görünümü de şart.
((((call RTI_fnc_visionMode) select 0) == 2) && {cameraView == "GUNNER"})
|| {missionNamespace getVariable ["RTI_forced", false]}
|| {!isNull curatorCamera && {(currentVisionMode curatorCamera) == 2}}
