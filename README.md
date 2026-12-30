<div align="center">

<img src="./assets/banner.svg" alt="TrollApps" width="100%">

# TrollApps · Türkçe Fork

**TrollStore için modern uygulama mağazası — tam Türkçe arayüz, mavi-yeşil tema, iOS 27 / Encore Lite uyumu.**  
**A modern app store for TrollStore — full Turkish interface, blue-green theme, iOS 27 / Encore Lite compatibility.**

<img src="https://img.shields.io/github/stars/ptmy53/TrollApps?style=flat&label=stars&labelColor=555555&color=dfb317&logo=github&logoColor=white" alt="stars">
<img src="https://img.shields.io/github/downloads/ptmy53/TrollApps/total?style=flat&label=downloads&labelColor=555555&color=4c1" alt="downloads">
<img src="https://img.shields.io/github/v/release/ptmy53/TrollApps?style=flat&label=latest&labelColor=555555&color=007ec6" alt="latest release">
<img src="https://img.shields.io/github/forks/ptmy53/TrollApps?style=flat&label=forks&labelColor=555555&color=007ec6&logo=github&logoColor=white" alt="forks">
<img src="https://img.shields.io/badge/licence-GPL--3.0-007ec6?style=flat&labelColor=555555" alt="licence GPL-3.0">
<img src="https://img.shields.io/badge/platform-iOS%20%C2%B7%20TrollStore-2eb851?style=flat&labelColor=555555" alt="platform iOS · TrollStore">

<img src="https://img.shields.io/badge/made%20by-ptmy53-ff69b4?style=flat&labelColor=555555" alt="made by ptmy53">
<a href="https://github.com/ptmy53"><img src="https://img.shields.io/github/followers/ptmy53?label=Follow%20@ptmy53&style=social" alt="Follow @ptmy53 on GitHub"></a>

<br>

<a href="https://github.com/ptmy53/TrollApps/releases/latest"><b>⬇️ En son sürümü indir / Download the latest release</b></a><br>
<sub>Resmî olmayan kişisel derleme · Unofficial personal build · GPL-3.0</sub>

</div>

---

## 🇹🇷 Türkçe

### TrollApps nedir?

TrollApps, TrollStore ile imzasız IPA kurulumu yapan cihazlar için modern bir uygulama mağazasıdır. Birden fazla depoyu (repo) tek yerden yönetir; yüklü uygulamalarınızın güncellemelerini tek dokunuşla denetler ve TrollStore uygulamalarını paket kaynaklarından günceller, App Store uygulamaları için ise güncelleme durumunu gösterir.

