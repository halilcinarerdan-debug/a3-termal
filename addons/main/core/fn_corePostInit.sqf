/*
    Fonksiyon: RTI_fnc_corePostInit
    Çalışma yeri: İstemci (XEH_postInit.sqf çağırır)

    - CBA "visionMode" oyuncu olayı: termale girince / çıkınca çimen (arazi ızgarası) ayarını uygular / geri alır.
    - Zorlama tuşu (Zeus): varsayılan Shift + Ctrl + T. Zeus kamerasında "N" ile açılan termal, oyuncu biriminin
      görüş modunu değiştirmez; bu tuşla RTI termali aktif sayar (namlu alevi, çimen ayarı).

    Parametreler: yok
    Dönüş: yok
*/

["visionMode", {
    params ["", "_mode"];
    [_mode == 2 || {missionNamespace getVariable ["RTI_forced", false]}] call RTI_fnc_tiClutter;
}, true] call CBA_fnc_addPlayerEventHandler;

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
