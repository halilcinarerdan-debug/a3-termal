/*
    Fonksiyon: RTI_fnc_inThermal
    Çalışma yeri: İstemci

    Bu istemcide şu an termal görüntü var mı?
      - Oyuncunun (ya da bindiği aracın koltuğunun) görüş modu 2 (termal), YA DA
      - Sensör zorlaması açık (Shift+Ctrl+T: Zeus kamerası / test). Zeus kamerasının "N" termali oyuncu biriminin
        görüş modunu değiştirmez; Zeus kamerasının kendi görüş modu okunabiliyorsa (denenir) tuşa gerek kalmaz.
      Not: araç ve insan termal parametreleri bundan bağımsız, her zaman yazılır; bu yalnızca lekeler / flaş / kalibrasyon için.

    Namlu flaşı, araç ısı lekesi ve otomatik termal kalibrasyon bunu kullanır.

    Parametreler: yok
    Dönüş: BOOL
*/

if (isNull player) exitWith {false};

(currentVisionMode player == 2)
|| {missionNamespace getVariable ["RTI_sensor_forced", false]}
// Zeus kamerası: komut kameraya da uygulanabiliyorsa (belgesiz) "N" termali kendiliğinden yakalanır; değilse 0 döner.
|| {!isNull curatorCamera && {(currentVisionMode curatorCamera) == 2}}