Bu depo, [TheResonanceTeam/TrollApps](https://github.com/TheResonanceTeam/TrollApps) projesinin **ptmy53 tarafından hazırlanan Türkçe çatalıdır (fork)**. Orijinal uygulamanın tüm işlevlerini korur; üzerine tam Türkçe arayüz, mavi-yeşil tema/ikon ve iOS 27 uygulamalarını daha eski iOS sürümlerine kurabilmeyi sağlayan **Encore Lite** desteğini ekler.

### Özellikler

- **Tam Türkçe arayüz:** Menüler, sekmeler, düğmeler, uyarılar ve mağaza metinleri dahil eksiksiz Türkçe çeviri. Varsayılan dil Türkçedir; diğer diller de kullanılabilir.
- **Güncellemeler sekmesi:** Açılışta gelir. Yalnızca **TrollStore uygulama güncellemelerini** listeler; aynı isimli uygulamayı tek kez sayar ve satırda uygulama adının altında kaynak (repo) adını gösterir.
- **Uygulamalar sekmesi:** TrollStore ve App Store'dan yüklü tüm kullanıcı uygulamalarını listeler. App Store sürümü arka planda denetlenir; eşit sürümlerde **GÜNCELLE** etkin olmaz.
- **Kaynak yönetimi:** Toplu kaynak ekleme (çoklu URL yapıştırma + "N kaynak eklenecek" onayı), metin olarak içe/dışa aktarma, gizleme ve tüm listelerde tutarlı filtreleme.
- **Gelişmiş sıralama:** Gözat listesi önce harf sırasına göre sıralanır; aynı isimli uygulamalarda en yüksek sürüm üstte görünür. Arama sonuçları da aynı sırayı korur.
- **iOS Sürüm Kısıtlamasını Yok Say (Encore Lite):** Ayarlar'dan açıldığında depo min/max iOS sınırları ve IPA `MinimumOSVersion` kontrolü atlanır; iOS 27 için yayınlanan uygulamalar iOS 16 cihazlarda çalıştırılabilir.
- **Modern görünüm:** Mavi-yeşil gradyan başlık kartı, yuvarlak kartlar, hap düğmeler, rozetler ve mavi-yeşil uygulama ikonu.
- **Performans:** Arka plan yükleme, eşzamanlı kaynak indirme, kararlı kimlikler, tek yerde güncelleme hesabı, görsel küçültme ve önbellek sınırları.

### Ekran görüntüleri

<p align="center">
  <img width="260" src="./assets/Screenshot-1.png" alt="Güncellemeler">
  <img width="260" src="./assets/Screenshot-3.png" alt="Gözat">
  <img width="260" src="./assets/Screenshot-2.png" alt="Kaynaklar">
</p>

### Kurulum

1. [En son sürümü](https://github.com/ptmy53/TrollApps/releases/latest) indirin (`TrollApps-<sürüm>.ipa`).
2. TrollStore'u açın → **+ → Install IPA** ile indirilen dosyayı seçin.
3. TrollApps'i yeniden başlatın. Paket kimliği (`org.resonance.store`) aynıdır; mevcut kaynaklarınız ve ayarlarınız korunur.
4. İkon güncellenmediyse iOS ikon önbelleği devrede olabilir: uygulamayı TrollStore'dan kaldırıp yeniden kurun veya cihazı yeniden başlatın.

### Sürüm notları

Her sürümde eklenen özellikler ve düzeltmeler **[Releases](https://github.com/ptmy53/TrollApps/releases)** sayfasında yer alır. Eski sürümlerin arşivi için [CHANGELOG.md](./CHANGELOG.md) dosyasına bakabilirsiniz.

### Derleme (GitHub Actions)

**Actions → Build TrollApps IPA (Updates section) → Run workflow** yolunu izleyin. Sürümlü IPA (`TrollApps-<sürüm>.ipa`) otomatik olarak Releases altında yayınlanır.

### Ekip ve teşekkürler

- **Orijinal proje:** [TheResonanceTeam/TrollApps](https://github.com/TheResonanceTeam/TrollApps) (GPL-3.0)
- **Geliştiriciler:** Cleover, BonnieDev, **ptmy53**
- **Çevirmenler:** ting0441 (🇨🇳), olivertzeng (🇹🇼), vale_epr (🇩🇪), ferdy_sambo (🇮🇩), cartisburger (🇦🇪), realbonnie39 (🇳🇴), **ptmy53 (🇹🇷 Türkçe)**
- **Bu çatal:** [ptmy53](https://github.com/ptmy53)

### Lisans

GPL-3.0 — ayrıntılar için [LICENSE](./LICENSE) dosyasına bakın.

---

## 🇬🇧 English

### What is TrollApps?

TrollApps is a modern app store for devices that install unsigned IPAs with TrollStore. It manages multiple repositories from one place, checks updates for your installed apps in a single tap, updates TrollStore apps from their package sources and shows update status for App Store apps.

This repository is the **Turkish fork maintained by ptmy53** of [TheResonanceTeam/TrollApps](https://github.com/TheResonanceTeam/TrollApps). It keeps every feature of the original app and adds a complete Turkish interface, a blue-green theme/icon and **Encore Lite** support that lets iOS 27 apps run on older iOS versions.

### Features

- **Complete Turkish interface:** Full Turkish translation for menus, tabs, buttons, alerts and store text. Turkish is the default language; other languages remain available.
- **Updates tab:** Opens at launch. Lists **TrollStore app updates only**, counts each app with the same name once and shows the source repository name under the app name.
- **Apps tab:** Lists all user-installed apps from TrollStore and the App Store. App Store versions are checked in the background; **UPDATE** stays inactive for equal versions.
- **Source management:** Bulk source import (paste multiple URLs + "N sources will be added" confirmation), plain-text import/export, hiding and consistent filtering across all lists.
- **Improved sorting:** The Browse list is sorted alphabetically first; for apps with the same name the highest version appears on top. Search results keep the same order.
- **Ignore iOS Version Restrictions (Encore Lite):** When enabled in Settings, repository min/max iOS bounds and the IPA `MinimumOSVersion` check are bypassed, so apps released for iOS 27 can run on iOS 16 devices.
- **Modern look:** Blue-green gradient header card, rounded cards, pill buttons, badges and a blue-green app icon.
- **Performance:** Background loading, concurrent repository fetching, stable IDs, single-pass update calculation, image downsampling and cache limits.

### Screenshots

<p align="center">
  <img width="260" src="./assets/Screenshot-1.png" alt="Updates">
  <img width="260" src="./assets/Screenshot-3.png" alt="Browse">
  <img width="260" src="./assets/Screenshot-2.png" alt="Sources">
</p>

### Install

1. Download the [latest release](https://github.com/ptmy53/TrollApps/releases/latest) (`TrollApps-<version>.ipa`).
2. Open TrollStore → **+ → Install IPA** and pick the downloaded file.
3. Restart TrollApps. The bundle ID (`org.resonance.store`) is unchanged, so your sources and settings are preserved.
4. If the icon has not updated, iOS icon caching may be active: remove and reinstall the app from TrollStore, or reboot the device.

### Release notes

Features and fixes added in each version are published on the **[Releases](https://github.com/ptmy53/TrollApps/releases)** page. For an archive of older versions, see [CHANGELOG.md](./CHANGELOG.md).

### Build (GitHub Actions)

Go to **Actions → Build TrollApps IPA (Updates section) → Run workflow**. The versioned IPA (`TrollApps-<version>.ipa`) is published under Releases automatically.

### Credits

- **Original project:** [TheResonanceTeam/TrollApps](https://github.com/TheResonanceTeam/TrollApps) (GPL-3.0)
- **Developers:** Cleover, BonnieDev, **ptmy53**
- **Translators:** ting0441 (🇨🇳), olivertzeng (🇹🇼), vale_epr (🇩🇪), ferdy_sambo (🇮🇩), cartisburger (🇦🇪), realbonnie39 (🇳🇴), **ptmy53 (🇹🇷 Turkish)**
- **This fork:** [ptmy53](https://github.com/ptmy53)

### License

GPL-3.0 — see [LICENSE](./LICENSE) for details.
