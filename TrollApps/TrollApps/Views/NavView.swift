//
//  NavView.swift
//  TrollApps
//
//  Created by Cleopatra on 2023-12-15.
//

import SwiftUI
import SwiftUIIntrospect

struct NavView: View {
    // Uygulama acilirken "Guncellemeler" sekmesi (tag 0) acik gelir.
    @State private var selectedTab = 0
    @EnvironmentObject var alertManager: AlertManager
    @EnvironmentObject var userSettings: UserSettings
    @EnvironmentObject var queueManager: QueueManager

    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                QueueManagerView(content: UpdatesView()).tag(0)
                    .tabItem { Label("UPDATES_TAB", systemImage: "arrow.triangle.2.circlepath") }
                QueueManagerView(content: FeaturedView()).tag(1)
                    .tabItem { Label("FEATURED", systemImage: "star.fill") }
                QueueManagerView(content: NewsView()).tag(2)
                    .tabItem { Label("WHATS_NEW", systemImage: "newspaper.fill") }
                QueueManagerView(content: BrowseView()).tag(3)
                    .tabItem { Label("BROWSE", systemImage: "magnifyingglass") }
                QueueManagerView(content: SourcesView()).tag(4)
                    .tabItem { Label("REPOS", systemImage: "shippingbox.fill") }
                QueueManagerView(content: AppsView()).tag(5)
                    .tabItem { Label("APPS", systemImage: "app.fill") }
            }
            .introspect(.tabView, on: .iOS(.v14, .v15, .v16, .v17)) { tabView in
                tabView.tabBar.isHidden = !queueManager.canClose
                tabView.tabBar.isTranslucent = true
                tabView.tabBar.tintColor = UIColor(named: "AccentColor")
                if #available(iOS 16.0, *) {
                    tabView.tabBar.preferredTabBarAppearance = tabBarAppearance()
                } else {
                    let appearance = tabBarAppearance()
                    tabView.tabBar.standardAppearance = appearance
                    if #available(iOS 15.0, *) {
                        tabView.tabBar.scrollEdgeAppearance = appearance
                    }
                }
            }
        }
        .onOpenURL { _ in
            // Kaynak ekleme baglantisi: Kaynaklar sekmesini ac.
            selectedTab = 4
        }
        // Surekli 0.1 blur tum ekrani her karede yeniden cizdirip donmaya
        // yol aciyordu; yalnizca uyari acikken bulaniklik uygulanir.
        .blur(radius: alertManager.isAlertPresented ? userSettings.blurStrength : 0)
        .animation(.spring(), value: alertManager.isAlertPresented)
    }

    private func tabBarAppearance() -> UITabBarAppearance {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemMaterial)
        appearance.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.88)

        let item = UITabBarItemAppearance()
        let accent = UIColor(named: "AccentColor") ?? .systemIndigo
        item.normal.titleTextAttributes = [
            .font: UIFont.systemFont(ofSize: 10, weight: .medium),
            .foregroundColor: UIColor.secondaryLabel
        ]
        item.selected.titleTextAttributes = [
            .font: UIFont.systemFont(ofSize: 10, weight: .semibold),
            .foregroundColor: accent
        ]
        item.normal.iconColor = .tertiaryLabel
        item.selected.iconColor = accent
        appearance.stackedLayoutAppearance = item
        appearance.inlineLayoutAppearance = item
        appearance.compactInlineLayoutAppearance = item
        return appearance
    }
}
