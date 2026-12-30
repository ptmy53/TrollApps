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
                        .listRowBackground(Color.clear)
                }
            }
        }
        .listStyle(PlainListStyle())
        .background(Color(UIColor.systemGroupedBackground))
    }
}

// MARK: - Uygulama siralama yardimcisi
// Once isme gore alfabetik (harf sirasi), ayni isimde ise en yuksek surum
// numarasi once gelir. Ornek: aichatbot 6.1.3, aichatbot 5.4.0'in ustunde.
func sortApplicationsByNameThenVersion(_ apps: [Application]) -> [Application] {
    return apps.sorted { a, b in
        let nameOrder = a.name.localizedCaseInsensitiveCompare(b.name)
        if nameOrder != .orderedSame {
            return nameOrder == .orderedAscending
        }
        let v1 = a.version ?? ""
        let v2 = b.version ?? ""
        if v1 != v2 {
            // compareVersions yalnizca ">" icin true doner; esitlikte diger kurala gec.
            if compareVersions(v1, v2) { return true }
            if compareVersions(v2, v1) { return false }
        }
        let repoA = a.bundleIdentifier ?? ""
        let repoB = b.bundleIdentifier ?? ""
        return repoA.localizedCaseInsensitiveCompare(repoB) == .orderedAscending
    }
}

// MARK: - Ayri "Guncellemeler" alt sekmesi
// Uygulama ilk acildiginda bu sekme acilir. Guncellemeler Gozat listesinden
// ayrilmistir. Ayni isimli uygulama tek satir sayilir/gosterilir.
struct UpdatesView: View {
    @EnvironmentObject var repoManager: RepositoryManager
    @ObservedObject private var hiddenApps = HiddenAppsManager.shared
    @State private var searchText = ""
    @State private var showHiddenApps = false
    @State private var isRefreshing = false
    @State private var trollApps: [Application] = []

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
            .onChange(of: hiddenApps.entries) { _ in recompute() }
        }
        .navigationViewStyle(.stack)
    }

    // Modern mavi-yesil gradyan ozet karti.
    private var headerCard: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.22))
                    .frame(width: 42, height: 42)
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("UPDATES_TAB")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(String(format: NSLocalizedString("UPDATES_COUNT %d", comment: ""), trollApps.count))
                    .font(.caption.weight(.medium))
                    .foregroundColor(.white.opacity(0.9))
            }
            Spacer()
            if !repoManager.hasFinishedFetchingRepos {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(0.8)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            LinearGradient(colors: [Color(red: 0.0, green: 0.62, blue: 0.60),
                                    Color(red: 0.10, green: 0.45, blue: 0.85)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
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
    // gosterilir (en yuksek surum secilir).
    private func recompute() {
        var visible = repoManager.trollStoreUpdateApps.filter {
            !hiddenApps.isHidden($0.name, bundleId: $0.bundleIdentifier)
        }
        if !searchText.isEmpty {
            visible = visible.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        var best: [String: Application] = [:]
        for app in visible {
            let key = app.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if let existing = best[key] {
                if compareVersions(app.version ?? "", existing.version ?? "") {
                    best[key] = app
                }
            } else {
                best[key] = app
            }
        }
        trollApps = best.values.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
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

    // Gozat "Tum Uygulamalar"i gosterir; once harf sirasi, ayni isimde en
    // yuksek surum en ustte. Guncellemesi olanlar Guncellemeler sekmesindedir.
    private func recompute() {
        let updateIds = Set(repoManager.updateApps.map { $0.id })
        let visible = repoManager.allApps.filter {
            !hiddenApps.isHidden($0.name, bundleId: $0.bundleIdentifier) &&
            !updateIds.contains($0.id)
        }
        otherApps = sortApplicationsByNameThenVersion(visible)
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
