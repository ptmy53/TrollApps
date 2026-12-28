//
//  ChangelogManager.swift
//  TrollApps
//
//  Created by Cleopatra on 2023-12-23.
//

import SwiftUI
import BottomSheet

struct ListItem: Hashable {
    var icon : String
    var text : String
    var subtext : String
    var color : Color
}

struct ChangelogManagerView<Content: View>: View {
    @State private var bottomSheetPosition: BottomSheetPosition = .hidden
    @Environment(\.openURL) var openURL

    // Yenilikler: once Turkce, sonra Ingilizce.
    var whatsNewItems: [ListItem] = [
        ListItem(
            icon: "text.book.closed.fill",
            text: "Tam Türkçe arayüz",
            subtext: "Tüm ekranlar, uyarılar, kuyruk ve ayarlar eksiksiz Türkçeye çevrildi.\nFull Turkish interface across every screen, alert, queue and setting.",
            color: Color("AccentColor")
        ),
        ListItem(
            icon: "arrow.triangle.2.circlepath",
            text: "Güncellemeler: son 2 sürüm + filtre",
            subtext: "Güncellemelerde her uygulamanın yalnızca son 2 sürümü görünür; üstteki filtreden son 5, son 10 veya tüm sürümler seçilebilir. Kaynak adı uygulama isminin altında yazar.\nUpdates show only the latest 2 versions per app by default, with a top filter for latest 5, latest 10 or all versions. Repo name appears under the app name.",
            color: Color.blue
        ),
        ListItem(
            icon: "bag.fill",
            text: "Appstore Güncellemeler bölümü",
            subtext: "App Store'dan yüklü uygulamalar repolardaki sürümlerle karşılaştırılır; repoda daha yeni sürüm varsa \"Appstore Güncellemeler\" bölümünde listelenir.\nApp Store apps are compared with repo versions; newer repo builds appear under \"Appstore Updates\".",
            color: Color.purple
        ),
        ListItem(
            icon: "lock.open.fill",
            text: "iOS sürüm kısıtlamasını yok say",
            subtext: "Ayarlardan \"iOS Sürüm Kısıtlamasını Yok Say\" açılarak Encore Lite ile iOS 27 uygulamaları iOS 16'ya kurulabilir.\nEnable \"Ignore iOS Version Restrictions\" in Settings to install iOS 27 apps on iOS 16 with Encore Lite.",
            color: Color.green
        ),
        ListItem(
            icon: "paintpalette.fill",
            text: "Mavi-yeşil tema ve iOS 27 uyumu",
            subtext: "Uygulama rengi mavi-yeşil olarak yenilendi; başlıktaki (i) düğmesi kaldırıldı, yapımcı ve çevirmenlere ptmy53 eklendi.\nNew blue-green theme; the (i) button was removed and ptmy53 was added to developers and translators.",
            color: Color.orange
        ),
    ]

    var content: Content
    let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as! String

    var body: some View {
        ZStack(alignment: .bottom) {
            content
                .onAppear {
                    showChangelog()
                }
                .bottomSheet(bottomSheetPosition: self.$bottomSheetPosition, switchablePositions: [
                    .relativeTop(0.975)
                ]) {
                    VStack {
                        Text("TrollApps \(version)")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .padding(.top, 40)
                            .padding(.bottom, 20)
                        ScrollView {
                            ForEach(whatsNewItems, id: \.self) { item in
                                HStack(alignment: .top, spacing: 12) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .foregroundColor(item.color)
                                            .frame(width: 46, height: 46)
                                        Image(systemName: item.icon)
                                            .font(.system(size: 19, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(item.text)
                                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                                        Text(item.subtext)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 28)
                                .padding(.vertical, 8)
                            }
                        }
                        Spacer()
                        Divider()
                        Button("OK") {
                            withAnimation(Animation.easeInOut(duration: 0.25)) {
                                bottomSheetPosition = .hidden
                            }
                            UserDefaults.standard.set(version, forKey: "appVersion")
                        }
                        .buttonStyle(LongButtonStyle(type: "blue", dissabled: false))
                        .padding(.bottom, 50)
                    }
                }
                .enableFloatingIPadSheet(false)
                .sheetWidth(.relative(1))
                .showDragIndicator(false)
        }
    }

    // Surum degistiginde otomatik pencere acilmaz: uygulama dogrudan
    // Guncellemeler sekmesinde acilir. Ayarlardaki "Show Whats New Popup"
    // dugmesiyle elle acilabilir.
    func showChangelog() {
        let force = UserDefaults.standard.bool(forKey: "forceWhatsNew")
        if force {
            UserDefaults.standard.set(false, forKey: "forceWhatsNew")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation {
                    bottomSheetPosition = .relativeTop(0.975)
                }
            }
        } else {
            UserDefaults.standard.set(version, forKey: "appVersion")
        }
    }
}
