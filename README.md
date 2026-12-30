<p align="center">
  <img src="./assets/banner-2.12.svg" alt="TrollApps 2.12" width="100%">
</p>

<h1 align="center">TrollApps • Türkçe Fork (2.12)</h1>
<h6 align="center">TrollStore için modern uygulama mağazası — tam Türkçe, mavi-yeşil tema ve ikon, iOS 27 / Encore Lite uyumu</h6>

<p align="center">
  <a href="https://github.com/ptmy53/TrollApps/releases/latest"><b>⬇️ En son sürümü indir (TrollApps-2.12.ipa)</b></a><br>
  <sub>Resmî olmayan kişisel derleme · GPL-3.0 · ayrıntılar aşağıda</sub>
</p>

## 🇹🇷 Türkçe

### Bu sürümde (2.12)
- **"Appstore Güncellemeler" bölümü tamamen kaldırıldı.** Güncellemeler sekmesi yalnızca TrollStore uygulama güncellemelerini gösterir; "Uygulamalar → App Store Uygulamaları" tüm uygulamaları listeler.
- **Gözat sıralaması:** önce **harf sırası**, aynı isimli uygulamalarda **en yüksek sürüm numarası üstte** (örn. `aichatbot 6.1.3`, `5.4.0`'ın üstünde). Arama sonuçları da aynı sırayı korur.
- **Mavi-yeşil uygulama ikonu** tüm boyutlarda yenilendi; iOS önbelleği yüzünden ikon hemen değişmezse uygulamayı TrollStore'dan kaldırıp yeniden kurun veya respring yapın.
- **Modern arayüz:** mavi-yeşil gradyan başlık kartı, yuvarlak kartlar, hap düğmeler ve rozetler.
- **Güncellemeler:** aynı isimli uygulama tek satır sayılır; satırda uygulama adının altında **kaynak (repo) adı** yazar.
- **Tam Türkçe arayüz** (varsayılan dil Türkçe), eksiksiz çeviri.

### Öne çıkan özellikler
- **Güncellemeler sekmesi** açılışta gelir; yalnızca TrollStore uygulama güncellemelerini listeler, aynı isimli uygulamayı tek kez sayar.
- **Uygulamalar sekmesi:** TrollStore ve App Store'dan yüklü tüm kullanıcı uygulamaları; App Store sürümü arka planda kontrol edilir, eşit sürümlerde GÜNCELLE aktif olmaz.
- **Kaynaklar:** toplu kaynak ekleme (çoklu URL yapıştırma + "N kaynak eklenecek" onayı), metin olarak içe/dışa aktarma, kaydırarak silme yok, gizleme tüm listelerde etkili.
- **Ayarlar → "iOS Sürüm Kısıtlamasını Yok Say (Encore Lite)":** repo min/max iOS sınırları ve IPA `MinimumOSVersion` kontrolü kapatılır; iOS 27 uygulamaları iOS 16'ya kurulabilir.
- **Performans:** arka plan yükleme, eşzamanlı kaynak indirme, kararlı kimlikler, tek yerde güncelleme hesabı, görsel küçültme ve önbellek sınırları.

### Ekran Görüntüleri
<p align="center">
  <img width="260" src="./assets/screenshot-updates.svg" alt="Güncellemeler">
  <img width="260" src="./assets/screenshot-browse.svg" alt="Gözat">
  <img width="260" src="./assets/screenshot-sources.svg" alt="Kaynaklar">
</p>

<p align="center">
  <sub>Eski sürümlerden ekran görüntüleri:</sub><br>
  <img width="180" src="./assets/Screenshot-1.png">
  <img width="180" src="./assets/Screenshot-2.png">
  <img width="180" src="./assets/Screenshot-3.png">
</p>

### Kurulum
1. [En son sürümü](https://github.com/ptmy53/TrollApps/releases/latest) indirin (`TrollApps-2.12.ipa`).
2. TrollStore → **+ → Install IPA** ile seçin.
3. TrollApps'i yeniden başlatın. Bundle ID aynıdır (`org.resonance.store`); kaynaklarınız ve ayarlarınız korunur.

### Değişiklikler
Tüm sürüm notları: [CHANGELOG.md](./CHANGELOG.md)

### Geliştiriciler ve Çevirmenler
- **Geliştiriciler:** Cleover, BonnieDev, **ptmy53**
- **Çevirmenler:** ting0441 (🇨🇳), olivertzeng (🇹🇼), vale_epr (🇩🇪), ferdy_sambo (🇮🇩), cartisburger (🇦🇪), realbonnie39 (🇳🇴), **ptmy53 (🇹🇷 Türkçe)**

---

## 🇬🇧 English

### In this release (2.12)
- **"Appstore Updates" section removed completely.** The Updates tab only shows TrollStore app updates; the Apps tab lists all App Store apps.
- **Browse sorting:** alphabetical first, then **highest version number first** within the same name (`aichatbot 6.1.3` above `5.4.0`); search keeps the same order.
- **Blue-green app icon** recolored in all sizes; if iOS shows the old cached icon, reinstall the app or respring.
- **Modern UI:** blue-green gradient header, rounded cards, pill buttons and badges.
- **Updates:** same-named app counted once; the source repo name appears under the app name.
- **Complete Turkish interface** (default language Turkish).

### Highlights
- **Updates tab** opens at launch and lists only TrollStore app updates, counting each app once.
- **Apps tab:** all user-installed apps (TrollStore + App Store); App Store versions checked in background; UPDATE stays inactive for equal versions.
- **Sources:** bulk import with confirmation, plain-text import/export, no swipe-to-delete, hiding applied across all lists.
- **Settings → "Ignore iOS Version Restrictions (Encore Lite)":** bypasses repo min/max iOS bounds and the IPA `MinimumOSVersion` check so iOS 27 apps can be installed on iOS 16.
- **Performance:** background loading, concurrent repo fetching, stable IDs, single-pass update computation, image downsampling and cache limits.

### Screenshots
<p align="center">
  <img width="260" src="./assets/screenshot-updates.svg" alt="Updates">
  <img width="260" src="./assets/screenshot-browse.svg" alt="Browse">
  <img width="260" src="./assets/screenshot-sources.svg" alt="Sources">
</p>

### Install
1. Download the [latest release](https://github.com/ptmy53/TrollApps/releases/latest) (`TrollApps-2.12.ipa`).
2. TrollStore → **+ → Install IPA**.
3. Restart TrollApps. Bundle ID is unchanged (`org.resonance.store`).

### Changelog
See [CHANGELOG.md](./CHANGELOG.md).

### Build
Run **Actions → Build TrollApps IPA (Updates section) → Run workflow**; the versioned IPA (`TrollApps-<version>.ipa`) is published under Releases.

### Credits
- Original project: [TheResonanceTeam/TrollApps](https://github.com/TheResonanceTeam/TrollApps) (GPL-3.0).
- This fork: [ptmy53](https://github.com/ptmy53).
