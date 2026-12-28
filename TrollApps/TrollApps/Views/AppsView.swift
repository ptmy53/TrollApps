//
//  AppsView.swift
//  TrollApps
//
//  Created by Cleopatra on 2023-12-01.
//

import SwiftUI

struct AppsView: View {
    @EnvironmentObject var repoManager: RepositoryManager
    @EnvironmentObject var alertManager: AlertManager
    @ObservedObject private var storeChecker = AppStoreUpdateChecker.shared
    @State private var searchText = ""

    private var userApps: [BundledApp] {
        repoManager.InstalledApps.filter { $0.isUserApp }
    }

    private var trollStoreApps: [BundledApp] {
        filtered(userApps.filter { $0.isTrollStore }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending })
    }

    // App Store'dan yuklenmis (veya diger) kullanici uygulamalari.
    // Repoda veya App Store'da daha yeni surumu olanlar burada degil,
    // Guncellemeler sekmesindeki "Appstore Guncellemeler" bolumunde gosterilir.
    private var appStoreApps: [BundledApp] {
        let repoUpdateIds = Set(repoManager.appStoreUpdateApps.compactMap { $0.bundleIdentifier })
        // App Store'da daha yeni surumu olan uygulamalar.
        var storeUpdateIds = Set<String>()
        for (bundleId, info) in storeChecker.infos {
            guard !info.version.isEmpty, info.version != "?", let installed = repoManager.InstalledApps.first(where: { $0.id == bundleId }) else { continue }
            if compareVersions(info.version, installed.version) {
                storeUpdateIds.insert(bundleId)
            }
        }
        return filtered(userApps.filter { !$0.isTrollStore && !repoUpdateIds.contains($0.id) && !storeUpdateIds.contains($0.id) }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending })
    }

    private func filtered(_ apps: [BundledApp]) -> [BundledApp] {
        guard !searchText.isEmpty else { return apps }
        return apps.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.id.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                SearchBar(searchText: $searchText)
                    .padding(.vertical, 6)

                List {
                    if !trollStoreApps.isEmpty {
                        Section(header: sectionHeader("TS_APPS")) {
                            ForEach(trollStoreApps) { app in
                                InstalledAppCell(app: app, storeInfo: storeChecker.infos[app.id]) {
                                    repoManager.refreshInstalledApps()
                                }
                                .listRowInsets(EdgeInsets())
                                .listRowBackground(Color.clear)
                            }
                        }
                    }

                    if !appStoreApps.isEmpty {
                        Section(header: sectionHeader("APPSTORE_APPS")) {
                            ForEach(appStoreApps) { app in
                                InstalledAppCell(app: app, storeInfo: storeChecker.infos[app.id]) {
                                    repoManager.refreshInstalledApps()
                                }
                                .listRowInsets(EdgeInsets())
                                .listRowBackground(Color.clear)
                            }
                        }
                    }
                }
                .listStyle(PlainListStyle())
                .background(Color(UIColor.systemGroupedBackground))
                .environment(\.defaultMinListRowHeight, 50)
            }
            .navigationTitle("INSTALLED_APPS")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        repoManager.refreshInstalledApps()
                        checkStoreVersions()
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .onAppear {
                if repoManager.InstalledApps.isEmpty {
                    repoManager.refreshInstalledApps()
                }
                checkStoreVersions()
            }
            .onChange(of: repoManager.InstalledApps) { _ in
                checkStoreVersions()
            }
        }
        .navigationViewStyle(.stack)
    }

    private func sectionHeader(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .textCase(nil)
            .foregroundColor(Color("AccentColor"))
    }

    private func checkStoreVersions() {
        let ids = userApps.filter { !$0.isTrollStore }.map { $0.id }
        guard !ids.isEmpty else { return }
        storeChecker.refresh(bundleIDs: ids)
    }
}
