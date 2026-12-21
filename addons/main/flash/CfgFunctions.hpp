class flash
{
    file = "z\rti\addons\main\flash";

    class flashInitSettings {};
    class flashInit {};

    // Atis -> kendi namlu alevim (yalnizca termalde)
    class flashOnFired {};
    class flashIntensity {};

    // Tek karelik sensor doygunlugu: ust / alt bant (ekran ogesi, nisangahin USTUNDE)
    class flashFrame {};
    // Tek karelik parlama: tum goruntu (post-process carpim, nisangah maskesinin ALTINDA kalir)
    class flashUnder {};
    // Yumusak parlama: tum goruntu aninda aydinlanir, yumusakca soner (bandin arkasinda)
    class flashSoft {};
    // Geri tepme bulanikligi (RadialBlur)
    class flashRecoil {};
};
