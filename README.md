# RTI - Gerçekçi Termal (1.1.3)

Arma 3 için küçük bir termal eklentisi. Oyunun kendi termal görüntüsü yakın mesafede zaten çok iyi; bu mod onu
değiştirmeye çalışmaz. Yalnızca oyunda **çalıştığı doğrulanan** küçük dokunuşları ekler:

- **Kendi namlu alevim:** termaldeyken ateş edince sensör bir kare doyar. Görüntünün üstünden ya da altından
  rastgele bir bant beyaza taşar ve hemen kaybolur.
- **Geri tepme bulanıklığı:** atışta çok kısa, dikey ağırlıklı bulanıklık.
- **Termal nişangah dokusu:** gürültü, bulanıklık, kenar yumuşatma, kontrast, pastel ve dinamik odak; yalnızca nişangahın
  içindeyken. Genel + 3 profil (araç, silah, optik ya da dürbün sınıf adıyla).
- **Nişan göstergesi:** retikülün altında hedefe göre renk değiştiren minicik nokta.
- **İşleme çözünürlüğü:** isteğe bağlı 2K / 4K (MaxResolution).
- **Termalde çimen ayrıntısı:** termale girince arazi ızgarası ayarlanır, çıkınca geri yüklenir.

Gerektirir: **CBA_A3**. RHS / CUP / ACE bağımlılığı yok, hepsiyle çalışır.

## Kurulum (Mikero pboProject)

| Ne | Değer |
|----|-------|
| P: klasörü | `P:\z\rti\addons\main` (depodaki `addons\main` içeriği) |
| PBO ön eki | `z\rti\addons\main` (`$PBOPREFIX$` dosyasında) |
| Çıktı | `@RTI\addons\rti_main.pbo` + depo kökündeki `mod.cpp` |

HEMTT ile: depo kökünde `hemtt build` → `.hemttout/build`.

Sürüm değiştirirken eski PBO'yu sil, oyunu kapatıp aç. Yüklü sürümü görmek için debug konsolunda
`call RTI_fnc_diag;` (ilk satır sürümü yazar).

## Ayarlar (Eklenti Ayarları > RTI - Gerçekçi Termal)

**Namlu alevi**
| Ayar | Varsayılan | Not |
|------|-----------|-----|
| Biçim | Bant | *Bant:* ekran öğesi, nişangahın **üstünde** çizilir. *Tüm görüntü:* görüntünün parlaklığını bir kare çarpar, siyah nişangah maskesi siyah kalır (nişangahın **altında**). *İkisi birlikte.* |
| Bant kaplaması | 1 | 1 = ekranın ~%35–75'i, 2 = tüm ekran |
| Süre (kare) | 1 | Yüksek FPS'te görmekte zorlanırsan 2–3 |
| Şiddet çarpanı | 1 | Kalibre ve susturucu zaten hesaba katılır |
| Geri tepme bulanıklığı | 2.2 | 0–3. Termalde ekranı karartırsa 0 |
| Yumuşak parlama (arkadan) | 1 | Bandın arkasında tüm görüntü aydınlanıp yumuşakça söner. 0 = kapalı |
| Yumuşak parlama: sönme süresi | 0.3 sn | Uzun = daha yumuşak |

**Termal görüntü (genel)**
| Ayar | Varsayılan | Not |
|------|-----------|-----|
| İnce doku (deneysel) | Kapalı | Motorun kendi termal yumuşatmasını (Blur) kapatır |
| İşleme çözünürlüğü | 4K | 2K / 4K; testte görünür fark çıkmadı |
| Termalde çimen ayrıntısı | 50 (çimen yok) | 3.125 = en yoğun çimen |
| Termalden çıkınca arazi ızgarası (yedek) | 12.5 | Oyun mevcut değeri okutamazsa kullanılır |
| A3TI yüklüyken de uygula | Kapalı | A3TI yüklüyse doku, çözünürlük ve ince doku uygulanmaz |

**Doku: Genel + Profil 1 / 2 / 3 (her biri ayrı ayarlanır)**

Profiller yalnız araç için değil: sınıf adı listesine araç (üst sınıflar dahil, ör. `Tank`, `Wheeled_APC_F`),
silah, optik ya da dürbün yazılabilir (ör. `rhsusf_acc_anpas13gv1`, `optic_Nightstalker`, `B_MBT_01_cannon_F`).
Sıra: Profil 1 > Profil 2 > Profil 3 > (Profil 3 "Tüm hava araçları") > Genel.

| Ne | Ne için | Varsayılan |
|----|---------|-----------|
| Genel | Hiçbir profile düşmeyen her şey. Kapatırsan bunlarda efekt yok | gürültü 1, tane 2.2, bulanıklık 0.6, kenar 0.6, kontrast 1, pastel 0.5, odak 0.5 |
| Profil 1 | Listesindeki sınıflar | Genel gibi, odak 0.7 |
| Profil 2 | Listesindeki sınıflar | Genel gibi, odak 0.7 |
| Profil 3 | Listesindeki sınıflar + "Tüm hava araçları" (varsayılan açık) | gürültü 0.6, tane 2, bulanıklık 0.4, kenar 0.4, kontrast 0.8, pastel 0.3, odak 0.6 |

Her birinde: aktif, sınıf adları (profiller), sensör gürültüsü, gürültü tanesi, bulanıklık, kenar yumuşatma (dört
kenar), kontrast, pastel, **dinamik odak** (nişan alınan mesafe değişince görüntü bir an bulanıklaşır, odak
yetişince netleşir).

