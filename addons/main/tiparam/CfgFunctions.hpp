class tiparam
{
    file = "z\rti\addons\main\tiparam";

    class tiInitSettings {};
    class tiPostInit {};

    // Motorun termal parametreleri (setTIParameter): sicak hedef vurgusu + isleme cozunurlugu
    class tiApply {};
    // Termal nisangah dokusu: gurultu + hafif bulaniklik (yalnizca nisangah icinde)
    class tiLook {};
    // 4 slot: aktif optigin slotu (genel / arac 1 / arac 2 / hava) ve ayarlari
    class tiSlot {};
    // Nisan isini: mesafe + hedef; nisan gostergesi (kirmizi / yesil ya da kontrast nokta)
    class tiAim {};
    // Dinamik odak: mesafe degisince bulaniklik, gecikmeli netlesme
    class tiFocus {};
    class tiGetDefault {};

    // Termalde cimen (arazi izgarasi): girince uygula, cikinca geri yukle
    class tiClutter {};
};
