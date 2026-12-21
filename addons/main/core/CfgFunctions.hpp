class core
{
    file = "z\rti\addons\main\core";

    class coreInitSettings {};
    class coreCaps {};
    class corePostInit {};

    // Termal goruntu su an aktif mi (oyuncu termalde YA DA zorlama / Zeus kamerasi)
    class inThermal {};
    // Paletin kutbu (beyaz sicak / siyah sicak): flas bu yonde cizilir
    class polarity {};
    // Oyuncunun gorus modu + FLIR indeksi (aractaysa koltugun tareti)
    class visionMode {};
    // Optigin thermalMode[] listesinden gercek palet numarasi (FLIR indeksi palet degil, listedeki sira)
    class palette {};
    // Paletin en sicak rengi (namlu alevi bu renkte cizilir)
    class hotColor {};
    // PiP mercekli optik: ana ekran normal goruntudur, ekran efekti uygulanmaz
    class excluded {};
    // Zeus / test: termali gorus moduna bakmadan aktif say (Shift + Ctrl + T)
    class force {};

    // Teshis (debug konsolu): call RTI_fnc_diag;
    class diag {};
};
