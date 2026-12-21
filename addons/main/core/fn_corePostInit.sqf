/*
    Fonksiyon: RTI_fnc_corePostInit
    Çalışma yeri: İstemci (XEH_postInit.sqf çağırır)

    - Her kare: termal nişangaha girince / çıkınca doku efektlerini (aktif slot), nişan göstergesini ve çimen
      (arazi ızgarası) ayarını açar / geri alır; nişangahtayken nişan ışını (~20 Hz) ve dinamik odak (her kare).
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
RTI_lookSig = [];
RTI_aimNext = 0;
RTI_look_focus = 0;
RTI_aimDist = 4000;
RTI_aimTarget = false;
[{
    private _on = call RTI_fnc_inThermal;
    // Nişangahtayken oyunun efektleri düşürdüğü anlar: ateş modu (F), silah / namlu / şarjör değişimi, görüş modu /
    // FLIR paleti, araç / koltuk, menü (Esc) ya da harita. Bunlardan biri değişince efektler sıfırdan kurulur.
    if (_on) then {
        private _sig = [
            currentWeapon player, currentMuzzle player, currentWeaponMode player, currentMagazine player,
            currentVisionMode [player], vehicle player, cameraView, visibleMap, !isNull (findDisplay 49), isGamePaused
        ];
        if (_sig isNotEqualTo RTI_lookSig) then {
            private _first = RTI_lookSig isEqualTo [];
            RTI_lookSig = _sig;
            if (!_first && {RTI_thermalState}) then {
                RTI_lookNext = diag_tickTime + 0.5;
                [true, true] call RTI_fnc_tiLook;
            };
        };
    } else {
        RTI_lookSig = [];
    };
    if (_on isEqualTo RTI_thermalState) exitWith {
        if (!_on) exitWith {};
        // Nişangah içindeyken yarım saniyede bir efektleri yeniden açık tut: oyun optik / görüş modu değişiminde
        // efekti kapatırsa geri gelsin.
        if (diag_tickTime > RTI_lookNext) then {
            RTI_lookNext = diag_tickTime + 0.5;
            [true] call RTI_fnc_tiLook;
        };
        // Nişan ışını (mesafe + hedef) ~20 Hz, dinamik odak her kare.
        if (diag_tickTime > RTI_aimNext) then {
            RTI_aimNext = diag_tickTime + 0.05;
            [true] call RTI_fnc_tiAim;
        };
        call RTI_fnc_tiFocus;
    };
    RTI_thermalState = _on;
    RTI_lookNext = diag_tickTime + 0.5;
    RTI_aimNext = 0;
    RTI_focusL = nil;
    [_on] call RTI_fnc_tiClutter;
    [_on] call RTI_fnc_tiLook;
    [_on] call RTI_fnc_tiAim;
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
