# Aşama 1 — oyunda test rehberi (v0.1)

Kod HEMTT ile derlendi ama **hiç oyunda çalıştırılmadı**. Bu rehber, hangi parçanın gerçekten çalıştığını
sırayla kanıtlamak içindir. Her adımın sonunda "beklenen" ve "bana ne gönder" var.

| Kademe | Nasıl | Neyi kanıtlar | Neyi **kanıtlamaz** |
|--------|-------|---------------|---------------------|
| 1. Editör (SP) | Eden → Play | sensör, kendi flaşım, araç modeli, komut desteği | ağ, başkalarının flaşı (uzak istemci) |
| 2. Hosted MP | Eden → In Multiplayer | MP ortamı | uzak istemci yolu (host aynı zamanda sunucu) |
| 3. Yerel dedicated + 2 istemci | `arma3server_x64.exe` + iki `arma3_x64.exe` | **gerçek ağ yolu**: başkalarının flaşı, araç durum yayını, JIP | — |

İpuçları:
- Başlatma: `-mod=@CBA_A3;@RTI;@RHS...;@CUP... -showScriptErrors`
- Debug konsolu: **Local Exec** = senin makinen. Sonuçlar RPT'de (`%LOCALAPPDATA%\Arma 3\*.rpt`, `[RTI]` ara).
- Oyun açıkken PBO değiştirilemez; her değişiklikten sonra `hemtt build`.

---

## 0. Hazırlık

1. `hemtt build` → `.hemttout/build` içindeki `@RTI`'yı mod klasörüne kopyala.
2. Ana menü → **Options → Addon Options → "RTI - Gerçekçi Termal"** kategorileri görünmeli (Genel, Sensör, Namlu flaşı, Araç ısı modeli).

## 1. Yükleme ve komut desteği

Eden'de VR haritası, bir oyuncu birimi → **Play**. Debug konsolu, Local Exec:

```sqf
call RTI_fnc_diag;
```

Beklenen: sohbet satırında "Tanı raporu panoya kopyalandı". **Raporu bana yapıştır** (Ctrl+V). Özellikle:
`yetenek | setVehicleTIPars=… getVehicleTIPars=…` ve `ilgili komutlar (…)` satırları.

RPT'de `[RTI][SCOPE] termal optik: toplam N | RHS x | CUP y` satırı çıkmalı (RHS/CUP yüklüyse x, y > 0).
**O RPT satırlarını da gönder** (RHS/CUP optik listesi).

## 2. Sensör (ekran işleme) — termal optik gerekir

Oyuncuya termal bir optik ver (RHS veya CUP termal nişangah / vanilla TWS) ve nişan al.

- Termal açıkken **Addon Options → Sensör**'deki sürgüler **anında** görüntüyü değiştirmeli
  (kontrast 0.5 ↔ 1.2, gürültü 0 ↔ 1, yumuşatma 0 ↔ 1.5). Değiştirmiyorsa varsayım A4 yanlış.
- Termalden çıkınca (normal görüş) görüntü **tamamen eski haline** dönmeli.
- "Sensör efektleri aktif" kapalıyken görüntü vanilla olmalı.
- **Hiç değişiklik olmuyorsa** (sürgüler görüntüye etki etmiyorsa) bunu özellikle bildir: PP efektlerinin termalde
  çizilmesi (varsayım A4) o zaman çözülmemiş demektir. Efektlere zaten `ppEffectForceInNVG` uygulandı; yetmediyse
  başka bir yol (ör. optiğin kendi `opticsPPEffects` ayarı) gerekir.

**Gönder:** hangi optikte test ettin, "daha az uzaylı" mı oldu (kontrast/parlaklık hangi değerde iyi göründü), ekran görüntüsü.

PiP (render-target) mercekli bir optikse: normal ana ekran bozuluyorsa optik sınıfını "Efekt uygulanmayacak optikler"e yaz.

## 2a00000000. MOTORUN TERMAL PARAMETRELERİ: "Arma 2 tarzı" (0.6.0)

Hedef: arazideki ağaç / bina / kaya gereksiz parlamasın; her şey koyu, yalnız insanlar ve motorlar beyaz (Arma 2 FLIR görüntüsü gibi).
Araç: `setTIParameter` (motorun KENDİ termal eşlemesi; post-process değil). Parametreler: `OutputRangeStart` (aralık başlangıcı),
`OutputRangeWidth` (genişlik, oyun varsayılanı 0.8), `UpdateHistogram` (otomatik aralık), `FilmGrain`, `Blur`.
Fikir: histogramı kapatıp (sabit aralık) başlangıcı yukarı kaydırmak; ortam sıcaklığındaki nesneler aralığın altında kalır, siyaha gider.
**Doğrulanmadı**; BI hata kaydı T185536, 2.18'de aralık parametrelerinin beklendiği gibi davranmayabileceğini söylüyor. Zeus kamerasında da çalışmalı.