**Nişan göstergesi**
| Ayar | Varsayılan | Not |
|------|-----------|-----|
| Nişan göstergesi | Hedef (kırmızı / yeşil) | Retikülün altında minicik nokta: canlı / araç üstündeyken yeşil. "Kontrast": hedefe göre ters renk (siyah / beyaz) |
| Nokta boyu | 4 piksel | |
| Nokta konumu | 0.06 | Merkezden aşağı; 0 = tam merkez |

Optiklerin retikülü modelin parçası; rengi script ile değiştirilemiyor. Gösterge bu yüzden ayrı bir nokta.

**Genel:** termal palet, PiP optik istisnası, ayrıntılı günlük.

**Termal palet (varsayılan Otomatik):** namlu alevi paletin sıcak rengiyle çizilir: beyaz sıcakta beyaz, siyah
sıcakta siyah, yeşil / kırmızı palette o rengin açığı. Oyunun bildirdiği FLIR indeksi bir palet numarası değil,
optiğin `thermalMode[]` listesindeki sıradır; mod bu listeyi optiğin (yaya: optik eklentisi ya da silah; araç:
koltuğun tareti) yapılandırmasından okur. Okuma yanlışsa "Hep beyaz sıcak" / "Hep siyah sıcak" seç.

**Zeus:** Zeus kamerasında N ile açılan termal oyuncunun görüş modunu değiştirmez. Termali **Shift + Ctrl + T** ile
aktif say (CBA > Tuş Atamaları'ndan değiştirilebilir).

## Sınırlar (denendi, olmadı)

- **Uzaktaki ayrıntı** (asker, araç bölgeleri): oyunun uzak modelleri (LOD) ve dokuları belirliyor. Script ile
  değiştirilemiyor; MaxResolution 4096 da fark yaratmadı.
- **Araç ısısı (setVehicleTIPars):** değer 0.1'de araç tamamen beyaz oluyor, ama oyun kendi değerini sürekli geri
  yazıyor. Dışarıdan zorlamak kaba kaldığı için kaldırıldı; aracın kendi termal haritası kullanılıyor.
- **İnsan vücudu / giysi malzemesi:** görünür bir etkisi olmadı; oyunun kendi dokusu yakında zaten ayrıntılı.
- **Post-process bulanıklık (DynamicBlur):** 0.4 değerinde termal ekranı karartmıştı. 1.0.3'te yalnızca çok küçük
  değerle (en çok 0.6) ve nişangahın içinde kullanılıyor.
- **Kontrast (ColorCorrections):** 1.0.2'de nişangahtan çıkınca da sürüyordu (görüş modu nişangah dışında da
  termal kalıyor). 1.0.7'de yalnızca nişangahın içinde, orta gri sabit tutularak geri geldi.
- **Başkalarının namlu alevi (parçacık):** termalde göründüğü doğrulanamadı. Kaldırıldı.
- **Bant nişangahın altında:** ekran öğeleri her zaman 3B sahnenin ve optik modelinin üstünde çizilir. Maskenin
  altında kalan seçenek "Tüm görüntü" biçimidir (bant şekli yok, bütün görüntü parlar).
- **Motorun çıkış seviyeleri (OutputRangeStart / Width):** genişlik 0–1 arasında olmak zorunda ve otomatik histogram
  açıkken görünür etkisi olmadı (1.0.1).
- **Çimen mesafesi:** en uzak çizim mesafesi haritanın kendi ayarıdır (`clutterDist`); script yalnızca yoğunluğu ve
  arazi ayrıntısını (arazi ızgarası) değiştirebilir.

## Dosyalar

```
addons/main/
  config.cpp, XEH_preInit.sqf, XEH_postInit.sqf
  core/     yetenek tespiti, palet kutbu, Zeus zorlaması, PiP istisnası, teşhis
  flash/    kendi namlu alevim (bant / tüm görüntü), geri tepme bulanıklığı
  tiparam/  genel + 3 profil doku efektleri, dinamik odak, nişan göstergesi, MaxResolution, termalde çimen
```

## Test

1. Termal nişangahla ateş et: üstten ya da alttan büyük bir bant bir kare görünmeli. Biçimi "Tüm görüntü" yap:
   bant yerine görüntü bir kare parlamalı, siyah nişangah kenarı siyah kalmalı.
2. Nişangahtayken F ile ateş modunu değiştir, şarjör değiştir, Esc menüsünü açıp kapat: gürültü / bulanıklık
   kaybolmamalı.
   Geri tepme bulanıklığı: atışta görüntü dikey bir an çekilmeli. Ekran kararıyorsa ayarı 0 yap ve bildir.
3. Termal nişangaha gir: görüntü tanecikli ve hafif yumuşak olmalı, kararmamalı. Nişangahtan çıkınca efekt hemen
   kaybolmalı. Kararma olursa "Bulanıklık" ayarını 0 yap ve `call RTI_fnc_diag;` raporunu gönder.
4. Termalde çimen ayrıntısı = 3.125: termale girince çimen yoğunlaşmalı, çıkınca eski hâline dönmeli.
5. Nişan göstergesi: bir askere nişan al, nokta yeşile dönmeli; zemine al, kırmızı olmalı.
6. Dinamik odak: yakın bir daldan uzak tarlaya çevir, görüntü bir an bulanıklaşıp netleşmeli.
7. Bir optiğin ya da aracın sınıf adını Profil 1'e yaz: o profilin ayarları uygulanmalı (`call RTI_fnc_diag;` "profil"
   satırında 2).
8. Paleti siyah sıcağa çevir (optikte termal modunu değiştir) ve ateş et: alev siyah olmalı. Beyaz sıcakta beyaz.
9. Sorun olursa `call RTI_fnc_diag;` çalıştır, panoya kopyalanan raporu gönder.
