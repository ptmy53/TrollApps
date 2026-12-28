//
//  BrowseView.swift
//  TrollApps
//
//  Created by Cleopatra on 2023-12-09.
//

import SwiftUI
import Kingfisher

// MARK: - Ortak uygulama listesi satirlari
struct AppListView: View {
    var apps: [Application]
    var showFullMode: Bool
    var emptyText: String? = nil

    var body: some View {
        List {
            if apps.isEmpty, let emptyText = emptyText {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 28))
                            .foregroundColor(Color("AccentColor").opacity(0.7))
                        Text(emptyText)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 36)
                    Spacer()
                }
                .listRowBackground(Color.clear)
            } else {
                ForEach(apps, id: \.self) { app in
                    AppCell(app: app, showFullMode: showFullMode)
                        .listRowInsets(EdgeInsets())
                }
            }
        }
        .listStyle(PlainListStyle())
        .background(Color(UIColor.systemGroupedBackground))
    }
}

// App Store'dan yuklenmis bir uygulamanin guncelleme satiri: ya repoda daha
// yeni surumu var ya da App Store'da daha yeni surumu var.
struct StoreUpdateRow: Identifiable {
    let app: BundledApp
    let repoApp: Application?
    let latestVersion: String
    let trackViewUrl: String?
    var id: String { app.id }
}

struct StoreUpdateRowView: View {
    let row: StoreUpdateRow
    @EnvironmentObject private var repoManager: RepositoryManager
    @Environment(\.openURL) private var openURL

    var body: some View {
        HStack(spacing: 12) {
            Image(uiImage: row.app.icon)
                .resizable()
                .frame(width: 52, height: 52)
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .stroke(Color.primary.opacity(0.07), lineWidth: 0.5)
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(row.app.name)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                HStack(spacing: 3) {
                    Image(systemName: row.repoApp != nil ? "shippingbox.fill" : "bag.fill")
                        .font(.system(size: 9))
                    Text(row.repoApp.map { repoManager.repoName(for: $0) } ?? NSLocalizedString("APP_STORE", comment: ""))
                        .font(.caption2.weight(.medium))
                        .lineLimit(1)
                }
                .foregroundColor(Color("AccentColor"))
                HStack(spacing: 4) {
                    Text(row.app.version)
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(.secondary)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(.secondary)
                    Text(row.latestVersion)
                        .font(.caption2.weight(.bold))
                        .foregroundColor(Color("AccentColor"))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color("AccentColor").opacity(0.12)))
                }
            }
            Spacer(minLength: 6)

            if let repoApp = row.repoApp {
                DynamicInstallButton(
                    appDetails: repoApp,
                    selectedVersionIndex: compatibleVersionIndex(repoApp.versions, appMinOSVersion: repoApp.minOSVersion, appMaxOSVersion: repoApp.maxOSVersion) ?? 0,
                    buttonStyle: "Main"
                )
            } else if let urlString = row.trackViewUrl, let url = URL(string: urlString) {
                Button("UPDATE") {
                    openURL(url)
                }
                .buttonStyle(AppStoreStyle(type: "blue", dissabled: false))
            } else {
                Button("UPDATE") {}
                    .buttonStyle(AppStoreStyle(type: "blue", dissabled: true))
                    .disabled(true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.init(top: 11, leading: 12, bottom: 11, trailing: 12))
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
        )
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .listRowBackground(Color.clear)
    }
}

// MARK: - Ayri "Guncellemeler" alt sekmesi
// Uygulama ilk acildiginda bu sekme acilir. Guncellemeler Gozat listesinden
// ayrilmistir. Iki bolum vardir: TrollStore guncellemeleri ve App Store'dan
// yuklenmis olup repoda veya App Store'da daha yeni surumu bulunan uygulamalar.
struct UpdatesView: View {
    @EnvironmentObject var repoManager: RepositoryManager
    @ObservedObject private var hiddenApps = HiddenAppsManager.shared
    @ObservedObject private var storeChecker = AppStoreUpdateChecker.shared
    @State private var searchText = ""
    @State private var showHiddenApps = false
    @State private var isRefreshing = false
    @State private var trollApps: [Application] = []
    @State private var storeRows: [StoreUpdateRow] = []

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                headerCard