1. `call RTI_fnc_diag;` -> "termal motor" satırını gönder (komut imzası ve oyunun parametre değerleri orada).
2. Termalde (Zeus olabilir), ağaç/bina ve bir asker/araç görünürken:
   `["start"] call RTI_fnc_tiLadder;`  sonra  `["width"] call RTI_fnc_tiLadder;`  (her biri ~45 sn; sonunda eski değerlere döner)
   Bana yaz: hangi adımda ağaç/binalar koyulaşıyor, hangi adımda asker/araç da kararmaya başlıyor.
3. Ya da doğrudan canlı ayar (Ctrl + Shift ile): Yukarı/Aşağı = başlangıç ±0.05, Sağ/Sol = genişlik ±0.05, H = histogram aç/kapat,
   End = değerleri panoya kopyala. Arma 2 görüntüsüne en yakın noktada End'e basıp bana yapıştır.
4. Kalıcı yapmak için: Addon Options > "Termal motor (setTIParameter)" sürgülerine o değerleri gir, "Termal motor ayarlarını uygula"yı aç.

## 2a0000000. HDR POZU (aperture) ölçümü (0.5.0)

A3TI'nin dosya adlarından (`setAperture`, `adjustAperture`) termal parlaklığın post-process'in ALTINDA, oyunun HDR pozuyla (kamera açıklığı) sürülüyor
olabileceği çıkarıldı. Bu, kontrast/ofsetin beklendiği gibi davranmamasını ve uzak bölgelerin bembeyaz kalmasını (aşırı pozlama) açıklayabilir.

1. `call RTI_fnc_diag;` çıktısındaki **"ilgili komutlar"** satırını gönder (içinde `setAperture` / `setApertureNew` / `apertureParams` imzaları görünür).
2. Termal görüntüye bakarken (uzak ağaç ve zemin görünürken): `call RTI_fnc_apertureLadder;` 10 adım x 5 sn, sonunda otomatiğe döner.
   Bana yaz: hangi değerlerde ekran **daha parlak / daha karanlık**, hangi adımda **uzak beyaz bölge griye inip detaylanıyor**, hangi adımda çok karanlık.

## 2a000000. CANLI AYAR (0.4.9): görünümü tuşlarla bul, değerleri bana yapıştır

Menüden sürgü değiştirmek yavaş. Termale (veya Shift+Ctrl+T ile zorlanmış) bakarken, **hepsi Ctrl + Alt ile**:

| Tuş | Ne yapar |
|-----|----------|
| Yukarı / Aşağı | parlaklık +10% / -10% |
| Sağ / Sol | kontrast +10% / -10% |
| PageUp / PageDown | siyah seviyesi +0.03 / -0.03 |
| **End** | değerleri sohbete yazar **ve panoya kopyalar** |
| Home | canlı modu kapatır (hazır ayara döner) |

Kullanım: Hazır ayar = Gözetleme. Termale bak, istediğin görünüme gelene kadar tuşlarla oyna (her basışta ekran anında değişir). Beğendiğin noktada **End**,
sonra Ctrl+V ile bana yapıştır: `parlaklik=... kontrast=... siyahSeviyesi=...`. Bu üç sayıyı hazır ayara sabit yazarım. Farklı kadrajlar için
(uzak ağaçlar, yakın zemin, araç) ayrı ayrı bakıp her biri için sayıları gönderebilirsin. Tuşlar CBA > Tuş Atamaları'ndan değiştirilebilir;
Zeus'ta çalışmazsa konsol: `["b", 1] call RTI_fnc_liveAdjust;` (b / c / o, yön 1 ya da -1), `["report", 0] call RTI_fnc_liveAdjust;`.

## 2a00000. "AC-130 / gözetleme kamerası" görünümü (0.4.8)

Hedef (iki referans: gözetleme uçağı kamerası): zemin, ağaç, duvar **dar bir orta-gri bantta, düşük kontrastla ve ince dokuyla**; yalnızca ısı kaynakları
(araç motoru, patlama) beyaza vurur. Bu, sert siyah-beyaz değil, sahnenin **sıkıştırılması**dır.

