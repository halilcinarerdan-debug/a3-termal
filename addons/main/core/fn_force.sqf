/*
    Fonksiyon: RTI_fnc_force
    Çalışma yeri: İstemci (tuş: Shift + Ctrl + T; konsol: [true] call RTI_fnc_force;)

    Termali görüş moduna BAKMADAN aktif sayar / bırakır. Zeus kamerasında "N" termali oyuncu biriminin görüş modunu
    değiştirmez (currentVisionMode birimi sorar, kamerayı değil); bu yüzden Zeus'ta ateş eden bir birimi izlerken
    namlu alevi ve çimen ayarı için bu kullanılır.

    Parametreler:
        0: BOOL - true aç, false kapat (varsayılan true)
    Dönüş: yok
*/

params [["_on", true, [true]]];

RTI_forced = _on;
// Efektler bir sonraki karede RTI_fnc_corePostInit döngüsünde açılır / kapanır.
systemChat (["[RTI] Termal zorlama kapali.", "[RTI] Termal ZORLA aktif (Shift+Ctrl+T ile birak)."] select _on);
