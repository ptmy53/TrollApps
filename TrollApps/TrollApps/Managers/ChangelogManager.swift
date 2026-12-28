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

    var whatsNewItems: [ListItem] = [
        ListItem(
            icon: "arrow.triangle.2.circlepath",
            text: "Güncellemeler ayrı sekmede",
            subtext: "Güncellemeler artık Gözat listesinden ayrı, ilk açılışta gösterilen kendi alt sekmesinde.",
            color: Color("AccentColor")
        ),
        ListItem(
            icon: "eye.slash",
            text: "Gizleme artık güvenilir",
            subtext: "Gizlenen uygulamalar tüm listelerde, aramada ve güncellemelerde kalıcı olarak gizlenir.",
            color: Color.purple
        ),
        ListItem(
            icon: "square.and.arrow.down.on.square",
            text: "Toplu kaynak içe aktarma",
            subtext: "20+ kaynağı tek seferde yapıştırın, onaylayın; her biri ayrı ayrı eklenir. Metin olarak dışa/içe aktarma desteklenir.",
            color: Color.blue
        ),
        ListItem(
            icon: "bolt.fill",
            text: "Daha hızlı ve modern",
            subtext: "Arka plan tarama, önbellek ve yeni arayüz ile donmalar azaltıldı. Kaydırarak silme kaldırıldı.",
            color: Color.green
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
