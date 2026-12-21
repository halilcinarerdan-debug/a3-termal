/*
    Fonksiyon: RTI_fnc_inThermal
    Çalışma yeri: İstemci

    Bu istemcide şu an termal görüntü var mı?
      - Oyuncunun (ya da bindiği aracın koltuğunun) görüş modu 2 (termal), YA DA
      - Zorlama açık (Shift + Ctrl + T: Zeus kamerası / test), YA DA
      - Zeus kamerasının kendi görüş modu termal (komut kameraya uygulanabiliyorsa; belgesiz).

    Parametreler: yok
    Dönüş: BOOL
*/

if (isNull player) exitWith {false};

(currentVisionMode player == 2)
|| {missionNamespace getVariable ["RTI_forced", false]}
|| {!isNull curatorCamera && {(currentVisionMode curatorCamera) == 2}}
