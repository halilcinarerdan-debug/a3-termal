/*
    Fonksiyon: RTI_fnc_envUpdate
    Çalışma yeri: İstemci

    Ortam modelini hesaplar ve RTI_env_k = [kontrastK, bulanıklıkK, gürültüK, gerçekGüneşYükü, sıcaklık°C]
    ve RTI_env_solar = RTI_fnc_envSolar çıktısı
    değişkenine yazar. En çok 20 sn'de bir çalışır (zorlanmadıkça).

    Fizik özeti (gerçek ölçümlere göre, bkz. RTI_fnc_envSolar):
      - İnsan yüzeyi ~33 °C. Arka plan = hava + güneş yükü (zemin, en çok ~28 °C fazlası, öğleden sonra tepe).
        Kontrast, insanla arka plan arasındaki farkla orantılı: kontrastK = 0.55 + 0.55 * |33 - arkaPlan| / 25.
        Çölde öğleden sonra zemin insandan SICAK olabilir (fark yine büyür ama ters işaretli: zemin parlak).
      - Sis ve yağmur kontrastı düşürür, bulanıklığı ve gürültüyü artırır.
    Sapma "Ortam etkisi şiddeti" ile ölçeklenir.

    Çıktının kullanıcıları: RTI_fnc_sensorParams (kontrast/bulanıklık/gürültü), RTI_fnc_vehViewTick
    (güneş -> park halindeki araç gövdesi).

    Parametreler:
        0: BOOL - true ise 20 sn sınırını yok say (varsayılan false)

    Dönüş: yok
*/

params [["_force", false, [false]]];

if (!_force && {(diag_tickTime - (missionNamespace getVariable ["RTI_env_lastT", -999])) < 20}) exitWith {};

RTI_env_lastT = diag_tickTime;

private _temp = call RTI_fnc_envTemperature;
private _strength = RTI_env_strength;

RTI_env_solar = call RTI_fnc_envSolar;
private _solar = RTI_env_solar select 1;
private _background = _temp + (RTI_env_solar select 3);
private _delta = ((abs (33 - _background)) / 25) min 1.2;

private _contrastK = 0.55 + (0.55 * _delta);
_contrastK = _contrastK * (1 - (0.4 * fog) - (0.25 * rain));
_contrastK = (_contrastK max 0.4) min 1.3;

private _blurK = 1 + (1.2 * fog) + (0.6 * rain) + (0.4 * ((1 - _contrastK) max 0));
private _noiseK = 1 + (0.6 * rain) + (0.4 * fog);

// Sapmayı şiddetle ölçekle (1 = hesaplanan).
RTI_env_k = [
    1 + ((_contrastK - 1) * _strength),
    1 + ((_blurK - 1) * _strength),
    1 + ((_noiseK - 1) * _strength),
    _solar,
    _temp
];

if (RTI_core_debug) then {
    diag_log format [
        "[RTI][ENV] sicaklik %1 C | gercek gunes yuku %2 (zemin +%9 C, oyun %10, fazlalik %11) | sis %3 yagmur %4 bulut %5 | kontrastK %6 bulaniklikK %7 gurultuK %8 | oyun ambientTemperature %12",
        _temp toFixed 1, _solar toFixed 2, fog toFixed 2, rain toFixed 2, overcast toFixed 2,
        (RTI_env_k select 0) toFixed 2, (RTI_env_k select 1) toFixed 2, (RTI_env_k select 2) toFixed 2,
        (RTI_env_solar select 3) toFixed 1, (RTI_env_solar select 4) toFixed 2, (RTI_env_solar select 2) toFixed 2,
        call RTI_getAmbientTemp
    ];
};