Hazır ayar = **Gözetleme** (başlangıç tahmini: parlaklık 0.6, kontrast 0.55). Ayarla (Hazır ayar = Elle, aynı iki sürgü):
- **Uzaktaki zemin/ağaç hâlâ beyazsa:** Parlaklığı düşür (0.6 -> 0.45 -> 0.3).
- **Görüntü çok karanlıksa:** Parlaklığı yükselt (0.6 -> 0.8). Çok soluk / silikse kontrastı daha da düşür (0.55 -> 0.4).
- **Araç beyaz kalıyor mu?** Motor çalışırken (araç ısı modeli) ve hareketteyken araç beyaza yakın olmalı; kalıyorsa ayar iyidir.
Bulduğun parlaklık ve kontrast değerlerini yaz; hazır ayara sabit yazarım.

## 2a0000. Uzak bölgeler / ağaçlar bembeyaz (0.4.7)

Gözlem: tüm hazır ayarlarda (Dengeli, Agresif, Siyah) uzaktaki zemin ve ağaçlar bembeyaz kalıyor. Bu, o piksellerin değerinin tavanın (1.0) çok üstünde
olduğunu düşündürür; kontrast yükseltmek onları parlatır, küçük ofset indirmez. 1'in ALTINI ölçen yeni ladder modları (aynı kadrajda, vanilla termal açıkken):
`["gainlow"] call RTI_fnc_ppLadder;`  ve  `["contrastlow"] call RTI_fnc_ppLadder;`  (her biri 1 -> 0.1, 7 adım). Hangi adımda uzaktaki beyaz gri/detaylı hale geliyor
ve hangi adımda yakın hedef (tank/asker) bozuluyor? Slider aralıkları da genişledi (parlaklık/kontrast 0.05-4, siyah seviyesi -1.5..0.5).

## 2a000. Bulanıklık ekranı karartıyor (0.4.6)

Ölçüm: renk/kontrast katmanı Nötr'de karartmıyor; **bulanıklık (DynamicBlur) katmanı açılınca ekran kararıyor**. 0.4.6'da tüm hazır ayarlarda bulanıklık 0
(efekt devre dışı), Elle'deki bulanıklık sürgüsü varsayılan 0. Gürültü (FilmGrain) katmanı **henüz tek başına ölçülmedi**: Nötr'de "Katman: gürültü"yü aç, karartıyor mu?
Hazır ayarları (Dengeli, Agresif, Siyah) artık bulanıklıksız dene: kontrast / siyah seviyesi ekranı karartıyor mu, çimen sönüyor mu?

## 2a00. Güvenli başlangıç: tüm katmanlar KAPALI (0.4.5)

