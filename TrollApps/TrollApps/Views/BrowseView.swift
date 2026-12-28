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

// MARK: - Surum limiti filtresi
// Guncellemeler listesinde ayni uygulamanin kac farkli surumu gosterilecegi.
enum UpdateVersionLimit: Int, CaseIterable, Identifiable {
    case two = 2
    case five = 5
    case ten = 10
    case all = 0

    var id: Int { rawValue }

    var titleKey: String {
        switch self {
        case .two: return "LAST_2_VERSIONS"
        case .five: return "LAST_5_VERSIONS"
        case .ten: return "LAST_10_VERSIONS"
        case .all: return "ALL_VERSIONS"
        }
    }
}

// MARK: - Ayri "Guncellemeler" alt sekmesi
// Uygulama ilk acildiginda bu sekme acilir. Guncellemeler Gozat listesinden
// ayrilmistir. Iki bolum vardir: TrollStore guncellemeleri ve App Store'dan
// yuklenmis olup repolarda daha yeni surumu bulunan uygulamalar.
struct UpdatesView: View {
    @EnvironmentObject var repoManager: RepositoryManager
    @ObservedObject private var hiddenApps = HiddenAppsManager.shared
    @State private var searchText = ""
    @State private var showHiddenApps = false
    @State private var isRefreshing = false
    @State private var trollApps: [Application] = []
    @State private var appStoreApps: [Application] = []
    @State private var versionLimit: UpdateVersionLimit = .two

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
            .onAppear { recompute() }
            .onChange(of: searchText) { _ in recompute() }
            .onChange(of: repoManager.trollStoreUpdateApps) { _ in recompute() }
            .onChange(of: repoManager.appStoreUpdateApps) { _ in recompute() }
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
                    Text(String(format: NSLocalizedString("UPDATES_COUNT %d", comment: ""), trollApps.count + appStoreApps.count))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                if !repoManager.hasFinishedFetchingRepos {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }

            HStack(spacing: 8) {
                Image(systemName: "line.3.horizontal.decrease.circle")
                    .foregroundColor(Color("AccentColor"))
                Text("VERSION_FILTER_TITLE")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.secondary)
                Spacer()
                Picker("", selection: $versionLimit) {
                    ForEach(UpdateVersionLimit.allCases) { limit in
                        Text(LocalizedStringKey(limit.titleKey)).tag(limit)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .accentColor(Color("AccentColor"))
            }
            // Filtre degisince listeyi yeniden uygula.
            .onChange(of: versionLimit) { _ in recompute() }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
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
                if appStoreApps.isEmpty {
                    emptyRow("NO_APPSTORE_UPDATES")
                } else {
                    ForEach(appStoreApps, id: \.self) { app in
                        AppCell(app: app,
                                showFullMode: false,
                                repoName: repoManager.repoName(for: app))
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
    // cikarilir, arama uygulanir ve ayni uygulamanin yalnizca secilen sayida
    // (varsayilan son 2) surumu gosterilir.
    private func recompute() {
        let visibleTroll = repoManager.trollStoreUpdateApps.filter {
            !hiddenApps.isHidden($0.name, bundleId: $0.bundleIdentifier)
        }
        let visibleStore = repoManager.appStoreUpdateApps.filter {
            !hiddenApps.isHidden($0.name, bundleId: $0.bundleIdentifier)
        }
        trollApps = applyFilters(visibleTroll)
        appStoreApps = applyFilters(visibleStore)
    }

    private func applyFilters(_ apps: [Application]) -> [Application] {
        let searched: [Application]
        if searchText.isEmpty {
            searched = apps
        } else {
            searched = apps.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        guard versionLimit != .all else { return searched }

        // Ayni uygulamanin (bundle id) surumlerini yeniden eskiye sirala ve
        // yalnizca en ustteki N tanesini tut.
        var grouped: [String: [Application]] = [:]
        for app in searched {
            let key = (app.bundleIdentifier ?? app.name).lowercased()
            grouped[key, default: []].append(app)
        }
        var result: [Application] = []
        for (_, group) in grouped {
            let sorted = group.sorted { a, b in
                compareVersions(a.version ?? "", b.version ?? "")
            }
            result.append(contentsOf: sorted.prefix(versionLimit.rawValue))
        }
        return result.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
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
