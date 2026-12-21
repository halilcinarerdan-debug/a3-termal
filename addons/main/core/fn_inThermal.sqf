/*
    Fonksiyon: RTI_fnc_inThermal
    Çalışma yeri: İstemci

    Bu istemcide şu an termal görüntü var mı?
      - Oyuncunun (ya da bindiği aracın koltuğunun) görüş modu 2 (termal), YA DA
      - Sensör zorlaması açık (Shift+Ctrl+T: Zeus kamerası / test). Zeus kamerasının "N" termali oyuncu biriminin
        görüş modunu değiştirmediği için Zeus'ta yalnız bu yol çalışır.

    Namlu flaşı, araç ısı lekesi ve otomatik termal kalibrasyon bunu kullanır.

    Parametreler: yok
    Dönüş: BOOL
*/

if (isNull player) exitWith {false};

(currentVisionMode player == 2) || {missionNamespace getVariable ["RTI_sensor_forced", false]}