0.4.5'te dört PP katmanı (renk/kontrast, zemin tabanı, gürültü, bulanıklık) **varsayılan KAPALI** ve "PP'yi termal/NVG'de zorla" KAPALI:
yeni kurulumda görüntü vanilla'dır. Karartmayı bulmak için Addon Options → RTI → Sensör altında sırayla:
1. Hazır ayar = Nötr. Hepsi kapalıyken görüntü normal olmalı (değilse sorun PP'de değil, başka bir yerde: RPT'yi gönder).
2. Sırayla **tek bir** katmanı aç, termale bak, kapat: "Katman: bulanıklık", "Katman: gürültü", "Katman: renk / kontrast", "Katman: zemin tabanı".
3. Hangi katmanı açınca ekran karardı? Yaz. (Menüde "Katman:" kutuları yoksa yüklü PBO eski: 0.4.5'i paketle.)
Hiçbir katman açıkken efekt görünmüyorsa "PP'yi termal/NVG'de zorla"yı aç ve yukarıdaki adımları tekrarla.

## 2a0. Nötr ayarda bile ekran SİMSİYAH (0.4.4)

Nötr hazır ayarda kontrast / ofset / parlaklık hiç değişmez; yine de kararıyorsa sebep başka bir PP katmanı ya da `ppEffectForceInNVG`'dir.
0.4.4'te `ppEffectForceInNVG` artık **varsayılan KAPALI** (ayar: "PP'yi termal/NVG'de zorla"). Önce bununla dene; efekt hiç görünmüyorsa aç.

Ayrıştırma (termal görüntüye bakarken, debug konsolu): `call RTI_fnc_ppBisect;`
Her PP efektini tek başına, nötr değerle, ForceInNVG AÇIK ve KAPALI olarak 5 sn dener (adım 0: efekt yok). Sohbete `BISECT ADIM n/6: ...`
yazar. **Hangi adımlar ekranı karartıyor, hangileri normal?** (ör. "3 ve 4 karartıyor, diğerleri normal" -> FilmGrain suçlu).
Menüden de aynısı: Addon Options → RTI → Sensör → "Katman: ..." kutuları (renk, zemin tabanı, gürültü, bulanıklık) tek tek kapatılabilir.

## 2a. KALİBRASYON: ekran tamamen kararıyorsa (0.4.2)

Gözlem: Agresif (kontrast 2.2, ofset -0.30) Zeus'ta ekranı **tamamen karartıyor**. Bu iki şeyi söyler: (1) post-process termal görüntünün
üstüne **çiziliyor** (varsayım A4 doğrulandı), (2) ColorCorrections kontrast / ofset matematiği benim varsaydığım gibi **değil**.
Bu yüzden hesap yerine ölçüyoruz. **Önce** Hazır ayar = **Nötr** (0.4.3'te varsayılan: ton vanilla ile aynı, karartmaz) ya da Yumuşak yap; kontrast > 1 olan ayarlar (Dengeli, Agresif, Siyah) bu ortamda ekranı karartıyor; ekran kararıyorsa Shift+Ctrl+T ile efekti kapat.

Termal görüntüye (Zeus + Shift+Ctrl+T açık değilken, vanilla termal) çimen ve bir tank/asker görünecek şekilde bak, debug konsolunda sırayla:

```sqf
["offset"] call RTI_fnc_ppLadder;     // siyah seviyesi 0 -> -0.8  (8 adım x 5 sn)
["contrast"] call RTI_fnc_ppLadder;   // kontrast 1 -> 4
["gain"] call RTI_fnc_ppLadder;       // parlaklık çarpanı 1 -> 4
["blur"] call RTI_fnc_ppLadder;       // bulanıklık 0 -> 3
["grain"] call RTI_fnc_ppLadder;      // gürültü 0 -> 0.8
```

Her adımda sohbete `KALIBRASYON <mod>: adim n/N -> deger x` yazılır. **Her mod için bana şunu yaz:**
(a) çimenin kaybolmaya başladığı adım/değer, (b) tankın/askerin bozulmaya (griye/siyaha) başladığı adım/değer, (c) ekranın tamamen karardığı adım/değer.
Bu üç sayıdan hazır ayar değerlerini ölçüye göre yeniden yazarım. Mod seçeneğini değiştirmeden herhangi bir mod tek başına yeterli ilk veridir:
en bilgilendirici olan **offset** ve **contrast**.

## 2b2. Efektler hiç değişmiyorsa (sırayla kontrol et)

1. **Hangi sürüm yüklü?** `call RTI_fnc_diag;` ilk satır `surum (yuklu PBO, CfgPatches)=...` söyler. Komut yoksa / hata veriyorsa
   yüklü PBO **eski**: Mikero ile yeniden paketle, eski `rti_main.pbo`'yu sil/üzerine yaz, oyunu tamamen kapatıp aç.
2. **Zeus kullanıyorsan RTI KAPALIDIR.** Zeus'ta "N" ile açılan termal oyuncu biriminin görüş modunu değiştirmez; RTI görüş modunu
   izlediği için efektler **hiç devreye girmez ve gördüğün görüntü vanilladır**. Zeus'ta termali "N" ile aç, sonra
   **Shift + Ctrl + T** (CBA tuş ataması, "RTI - Gerçekçi Termal" altında değiştirilebilir) ile RTI efektlerini aç / kapat.
   Tuş Zeus ekranında çalışmazsa konsol: `[true] call RTI_fnc_sensorForce;` / `[false] ...`. Gerçek oynanışta (asker, optik, araç
   nişangahı) bunlar gerekmez; efektler termale girince kendiliğinden açılır.
   **Efekt çalışıyor mu?** `call RTI_fnc_diag` raporundaki `sensor durumu` satırına bak: `efekt calisiyor=true` ve `tutamac` değerleri `>= 0` olmalı.
3. **Post-process termalde çiziliyor mu?** Termal görüntüye bakarken `call RTI_fnc_ppTest;`. Ekran 3.5 sn **kırmızı**, sonra 3.5 sn **mavi**
   boyanmalı. Yorum tablosu fonksiyonun başlığında; **kırmızı mı / mavi mi / hiçbiri mi** olduğunu bana yaz.
4. **Video ayarı:** Ayarlar → Video → **Post Process Quality** "Disabled" olmasın. Kapalıysa script post-process efektleri çizilmez.
   (RPT'de `[RTI][SENSOR] PP efekti olusturulamadi` satırı bunun işaretidir; ekranda da uyarı çıkar.)
5. **CBA ayarı:** Addon Options → RTI → Sensör → "Sensör efektleri aktif" açık, "Hazır ayar" Agresif ya da Siyah olmalı.
6. RPT'de (`%LOCALAPPDATA%\Arma 3\*.rpt`) `[RTI]` ya da `Error` satırı varsa gönder.

## 2c. Hazır ayarlar, siyah-beyaz farkı, ortam modeli ve Zeus

**Zeus kamerasında test ediyorsan:** "N" ile açılan termal oyuncu birimini etkilemez; RTI otomatik devreye girmez.
Termal görüntüdeyken debug konsolunda:

```sqf
[true] call RTI_fnc_sensorForce;     // B: RTI efektleri açık
[false] call RTI_fnc_sensorForce;    // A: vanilla
```

1. **Hazır ayar karşılaştırması:** Addon Options → Sensör → "Hazır ayar" = Agresif / Dengeli / Yumuşak. Agresif'te:
   zemin ve çimen yamaları **siyaha yakın**, sıcak cisimler beyaz, görüntü belirgin yumuşak olmalı. Uzaktaki asker zeminden
   ayrışıyor mu? **Çimen hâlâ görünüyorsa** Hazır ayar = **Siyah (çimeni sil)** dene (kontrast 2.6, siyah seviyesi -0.45):
   çimen siyaha gömülür ama insan giysisi de koyulaşır, yalnızca yüz/el parlak kalır; hangi uzlaşma sana uyuyor bana yaz.
   Çimen yine görünüyorsa önce **Zeus'ta `[true] call RTI_fnc_sensorForce;`** açık mı kontrol et (açık değilse görüntü
   vanilladır), sonra "Ortam etkisi şiddeti"ni 0 yap (gündüz/sıcakta ortam modeli kontrastı düşürür).
   **Siyah-beyaz farkı hâlâ az ise**: Hazır ayar = Elle, kontrast 2.2-2.8, siyah seviyesi -0.3...-0.4 dene
   ve değerleri bana yaz.
2. **Ortam modeli:** "Hava sıcaklığını elle ver" aç; 35 °C ile -5 °C arasında değiştir. Sıcakta kontrast belirgin
   düşmeli (nesneler zeminle eşitlenir), soğukta artmalı. `call RTI_fnc_diag` satırında `ortam [...]` değerlerini gör.
   Kontrast beklediğinden düşük kalıyorsa "Ortam etkisi şiddeti"ni 0'a çek (ortam etkisini kapatır).
3. **Zemin tabanı / toprak:** Toprak artık simsiyah olmamalı (koyu gri), çimen yamaları toprakla aynı koyu griye oturup kaybolmalı,
   **yukarı baktığında gökyüzü siyah** olmalı. Hazır ayar = Elle ile "Zemin tabanı" sürgüsünü 0 (saf siyah) ↔ 0.3 oynat. Yüzeye göre
   taban açıkken bir asfalt yola, sonra kuma/toprağa bak (gece): taban asfaltta belirgin yüksek, kumda düşük olmalı. `call RTI_fnc_diag`
   satırı `yuzey [zeminK, gokK, grup, sinif]` bakılan yüzeyi gösterir; **grup yanlışsa (ör. toprak yerine bilinmeyen) o satırı ve
   RPT'deki `[RTI][SURF]` satırlarını gönder**, eşlemeyi düzeltelim.
4. **Çimen:** Agresif'te çimen yamaları yeterince sönüyor mu? Sönmüyorsa `call RTI_fnc_exportClutter` çıktısını gönder;
   gerekirse "Termalde çimeni kapat"ı dene (uyarı: ekran kısa süre takılabilir).

## 2d. Karakter / silah ısısı kimden geliyor? (ayrıştırma testi)

Bu modun kodu piyade vücut ısısına **ve** piyade silahı ısısına dokunmaz (yalnızca araçlara `setVehicleTIPars`
uygular). Termalde görülen asker ve silah ısısı oyunun / sahip modun model dokusundan gelir (BI wiki: TI dokusunun alfa
kanalı insanlarda metabolizma ısısı, silah/tank namlusunda namlu ısısıdır).

1. **Sahibi bul:** silah elindeyken, bir askere bakarken `call RTI_fnc_diagOwner;` — raporda silah ve birim için
   `tanimlayan mod` ve `model` yolu çıkar (`\A3\` vanilla, `\rhsusf\...` RHS, `\CUP\...` CUP). **Raporu (Ctrl+V) bana yapıştır.**
2. **Silah ısınması hangi mekanizmadan?** Aynı sahnede, aynı atış sayısıyla sırayla dene ve her seferinde termalde
   silahın ısınıp ısınmadığına bak:
   - vanilla bir silah (ör. MX), **ACE overheating kapalı** (ACE ayarları → Overheating → kapat);
   - aynı silah, **ACE overheating açık**;
   - bir **CUP** silahı ve bir **RHS** silahı (ACE overheating kapalıyken).
   Hangi kombinasyonda ısınıyorsa kaynak odur: vanilla motor / ACE / silah modeli. RTI'yi test için tamamen çıkarmak
   en temiz yoldur; çıkarmadan da olur (RTI piyade silahına dokunmuyor), ama o durumda "Namlu flaşı → Kendi silahım"
   kapalı olsun ki ekran parlaması karışmasın.
3. **Ayrım ipucu:** ısınma ateşle birlikte kademeli artıp dakikalarca sönüyorsa bir ısıl simülasyondur (motor ya da
   ACE); ateşin hemen ardından tüm ekranın ~0.15 sn parlaması ise bizim ekran flaşımızdır.

## 3. Kendi silahım için flaş

Termal optikle birkaç tek atış, sonra otomatik atış.

- Her atışta görüntü kısa süre **parlamalı** ve ~0.15 sn'de normale dönmeli.
- Palet **siyah sıcak** ise Addon Options → "Termal palet kutbu" = Siyah sıcak yap; flaş koyu yöne gitmeli.
- **Otomatik kutup (deneysel):** "Termal palet kutbu" = Otomatik yap, optikte paleti değiştir (`N`); flaşın yönü
  palete uyumlu değişmeli. Uymuyorsa `call RTI_fnc_diag` çıktısındaki `gorus [mod, flirIndeksi]` değerini her palet için
  not edip bana gönder (hangi indeks hangi palet), eşlemeyi düzeltelim.
- Susturuculu silahta flaş belirgin şekilde zayıf olmalı.

## 4. Sıcak parçacık görünürlüğü (kritik test)

Termal optikten bakarken debug konsolunda:

```sqf
call RTI_fnc_testHeatSpot;
```

25 m önünde 10 sn'lik küçük bir parçacık çıkar. **Termalde parlak mı görünüyor?**

- Evet → "Başkalarının namlu ateşi" yöntemi çalışır; ışık kaynakları (lamba/far/fişek) bunun üstüne eklenecek.
- Hayır (görünmüyor ya da soluk) → o yöntemden vazgeçeriz; bana söyle, farklı yöntem deneriz.

## 5. Araç ısı modeli

Bir tank / zırhlı / kamyon yerleştir, içine bin (ya da bakılan araç olsun). Debug konsolu:

```sqf
[] call RTI_fnc_diagTrace;
```

120 sn boyunca saniyede bir `[RTI][TRACE]` satırı RPT'ye yazılır. Bu sürede sırayla: **motoru aç → bekle (10 sn) →
sür (20 sn) → dur → ateş et (varsa silah) → motoru kapat**. Satırlardaki `TIPars=[a,b,c]` değerleri ve
`RTI_eng/whl/wpn` durumlarını izle.

- Motor açılınca hangi indeks (0/1/2) artıyor? Sürerken? Ateş edince? **Trace satırlarını bana gönder.**
  `TIPars` satırı `[aliveFactor, movementFactor, metabolismFactor]` sırasıdır. BI wiki, `setVehicleTIPars` sırasını
  `[motor+gövde, tekerlek/palet, ana silah]` olarak veriyor; beklenen: motor açılınca 1., sürerken 2., ateş edince 3. değer
  artar. Farklı çıkarsa Addon Options → "TI parametre sırası"nı düzelt.
- Kritik gözlem: motor kapalıyken **bizim yazdığımız** değerler oyunun kendi değerleriyle çakışıyor mu (değerler ileri
  geri zıplıyor mu)? Zıplıyorsa oyun üzerine yazıyor demektir (varsayım A3b); bana bildir.
- Motoru kapatınca değerler yavaşça düşmeli (tank ~25 dk yarı-ömür; hızlı görmek için
  "Soğuma süresi çarpanı" = 0.1).
- Termalden araca bakarken motor bölgesinin zamanla söndüğü gözle görülmeli.

Komut yoksa (`yetenek | setVehicleTIPars=false`) bu bölüm atlanır.

## 0.10.0 HIZLI TEST: giysi serin, yüz sıcak (otomatik)

"Giysi termal malzemesi" varsayılan AÇIK. Termale gir (Zeus'ta Shift+Ctrl+T), 20-50 m'deki bir askere bak:
1. Giysi yüzden koyu mu? (Ayarı kapat / aç karşılaştır: Eklenti Ayarları > Giysi ısısı.)
2. Termalden çık: asker normal görüşte ÖZGÜN görünümüne döndü mü? (Dönmüyorsa hemen bildir; özgün malzeme geri yazımı
   doğrulanmadı.)
3. Asker 2-3 dk koşsun: giysi ısınıyor mu? Öldürülen asker dakikalar içinde sönüyor mu?
4. `RTI_core_debug = true;` iken RPT'deki `[RTI][MAT]` satırları: üniforma seçimleri ve özgün malzemeler.
Giysi hiç değişmiyorsa önce `["hot", 20] call RTI_fnc_tiMatTest;` sonucunu gönder (malzeme yolu termalde çalışıyor mu).

## 0.9.0 DENEY: giysi serin, yüz sıcak (malzeme değişimi)

Amaç: askerin giysi malzemesini yalnızca termaldeyken kendi termal malzememizle değiştirmek (setObjectMaterial).
Kafa / yüz ayrı model olduğu için değişmez -> giysi kararıp yüz parlak kalırsa "Thermals Enhanced" görünümü yapılabilir.

Termalde bir askere bak (imleç askerde), konsol (Local Exec):
```sqf
["hot", 20] call RTI_fnc_tiMatTest;    // KONTROL: giysi bembeyaz olmalı
["cool", 20] call RTI_fnc_tiMatTest;   // giysi koyulaşmalı, yüz parlak kalmalı
["warm", 20] call RTI_fnc_tiMatTest;   // ara
```
20 sn sonra malzemeler kendiliğinden geri alınır. Gönder: her üçünde ne gördün (ekran görüntüsü en iyisi) ve RPT'deki
`[RTI][MAT]` satırı (seçim adları, özgün malzemeler). Normal görüşte asker tuhaf görünebilir; bu test için önemsiz.
Aynısını bir tanka da dene (imleç tankta): gövde parçaları ayrı ayrı değişiyor mu?

## 0.8.0 HIZLI TEST (araç Zeus/nişangah tutarlılığı, insan ısısı)

1. **Araç:** motoru hiç çalışmamış, hiç hareket etmemiş tank. Termal nişangahtan ve Zeus termalinden bak: ikisi AYNI olmalı
   (hafif ılık ya da soğuk, parlak değil). Hâlâ parlıyorsa: Ortam > "Güneş yüklemesi (araç)" sürgüsünü 0'a çek, fark var mı?
2. **Zeus kamerası:** Shift+Ctrl+T'ye basmadan Zeus'ta "N" termal aç, `call RTI_fnc_diag;` -> "termal aktif (inThermal)" true mu?
   (true ise Zeus kamerası kendiliğinden algılanıyor; false ise Zeus'ta lekeler için Shift+Ctrl+T gerekir.)
3. **İnsan:** bir askere termalden bak, `call RTI_fnc_diag;` -> "insan TI parametreleri" ve "insan modeli" satırlarını gönder.
   - Isı halesi: Eklenti Ayarları > Termal motor > "Isı halesi": Kapalı / Yarım / Tam arasında geçiş yap. Askerin etrafındaki
     yayılmış parlama değişiyor mu?
   - Efor: asker 2-3 dk koşsun (ya da sen koş, başkası baksın): ısınıyor mu? Dinlenince yavaşça sönüyor mu?
   - Ölü: öldürülen asker dakikalar içinde sönükleşiyor mu? (Hızlı görmek için "Ölü soğuma yarı-ömrü" = 5.)

## 0.7.0 HIZLI TEST (gerçek veri kalibrasyonu, namlu, araç)

Zeus'taysan ÖNCE **Shift+Ctrl+T** (Zeus'un "N" termali oyuncunun görüş modunu değiştirmez; bu tuş olmadan
araç ısı modeli, namlu parçacıkları ve otomatik kalibrasyon devreye GİRMEZ).

1. **Parçacık termalde sıcak mı (karar verici):** termalde `call RTI_fnc_testHeatSpot;`
   Önde iki nokta çıkar: SOL = emissive yok, SAĞ = emissive var. Hangisi parlak? (sol / sağ / ikisi / hiçbiri)
2. **Sabah kalibrasyonu:** `setDate [2035, 6, 24, 7, 30];` termale bak. `call RTI_fnc_diag;` -> "gunes (gercek veri)" satırı
   (fazlalık ~0.6 beklenir). Ağaç/kaya önceki sürüme göre koyulaştı mı, asker beyaz mı? Saat 15:00'te fark olmamalı.
   Ayar: Eklenti Ayarları > Termal motor > "Sabah kırpma şiddeti".
3. **Araç gövdesi:** motoru çalışan tank artık tamamen beyaz olmamalı; motor/egzoz bölgesi parlak, gövde hafif ılık.
   Ayar: Araç ısı modeli > "Gövde payı" (1 = eski davranış).
4. **Namlu:** termalde ateş et: ekran kısa parlaması + namlunun önünde kısa sıcak bulut (1. testte parçacık görünüyorsa).

## 5b. Araç sıcak noktaları (motor / egzoz / namlu lekesi)

**Önce normal görüşte noktalar doğru yerde mi:** bir tank veya zırhlıya 10-30 m yaklaş, imleçle araca bak:

```sqf
[true] call RTI_fnc_spotDebug;
```

Araç üstünde turuncu (motor/egzoz) ve kırmızı (namlu) işaretçiler ve "motor", "egzoz", "namlu ucu", "kama" etiketleri
çıkmalı. Taret döndüğünde namlu işaretçileri onu izlemeli.
- Motor işaretçisi gövdenin **içinde** ya da **havada** ise Addon Options → Araç sıcak noktaları → "Motor lekesi yükseltme"yi ayarla.
- Hiç işaretçi yoksa RPT'de `[RTI][SPOT] <sınıf>: 0 nokta` satırı var mı bak (HitEngine seçimi boş olabilir). **O satırları gönder.**
- Kapatmak: `[false] call RTI_fnc_spotDebug;`

**Sonra termalde:** motoru aç, birkaç saniye bekle, termal optikten araca bak.
- Motor/egzoz üzerinde kenarı yumuşak bir parlak leke görünmeli; motoru kapatınca yavaşça sönmeli
  (hızlı görmek için "Soğuma süresi çarpanı" = 0.1).
- Tank topuyla ateş edince namlu ucunda leke belirmeli, birkaç dakikada sönmeli.
- Normal görüşe dönünce lekeler **görünmemeli** (termalden çıkınca silinir).
- Leke hiç görünmüyorsa §4 testi (`testHeatSpot`) de görünmüyordur: parçacıklar TI'de çizilmiyor demektir; bana söyle.

**Gönder:** ekran görüntüsü (termalde), kullandığın araç sınıfı, `[RTI][SPOT]` RPT satırı.

## 5b2. İnsan vücut ısısı çarpanı testi (karar verici, 1 dakika)

Sorulan: `setVehicleTIPars` bir **askerde** de ısıyı sürüyor mu? (BI wiki yalnızca "piyade silahlarında çalışmaz" diyor.)
Bir düşman/YZ askerine ya da kendine ~30-50 m mesafeden **termal optikten** bakarken debug konsolunda (Local Exec):

```sqf
getVehicleTIPars cursorObject;                  // imleç askerdeyken; sonuç satırına bak
cursorObject setVehicleTIPars [1, 0, 0.3];      // askerin termal parlaklığı değişti mi?
cursorObject setVehicleTIPars [1, 1, 1];        // geri al / tam sıcak
cursorObject setVehicleTIPars [0, 0, 0];        // tamamen soğuk
```

**Gönder:** `getVehicleTIPars` sonucu ve hangi komutun askerin görüntüsünü değiştirdiği (hiçbiri / hepsi / yalnızca 3. değer).
Değiştiriyorsa vücut ısısı modülü (taban parlaklık çarpanı, koşma/yatma/yaralanma/hava ile dinamik metabolizma) yazılır.
Değiştirmiyorsa insan tarafında yalnızca doku yolu kalır.

## 5c. Üniforma modeli sayımı (anatomik ısı için ölçüm)

RHS ve CUP yüklüyken debug konsolunda:

```sqf
call RTI_fnc_exportUniforms;
```

Sohbette "Uniforma raporu panoya kopyalandi" çıkar; **panodakini (Ctrl+V) bana yapıştır**. İlk satır özettir:
kaç üniforma, kaç **farklı karakter modeli** (RHS / CUP / diğer ayrı). Anatomik ısı işinin boyutunu bu sayı belirler.
Tam liste RPT'de `[RTI][UNI]` satırlarıdır.

## 6. Genel sağlık

- RPT'de `[RTI]` ile başlayan **hata** satırı (`Error in expression`, `Undefined variable`) olmamalı. Varsa gönder.
- Termal kapalıyken FPS etkisi sıfıra yakın olmalı (araç döngüleri 3 sn'de bir hafif çalışır).

## 7. Dedicated sunucu + 2 istemci (başkalarının flaşı)

1. Yerel dedicated aç, iki istemci bağlan (A, B). Mod her üçünde yüklü.
2. B termal optikten A'ya bakar; A (≥100 m) ateş eder. Beklenen: B'de A'nın namlu ucunda kısa parlama.
3. Ayarlar sunucu tarafında "Namlu flaşı → Başkalarının flaşı" ile kapatılabilmeli.
4. Hiçbir oyuncu termalde değilken ağda `RTI_flash` olayı **gitmemeli** (ayrıntılı günlük açıkken `[RTI][FLASH]` satırı çıkmamalı).
5. YZ atışı: sunucuda YZ'ye ateş ettir; B'de aynı parlama.
