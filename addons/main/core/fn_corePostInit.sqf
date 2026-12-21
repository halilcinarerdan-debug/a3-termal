/*
    Fonksiyon: RTI_fnc_corePostInit
    Çalışma yeri: İstemci (XEH_postInit.sqf çağırır)

    - CBA "visionMode" oyuncu olayı: termal nişangaha girince / çıkınca gürültü + bulanıklığı ve çimen (arazi ızgarası) ayarını açar / geri alır.
    - Zorlama tuşu (Zeus): varsayılan Shift + Ctrl + T. Zeus kamerasında "N" ile açılan termal, oyuncu biriminin
      görüş modunu değiştirmez; bu tuşla RTI termali aktif sayar (namlu alevi, çimen ayarı).

    Parametreler: yok
    Dönüş: yok
*/

// Görüş modu ya da kamera görünümü (nişangaha girme / çıkma) değişince termal durumu yeniden değerlendirilir.
// Not: görüş modu nişangahtan çıkınca da 2 kalıyor; asıl karar RTI_fnc_inThermal'da (cameraView "GUNNER" şartı).
private _update = {
    private _on = call RTI_fnc_inThermal;
    [_on] call RTI_fnc_tiClutter;
    [_on] call RTI_fnc_tiLook;
};
["visionMode", _update, true] call CBA_fnc_addPlayerEventHandler;
["cameraView", _update] call CBA_fnc_addPlayerEventHandler;
["vehicle", _update] call CBA_fnc_addPlayerEventHandler;
["turret", _update] call CBA_fnc_addPlayerEventHandler;
["featureCamera", _update] call CBA_fnc_addPlayerEventHandler;

[
    "RTI - Gerçekçi Termal",
    "RTI_forceToggle",
    ["Termali zorla aktif say (Zeus, test)", "Görüş moduna bakmadan RTI'yi termalde sayar, tekrar basınca bırakır. Zeus kamerasında termali N ile açtıktan sonra kullan."],
    {
        [!(missionNamespace getVariable ["RTI_forced", false])] call RTI_fnc_force;
        true
    },
    {},
    [20, [true, true, false]]
] call CBA_fnc_addKeybind;
