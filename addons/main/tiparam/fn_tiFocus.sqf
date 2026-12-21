/*
    Fonksiyon: RTI_fnc_tiFocus
    Çalışma yeri: İstemci (termal nişangahtayken her kare, RTI_fnc_corePostInit)

    DİNAMİK ODAK: mercek odağı nişan alınan mesafeyi (RTI_aimDist) gecikmeyle izler; aradaki fark kadar görüntü
    bulanıklaşır. Yakın bir daldan uzak tarlaya geçince görüntü bir an bulanık olur, ~0.5-1 sn'de netleşir;
    nişangaha girerken de kısa bir odaklanma olur. Mesafe ölçen optiklerin otomatik odağına benzer.
    Hesap logaritmik mesafede yapılır (10 m -> 40 m farkı, 1000 m -> 4000 m farkı kadar bulanıklık verir).

    Parametreler: yok
    Dönüş: yok
*/

private _handle = missionNamespace getVariable ["RTI_pp_blur", -1];
if (_handle < 0 || {RTI_look_focus <= 0}) exitWith {};

private _ld = ln ((missionNamespace getVariable ["RTI_aimDist", 4000]) max 2);
if (isNil "RTI_focusL") then {RTI_focusL = _ld + 0.8};

RTI_focusL = RTI_focusL + ((_ld - RTI_focusL) * ((diag_deltaTime * 2.5) min 1));
private _defocus = ((abs (_ld - RTI_focusL)) / 1.4) min 1;

// Toplam bulanıklık 0.75 ile sınırlı (0.4.x'te yüksek DynamicBlur termali karartmıştı).
private _value = (RTI_look_blurBase + (_defocus * 0.45 * RTI_look_focus)) min 0.75;
_handle ppEffectAdjust [_value];
_handle ppEffectCommit 0;