                if #available(iOS 15.0, *) {
                    updatesList
                        .searchable(text: $searchText, prompt: Text("SEARCH"))
                        .refreshable { await performRefresh() }
                } else {
                    SearchBar(searchText: $searchText)
                    updatesList
                }
            }
            .navigationTitle("UPDATES_TAB")
            .navigationViewStyle(.stack)
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    NavigationLink(destination: SettingsView()) {
                        Image(systemName: "slider.horizontal.3")
                    }
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button(action: refreshNow) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(isRefreshing)
                    Button(action: { showHiddenApps = true }) {
                        Image(systemName: "eye.slash")
                    }
                }
            }
            .sheet(isPresented: $showHiddenApps) {
                HiddenAppsView()
            }
            .onAppear {
                recompute()
                refreshStoreInfo()
            }
            .onChange(of: searchText) { _ in recompute() }
            .onChange(of: repoManager.trollStoreUpdateApps) { _ in recompute() }
            .onChange(of: repoManager.appStoreUpdateApps) { _ in recompute() }
            .onChange(of: repoManager.InstalledApps) { _ in
                refreshStoreInfo()
                recompute()
            }
            .onChange(of: storeChecker.infos) { _ in recompute() }
            .onChange(of: hiddenApps.entries) { _ in recompute() }
        }
        .navigationViewStyle(.stack)
    }

    // Ust ozet karti + surum filtresi.
    private var headerCard: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color("AccentColor").opacity(0.16))
                        .frame(width: 40, height: 40)
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color("AccentColor"))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("UPDATES_TAB")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                    Text(String(format: NSLocalizedString("UPDATES_COUNT %d", comment: ""), trollApps.count + storeRows.count))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                if !repoManager.hasFinishedFetchingRepos {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(UIColor.secondarySystemGroupedBackground))
    }

    private var updatesList: some View {
        List {
            Section(header: sectionHeader("UPDATES_TAB")) {
                if trollApps.isEmpty {
                    emptyRow("NO_UPDATES")
                } else {
                    ForEach(trollApps, id: \.self) { app in
                        AppCell(app: app,
                                showFullMode: false,
                                repoName: repoManager.repoName(for: app))
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
                }
            }

            Section(header: sectionHeader("APPSTORE_UPDATES")) {
                if storeRows.isEmpty {
                    emptyRow("NO_APPSTORE_UPDATES")
                } else {
                    ForEach(storeRows) { row in
                        StoreUpdateRowView(row: row)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
                }
            }
        }
        .listStyle(PlainListStyle())
        .background(Color(UIColor.systemGroupedBackground))
    }

    private func sectionHeader(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .textCase(nil)
            .foregroundColor(Color("AccentColor"))
    }

    private func emptyRow(_ key: LocalizedStringKey) -> some View {
        HStack {
            Spacer()
            Text(key)
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.vertical, 14)
            Spacer()
        }
        .listRowBackground(Color.clear)
    }

    // Guncelleme listesi RepoManager'da bir kez hesaplanir; burada gizliler
    // cikarilir, arama uygulanir ve ayni isimli uygulama TEK satir olarak
    // gosterilir (en yuksek surum secilir). Boylece "X guncelleme" sayaci da
    // ayni uygulamayi birden fazla saymaz.
    private func recompute() {
        let visibleTroll = repoManager.trollStoreUpdateApps.filter {
            !hiddenApps.isHidden($0.name, bundleId: $0.bundleIdentifier)
        }
        trollApps = dedupeByName(applySearch(visibleTroll))
        storeRows = computeStoreRows()
    }

    private func applySearch(_ apps: [Application]) -> [Application] {
        guard !searchText.isEmpty else { return apps }
        return apps.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    // Ayni isimli uygulamalardan yalnizca en yuksek surumlu olani tutar.
    private func dedupeByName(_ apps: [Application]) -> [Application] {
        var best: [String: Application] = [:]
        for app in apps {
            let key = app.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if let existing = best[key] {
                if compareVersions(app.version ?? "", existing.version ?? "") {
                    best[key] = app
                }
            } else {
                best[key] = app
            }
        }
        return best.values.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    // App Store'dan yuklu uygulamalardan repoda veya App Store'da daha yeni
    // surumu olanlari bulur. Bunlar Uygulamalar sekmesi yerine burada gosterilir.
    private func computeStoreRows() -> [StoreUpdateRow] {
        var repoBest: [String: Application] = [:]
        for app in repoManager.appStoreUpdateApps {
            guard let id = app.bundleIdentifier else { continue }
            if let existing = repoBest[id] {
                if compareVersions(app.version ?? "", existing.version ?? "") { repoBest[id] = app }
            } else {
                repoBest[id] = app
            }
        }

        var rows: [StoreUpdateRow] = []
        for installed in repoManager.InstalledApps where installed.isUserApp && !installed.isTrollStore {
            if hiddenApps.isHidden(installed.name, bundleId: installed.id) { continue }
            if !searchText.isEmpty && !installed.name.localizedCaseInsensitiveContains(searchText) { continue }

            let repoApp = repoBest[installed.id]
            let repoVersion = repoApp?.version ?? ""
            let info = storeChecker.infos[installed.id]
            let storeVersion = (info?.version.isEmpty == false && info?.version != "?") ? (info?.version ?? "") : ""

            let repoNewer = !repoVersion.isEmpty && compareVersions(repoVersion, installed.version)
            let storeNewer = !storeVersion.isEmpty && compareVersions(storeVersion, installed.version)
            guard repoNewer || storeNewer else { continue }

            let latest: String
            if repoNewer && storeNewer {
                latest = compareVersions(repoVersion, storeVersion) ? repoVersion : storeVersion
            } else {
                latest = repoNewer ? repoVersion : storeVersion
            }
            rows.append(StoreUpdateRow(app: installed,
                                       repoApp: repoNewer ? repoApp : nil,
                                       latestVersion: latest,
                                       trackViewUrl: info?.trackViewUrl))
        }
        // Ayni isimli kopyalar tek satir.
        var seenNames = Set<String>()
        let unique = rows.filter { row in
            let key = row.app.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if seenNames.contains(key) { return false }
            seenNames.insert(key)
            return true
        }
        return unique.sorted { $0.app.name.localizedCaseInsensitiveCompare($1.app.name) == .orderedAscending }
    }

    // App Store surumlerini arka planda sorgula.
    private func refreshStoreInfo() {
        let ids = repoManager.InstalledApps
            .filter { $0.isUserApp && !$0.isTrollStore }
            .map { $0.id }
        if !ids.isEmpty {
            storeChecker.refresh(bundleIDs: ids)
        }
    }

    private func refreshNow() {
        guard !isRefreshing else { return }
        isRefreshing = true
        repoManager.fetchRepos(force: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 20) { isRefreshing = false }
    }

    @available(iOS 15.0, *)
    private func performRefresh() async {
        let before = NewAppsManager.shared.lastScan
        isRefreshing = true
        repoManager.fetchRepos(force: true)
        var waited = 0
        while NewAppsManager.shared.lastScan <= before && waited < 40 {
            try? await Task.sleep(nanoseconds: 500_000_000)
            waited += 1
        }
        await MainActor.run { isRefreshing = false }
    }
}

struct BrowseView: View {
    @State private var searchText = ""
    @State private var showFullMode: Bool = false
    @State private var showHiddenApps = false
    @State private var otherApps: [Application] = []
    @EnvironmentObject var repoManager: RepositoryManager
    @ObservedObject private var hiddenApps = HiddenAppsManager.shared

    var body: some View {
        NavigationView {
            VStack {
                if #available(iOS 15.0, *) {
                    AppListView(apps: filteredApps, showFullMode: showFullMode)
                        .searchable(text: $searchText, prompt: Text("SEARCH"))
                } else {
                    SearchBar(searchText: $searchText)
                    AppListView(apps: filteredApps, showFullMode: showFullMode)
                }
            }
            .navigationTitle("BROWSE")
            .navigationViewStyle(.stack)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button(action: { showHiddenApps = true }) {
                        Image(systemName: "eye.slash")
                    }
                }
            }
            .sheet(isPresented: $showHiddenApps) {
                HiddenAppsView()
            }
            .onAppear {
                if !repoManager.hasFetchedRepos { repoManager.fetchRepos() }
                recompute()
            }
            .onChange(of: repoManager.allApps) { _ in recompute() }
            .onChange(of: repoManager.updateApps) { _ in recompute() }
            .onChange(of: hiddenApps.entries) { _ in recompute() }
        }
        .navigationViewStyle(.stack)
    }

    // Gozat artik yalnizca "Tum Uygulamalar"i gosterir; guncellemeler kendi
    // alt sekmesindedir. Gizli uygulamalar her iki sekmede de cikarilir.
    private func recompute() {
        let updateIds = Set(repoManager.updateApps.map { $0.id })
        otherApps = repoManager.allApps.filter {
            !hiddenApps.isHidden($0.name, bundleId: $0.bundleIdentifier) &&
            !updateIds.contains($0.id)
        }
        .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    var filteredApps: [Application] {
        guard !searchText.isEmpty else { return otherApps }
        return otherApps.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
}

// Gizlenen isimleri listeler. Bir satira dokunmak o isimdeki TUM uygulamalari
// geri getirir; boylece ayni isimli kopyalar tek tek ugrasmadan acilir.
struct HiddenAppsView: View {
    @ObservedObject private var hiddenApps = HiddenAppsManager.shared
    @Environment(\.presentationMode) private var presentationMode

    var body: some View {
        NavigationView {
            List {
                if hiddenApps.names.isEmpty {
                    HStack {
                        Spacer()
                        Text("NO_HIDDEN_APPS")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.vertical, 30)
                        Spacer()
                    }
                } else {
                    Section(footer: Text("HIDDEN_APPS_TOOLTIP")) {
                        ForEach(hiddenApps.names, id: \.self) { name in
                            Button(action: {
                                hiddenApps.unhide(name: name)
                            }) {
                                HStack {
                                    Image(systemName: "eye.slash")
                                        .foregroundColor(Color("AccentColor"))
                                    Text(name)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Text("UNHIDE_APP")
                                        .font(.caption.weight(.semibold))
                                        .foregroundColor(Color("AccentColor"))
                                }
                            }
                        }
                    }
                    Section {
                        Button("UNHIDE_ALL") {
                            hiddenApps.unhideAll()
                        }
                        .foregroundColor(Color("AccentColor"))
                    }
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationTitle("HIDDEN_APPS")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark")
                    }
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}
