<p align="center">
  <img src="./assets/banner-2.10.svg" alt="TrollApps 2.10" width="100%">
</p>

<h1 align="center">TrollApps • Türkçe Fork (2.10)</h1>
<h6 align="center">TrollStore için modern uygulama mağazası — tam Türkçe, mavi-yeşil tema, iOS 27 / Encore Lite uyumlu</h6>

<p align="center">
  <a href="https://github.com/ptmy53/TrollApps/releases/latest"><b>⬇️ En son sürümü indir (TrollApps-2.10.ipa)</b></a><br>
  <sub>Resmî olmayan kişisel derleme · GPL-3.0 · ayrıntılar aşağıda</sub>
</p>

## 🇹🇷 Türkçe

### Özellikler
- **Eksiksiz Türkçe arayüz** — tüm ekranlar, uyarılar, kuyruk, ayarlar ve hata mesajları Türkçe; varsayılan dil Türkçe.
- **Güncellemeler sekmesi** — uygulama açılışta Güncellemeler sekmesiyle başlar. Uygulama başına varsayılan olarak **son 2 sürüm** gösterilir; üstteki filtreden **Son 2 / Son 5 / Son 10 / Tüm sürümler** seçilebilir. Her satırda uygulama adının altında **kaynak (repo) adı** yazar.
- **Appstore Güncellemeler** — App Store'dan yüklü uygulamalar repolardaki sürümlerle karşılaştırılır; repoda daha yeni sürüm varsa Güncellemeler sekmesindeki bu bölümde aktif **GÜNCELLE** düğmesiyle listelenir.
- **Uygulamalar** — TrollStore ve App Store'dan yüklü tüm kullanıcı uygulamaları; App Store sürümü arka planda kontrol edilir, yeni sürümde GÜNCELLE App Store sayfasını açar.
- **iOS sürüm kısıtlamasını yok say (Encore Lite)** — Ayarlar'dan açıldığında repo min/max iOS sınırları ve IPA `MinimumOSVersion` kontrolü yok sayılır; iOS 27 uygulamaları iOS 16'ya kurulabilir.
- **Kaynaklar** — toplu kaynak ekleme (çoklu URL yapıştırma + "N kaynak eklenecek" onayı), metin olarak içe/dışa aktarma, kaydırarak silme yok, gizleme tüm listelerde geçerli.
- **Performans** — arka plan yükleme, eşzamanlı kaynak indirme, kararlı kimlikler, güncellemelerin tek yerde hesaplanması, görsel küçültme ve önbellek sınırları.
- **Mavi-yeşil tema** ve iOS 27 / Encore Lite uyumu. Hakkında `(i)` düğmesi kaldırıldı. Discord bölümü yok.

### Ekran Görüntüleri
<p align="center">
  <img width="220" src="./assets/Screenshot-1.png">
  <img width="220" src="./assets/Screenshot-2.png">
  <img width="220" src="./assets/Screenshot-3.png">
</p>

### Kurulum
1. [En son sürümü](https://github.com/ptmy53/TrollApps/releases/latest) indirin (`TrollApps-2.10.ipa`).
2. TrollStore → **+ → Install IPA** ile seçin.
3. TrollApps'i yeniden başlatın. Bundle ID aynıdır (`org.resonance.store`); kaynaklarınız ve ayarlarınız korunur.

### Değişiklikler
Tüm sürüm notları: [CHANGELOG.md](./CHANGELOG.md)

### Geliştiriciler ve Çevirmenler
- **Geliştiriciler:** Cleover, BonnieDev, **ptmy53**
- **Çevirmenler:** ting0441 (🇨🇳), olivertzeng (🇹🇼), vale_epr (🇩🇪), ferdy_sambo (🇮🇩), cartisburger (🇦🇪), realbonnie39 (🇳🇴), **ptmy53 (🇹🇷 Türkçe)**

### Kendin Derle
- Kaynak kod bu depodadır (upstream **TheResonanceTeam/TrollApps** + fork değişiklikleri).
- GitHub Actions → **Build TrollApps IPA (Updates section) → Run workflow**; çıkan IPA sürüm adıyla (`TrollApps-2.10.ipa`) Releases altında yayınlanır.

---

## 🇬🇧 English

### Features
- **Complete Turkish UI** (default language Turkish), including every alert, queue sheet, settings and error message.
- **Updates tab** opens at launch. Shows the **latest 2 versions** per app by default, with a filter for **Latest 2 / Latest 5 / Latest 10 / All versions**. The **source repo name** is shown under each app name.
- **Appstore Updates** section compares installed App Store apps with repo versions; newer repo builds appear here with an active **UPDATE** button.
- **Apps tab** lists all user apps (TrollStore + App Store); App Store versions are checked in the background.
- **Ignore iOS version restrictions (Encore Lite)** toggle in Settings bypasses repo min/max iOS bounds and the IPA `MinimumOSVersion` check.
- **Sources** bulk import with confirmation, text import/export, no swipe-to-delete, reliable hiding across all lists.
- **Performance:** background loading, concurrent repo fetch, stable IDs, single-pass update computation, image downsampling/cache limits.
- **Blue-green theme**, iOS 27 / Encore Lite ready, no info `(i)` button, no Discord section.

### Install
1. Download the [latest release](https://github.com/ptmy53/TrollApps/releases/latest) (`TrollApps-2.10.ipa`).
2. TrollStore → **+ → Install IPA**.
3. Restart TrollApps. Bundle ID is unchanged (`org.resonance.store`).

### Build
Run **Actions → Build TrollApps IPA (Updates section) → Run workflow**; the versioned IPA is published under Releases.

### Credits
- Original project: [TheResonanceTeam/TrollApps](https://github.com/TheResonanceTeam/TrollApps) (GPL-3.0).
- This fork: [ptmy53](https://github.com/ptmy53).
