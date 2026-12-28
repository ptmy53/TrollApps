# TrollApps 2.11

## 🇹🇷 Türkçe

### 2.11'de düzeltmeler

- **Güncellemelerde aynı isimli uygulama tek satır.** Aynı uygulamanın farklı
  repolardaki/sürümlerdeki kopyaları artık tek kayıt olarak sayılır ve gösterilir
  (en yüksek sürüm seçilir). Üstteki sayaç da tekil uygulama sayısını gösterir.
- **Appstore Güncellemeler bölümü artık dolu.** App Store'dan yüklü bir
  uygulamanın **App Store sürümü** veya **repodaki sürümü** cihazdaki kurulu
  sürümden yeniyse Güncellemeler sekmesindeki "Appstore Güncellemeler"
  bölümünde listelenir; "Uygulamalar" sekmesindeki "App Store Uygulamaları"
  bölümünden çıkarılır. Repoda yeni sürüm varsa GÜNCELLE düğmesi repodan
  günceller, yalnızca App Store'da yeni sürüm varsa App Store sayfasını açar.
- **Eşit sürümlerde GÜNCELLE aktif olmuyor.** Sürüm karşılaştırması düzeltildi
  (`2.11` = `2.11`, `1.0` = `1.0.0`); App Store sürümü ile kurulu TrollStore
  sürümü aynıysa GÜNCELLE düğmesi görünmez/pasif kalır.
- **Uygulama ikonu mavi-yeşil** (turkuaz-mavi gradyan) olarak yenilendi.
- IPA: `TrollApps-2.11.ipa`, ekran adı "TrollApps 2.11".

### Kurulum
1. `TrollApps-2.11.ipa` dosyasını indirin.
2. TrollStore → **+/Install IPA** ile seçin.
3. TrollApps'i yeniden başlatın.

## 🇬🇧 English

### Fixes in 2.11

- **One row per app name in Updates.** Duplicate copies of the same app (across
  repos/versions) are counted and shown once (highest version kept); the header
  counter now reflects unique apps.
- **Appstore Updates section now populated.** An installed App Store app whose
  **App Store version** or **repo version** is newer than the installed build is
  listed under "Appstore Updates" in the Updates tab and removed from the
  "App Store Apps" section in the Apps tab. Repo updates use the UPDATE button
  (repo install); App Store-only updates open the App Store page.
- **No UPDATE button for equal versions.** Version comparison fixed
  (`2.11` = `2.11`, `1.0` = `1.0.0`); when the App Store version equals the
  installed TrollStore version, UPDATE stays inactive.
- **App icon recolored** to a blue-green (teal-blue) gradient.
- IPA: `TrollApps-2.11.ipa`, display name "TrollApps 2.11".

### Install
1. Download `TrollApps-2.11.ipa`.
2. Open TrollStore → **+/Install IPA** and pick the file.
3. Restart TrollApps.
