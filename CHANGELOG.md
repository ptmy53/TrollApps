# Değişiklik Günlüğü / Changelog

## 2.12
### 🇹🇷 Türkçe
- "Appstore Güncellemeler" bölümü uygulamadan tamamen kaldırıldı; Uygulamalar sekmesi App Store uygulamalarını yeniden listeler.
- Gözat: önce harf sırası, aynı isimde en yüksek sürüm üstte (örn. aichatbot 6.1.3 > 5.4.0); arama da aynı sırayı korur.
- Mavi-yeşil uygulama ikonu bu sürümde kesin olarak dahil; ikon önbelleği için yeniden kurulum/respring gerekebilir.
- Modern mavi-yeşil gradyan başlık kartı ve arayüz iyileştirmeleri (React UI becerileri SwiftUI'ya doğrudan uygulanamaz; yerel SwiftUI ile aynı tasarım dili).

### 🇬🇧 English
- Removed the "Appstore Updates" section completely; Apps tab lists App Store apps again.
- Browse: alphabetical first, highest version first within the same name (aichatbot 6.1.3 > 5.4.0); search keeps the order.
- Blue-green app icon included; reinstall/respring may be needed to clear the icon cache.
- Modern blue-green gradient header and UI polish (React UI skills cannot be applied to SwiftUI; same design language implemented natively).

## 2.11
### 🇹🇷 Türkçe
- Güncellemeler sekmesinde aynı isimli uygulama tek satır sayılır/gösterilir (en yüksek sürüm).
- "Appstore Güncellemeler" bölümü: App Store veya repo sürümü kurulu sürümden yeni olan App Store uygulamaları burada listelenir, "Uygulamalar → App Store Uygulamaları"ndan çıkarılır.
- Sürüm karşılaştırması düzeltildi: eşit sürümlerde (2.11 = 2.11, 1.0 = 1.0.0) GÜNCELLE aktif olmaz.
- Uygulama ikonu mavi-yeşil (turkuaz-mavi gradyan) yapıldı.

### 🇬🇧 English
- Updates tab shows/counts same-named apps once (highest version kept).
- "Appstore Updates": installed App Store apps whose App Store or repo version is newer appear here and are removed from Apps → App Store Apps.
- Fixed version comparison: equal versions (2.11 = 2.11, 1.0 = 1.0.0) no longer enable UPDATE.

## 2.10
### 🇹🇷 Türkçe
- Eksiksiz Türkçe arayüz; varsayılan dil Türkçe.
- Güncellemeler: uygulama başına varsayılan **son 2 sürüm**; üstte **Son 2 / Son 5 / Son 10 / Tüm sürümler** filtresi.
- Güncelleme satırlarında uygulama adının altında **kaynak (repo) adı**.
- **Appstore Güncellemeler** bölümü: App Store'dan yüklü uygulamalar repolardaki sürümlerle karşılaştırılır; repo sürümü yüksekse aktif GÜNCELLE düğmesiyle burada listelenir.
- Ayarlar → **iOS Sürüm Kısıtlamasını Yok Say (Encore Lite)**: repo min/max iOS sınırları ve IPA `MinimumOSVersion` kontrolü devre dışı; iOS 27 uygulamaları iOS 16'ya kurulabilir.
- (i) bilgi düğmesi kaldırıldı.
- **ptmy53** geliştiriciler ve çevirmenler (🇹🇷 Türkçe) bölümüne eklendi.
- **Mavi-yeşil tema**, iOS 27 / Encore Lite uyumu.
- IPA dosya adı sürüm içerir: `TrollApps-2.10.ipa`; ana ekran adı "TrollApps 2.10".
- Yenilikler önce Türkçe, sonra İngilizce. Depoya tanıtım görselleri ve bu değişiklik günlüğü eklendi.

### 🇬🇧 English
- Complete Turkish interface; Turkish is the default language.
- Updates: latest 2 versions per app by default, with a Latest 2 / Latest 5 / Latest 10 / All versions filter at the top.
- Source repo name shown under the app name in the Updates list.
- **Appstore Updates** section: installed App Store apps are compared with repo versions; higher repo versions appear here with an active UPDATE button.
- Settings → **Ignore iOS Version Restrictions (Encore Lite)**: bypasses repo min/max iOS bounds and the IPA `MinimumOSVersion` check; install iOS 27 apps on iOS 16.
- Removed the (i) info button.
- Added **ptmy53** to Developers and Translators (🇹🇷 Turkish).
- **Blue-green theme**, iOS 27 / Encore Lite ready.
- Versioned IPA filename `TrollApps-2.10.ipa`; home-screen name "TrollApps 2.10".
- What's New is Turkish first, English second. Added promo images and this changelog to the repo.

## 2.9
### 🇹🇷 Türkçe
- Güncellemelerin görünüp kaybolmasına neden olan App Store "minimum iOS" kontrolü kapatıldı.
- Uygulamalar sekmesi tüm kullanıcı uygulamalarını (TrollStore + App Store) listeler; App Store sürümü arka planda kontrol edilir, yeni sürümde GÜNCELLE düğmesi App Store sayfasını açar.
- Donma azaltma: kararlı kimlikler, güncellemelerin tek yerde hesaplanması, O(1) gizli filtreleme, gereksiz gözlemcilerin kaldırılması.

### 🇬🇧 English
- Disabled the App Store minimum-iOS check that made updates appear then disappear.
- Apps tab lists all user apps (TrollStore + App Store); App Store versions checked in background with an UPDATE button opening the App Store page.
- Reduced freezes: stable IDs, single-pass update computation, O(1) hidden filtering, fewer change observers.

## 2.8
### 🇹🇷 Türkçe
- Alt sekmelerden **Yenilikler** kaldırıldı; yerine **Kaynaklar** konuldu. Sıra: Güncellemeler, Öne Çıkanlar, Kaynaklar, Gözat, Uygulamalar.

### 🇬🇧 English
- Removed **What's New** from the bottom tab bar; **Repos** took its place. Order: Updates, Featured, Repos, Browse, Apps.

## 2.7
### 🇹🇷 Türkçe
- Güncellemeler ayrı alt sekme ve açılış sekmesi oldu.
- Gizleme düzeltmeleri (isim + bundle ID, tüm listelerde, O(1), "Tümünü Geri Göster").
- Toplu kaynak ekleme (çoklu URL yapıştırma, "20 kaynak eklenecek" onayı, ayrı ayrı ekleme), metin olarak içe/dışa aktarma.
- Kaynağı kaydırarak silme kaldırıldı.
- Performans iyileştirmeleri (arka plan yükleme, eşzamanlı indirme, görsel küçültme, önbellek sınırları, blur kaldırma).
- Modern arayüz; Discord bölümü kaldırıldı; tam Türkçe çeviri.

### 🇬🇧 English
- Updates moved to its own bottom tab and became the launch tab.
- Hiding fixes (name + bundle ID, across all lists, O(1), "Unhide All").
- Bulk source import (multi-URL paste, "20 sources will be added" confirmation, individual adds), import/export as plain text.
- Removed swipe-to-delete on repositories.
- Performance work (background loading, concurrent repo fetch, image downsampling, cache limits, removed permanent blur).
- Modern UI; Discord section removed; full Turkish translation.
