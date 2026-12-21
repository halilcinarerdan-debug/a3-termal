/*
    Fonksiyon: RTI_fnc_corePostInit
    Çalışma yeri: İstemci (XEH_postInit.sqf çağırır)

    - Her kare: termal nişangaha girince / çıkınca gürültü + bulanıklığı ve çimen (arazi ızgarası) ayarını açar / geri alır.
    - Zorlama tuşu (Zeus): varsayılan Shift + Ctrl + T. Zeus kamerasında "N" ile açılan termal, oyuncu biriminin
      görüş modunu değiştirmez; bu tuşla RTI termali aktif sayar (namlu alevi, çimen ayarı).

    Parametreler: yok
    Dönüş: yok
*/

// Termal nişangah durumu HER KARE denetlenir, yalnızca değişince iş yapılır (çok ucuz: iki komut).
// Olay tabanlı yöntem (visionMode / cameraView) güvenilmezdi: nişangaha girerken kamera görünümü ile görüş modu
// farklı karelerde değişiyor; olay yanlış anda yakalanınca efekt açılmıyordu (1.0.3).
RTI_thermalState = false;
RTI_lookNext = 0;
[{
    private _on = call RTI_fnc_inThermal;
    if (_on isEqualTo RTI_thermalState) exitWith {
        // Nişangah içindeyken yarım saniyede bir efektleri yeniden açık tut: oyun optik / görüş modu değişiminde
        // efekti kapatırsa geri gelsin.
        if (_on && {diag_tickTime > RTI_lookNext}) then {
            RTI_lookNext = diag_tickTime + 0.5;
            [true] call RTI_fnc_tiLook;
        };
    };
    RTI_thermalState = _on;
    RTI_lookNext = diag_tickTime + 0.5;
    [_on] call RTI_fnc_tiClutter;
    [_on] call RTI_fnc_tiLook;
}, 0] call CBA_fnc_addPerFrameHandler;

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
