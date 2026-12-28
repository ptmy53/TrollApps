# TrollApps 2.9

## English

### What's new in 2.9

- **Updates no longer disappear.** The App Store "minimum iOS" check was
  hiding updates after they appeared; it is disabled. Repo version bounds and
  the downloaded IPA's `MinimumOSVersion` check remain.
- **All phone apps + App Store version check.** The **Apps** tab now lists
  every user-installed app (TrollStore and App Store), even those that are not
  in any repo. For App Store apps the latest App Store version is fetched in
  the background; newer versions show an "App Store: x.y" badge and an
  **UPDATE** button that opens the App Store page. Apps not on the App Store
  are marked as such.
- **Less freezing between tabs.** Updates list is computed once in
  RepoManager instead of in every view render; hidden filtering is O(1);
  repositories and applications got stable IDs so SwiftUI lists no longer
  rebuild from scratch on each refresh; redundant change observers removed.

### Included from 2.8
- **Bottom tab bar simplified.** The **What's New** tab was removed and
  **Repos (Sources)** now sits in its place. Order: Updates, Featured, Repos,
  Browse, Apps.

### Included from 2.7

- **Dedicated Updates tab.** Updates are no longer mixed into Browse. A separate
  **Updates** bottom tab shows only compatible updates, and it is the tab opened
  at launch.
- **Reliable hiding.** Hidden apps are filtered consistently across Updates,
  Browse, Featured, repo details and What's New using case-insensitive name and
  bundle ID matching with O(1) lookup. Renamed apps stay hidden; unhide from the
  eye-slash menu (including "Unhide All").
- **Bulk source import.** Paste 20+ source URLs (newline / comma / space
  separated, or a `repo[...]` bundle) in **Add Sources**. You get a confirmation
  ("20 sources will be added"), and on approval each source is verified and
  added individually. Clipboard paste uses the same bulk parser.
- **Import & Export as text.** The Sources toolbar now includes an **Import**
  button (pre-fills your clipboard) and a plain-text **Export** (one URL per
  line) alongside the classic `repo[...]` export.
- **No accidental swipe deletion.** Swipe-left-to-delete on repositories has
  been removed. Deleting is still available via Edit mode or the long-press menu.
- **Performance.** Installed-app enumeration, repo fetching (max 6 concurrent
  requests), JSON decoding, version-bound resolution, hidden lookups and What's
  New grouping were moved/cached to eliminate UI freezes. Kingfisher image cache
  limits and downsampling were added, and the permanent background blur was
  removed.
- **Modern UI & no Discord prompt.** Refreshed cards, rounded typography, pill
  buttons, badges and tab bar. The "Join our Discord" button and Discord page
  have been removed.

### Install
1. Download `TrollApps-updates.ipa` below.
2. Open TrollStore → **+/Install IPA** and pick the file.
3. Restart TrollApps. Bundle ID is unchanged (`org.resonance.store`), so your
   repos and settings are preserved.

## Türkçe

### 2.9'da yenilikler

- **Güncellemeler artık kaybolmuyor.** Göründükten sonra kaybolmasına neden
  olan App Store "minimum iOS" kontrolü kapatıldı. Repo sürüm sınırları ve
  indirilen IPA'nın `MinimumOSVersion` kontrolü duruyor.
- **Telefondaki tüm uygulamalar + App Store sürüm kontrolü.** **Uygulamalar**
  sekmesi artık TrollStore ve App Store dahil kullanıcının yüklediği tüm
  uygulamaları listeliyor; repolarda olmasa bile. App Store uygulamalarının
  güncel sürümü arka planda sorgulanıyor; daha yeni sürüm varsa "App Store: x.y"
  rozeti ve App Store sayfasını açan **GÜNCELLE** düğmesi görünüyor. App
  Store'da olmayanlar böyle işaretleniyor.
- **Sekmeler arasında daha az donma.** Güncelleme listesi her ekran çiziminde
  değil RepoManager'da bir kez hesaplanıyor; gizli filtreleme O(1); depolar ve
  uygulamalar kararlı kimlik aldığı için listeler her yenilemede baştan
  kurulmuyor; gereksiz değişiklik dinleyicileri kaldırıldı.

### 2.8'den dahil olanlar
- **Alt sekme çubuğu sadeleştirildi.** **Yenilikler** sekmesi kaldırıldı ve
  yerine **Kaynaklar** konuldu. Sıra: Güncellemeler, Öne Çıkanlar, Kaynaklar,
  Gözat, Uygulamalar.

### 2.7'den dahil olanlar

- **Ayrı Güncellemeler sekmesi.** Güncellemeler artık Gözat listesine karışmıyor;
  yalnızca uyumlu güncellemeleri gösteren kendi alt sekmesinde ve uygulama
  açıldığında ilk açılan sekmede yer alıyor.
- **Gizleme sorunu çözüldü.** Gizlenen uygulamalar Güncellemeler, Gözat, Öne
  Çıkanlar, kaynak detayı ve Yenilikler listelerinin tamamında isim + bundle ID
  ile tutarlı ve hızlı şekilde filtrelenir. Adı değişen uygulama gizli kalır;
  göz-kapalı menüsünden (ve "Tümünü Geri Göster" ile) geri alınabilir.
- **Toplu kaynak ekleme.** Kaynak Ekle ekranına 20+ URL yapıştırın (satır,
  virgül veya boşlukla ayrılmış ya da `repo[...]` paketi). "20 kaynak eklenecek"
  onayı çıkar; onayladığınızda her kaynak ayrı ayrı doğrulanıp eklenir.
  Panodan ekle de aynı toplu ayrıştırıcıyı kullanır.
- **Metin içe/dışa aktarma.** Kaynaklar araç çubuğuna **İçe Aktar** (panoyu
  otomatik doldurur) ve satır satır düz metin **Dışa Aktar** eklendi; klasik
  `repo[...]` dışa aktarma korundu.
- **Yanlışlıkla silme yok.** Kaynakları sola kaydırarak silme özelliği kaldırıldı.
  Silme işlemi Düzenle modu veya uzun basma menüsüyle bilinçli olarak yapılır.
- **Performans.** Yüklü uygulamaların okunması, kaynak indirme (en fazla 6
  eşzamanlı istek), JSON çözümleme, sürüm uyumluluğu, gizli liste kontrolü ve
  Yenilikler gruplaması önbellek/arka plan ile optimize edildi. Görsel önbellek
  sınırı ve küçültme eklendi, sürekli arka plan bulanıklığı kaldırıldı.
- **Modern arayüz ve Discord kaldırıldı.** Yenilenen kartlar, yuvarlak yazı
  tipi, hap dugmeler ve sekme çubuğu. "Discord'umuza katılın" düğmesi ve
  Discord sayfası kaldırıldı.

### Kurulum
1. Aşağıdaki `TrollApps-updates.ipa` dosyasını indirin.
2. TrollStore → **+/Install IPA** ile dosyayı seçin.
3. TrollApps'i yeniden başlatın. Bundle ID değişmediği için mevcut kaynaklarınız
   ve ayarlarınız korunur.

---

*TrollStore is required to install this app. Bu uygulamayı yüklemek için
TrollStore gereklidir.*
