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

// MARK: - Ayri "Guncellemeler" alt sekmesi
// Uygulama ilk acildiginda bu sekme acilir. Guncellemeler artik Gozat
// listesinden ayrilmis, kendi sekmesinde gosterilir.
struct UpdatesView: View {
    @EnvironmentObject var repoManager: RepositoryManager
    @ObservedObject private var hiddenApps = HiddenAppsManager.shared
    @State private var searchText = ""
    @State private var showFullMode = false
    @State private var showHiddenApps = false
    @State private var isRefreshing = false
    @State private var updateApps: [Application] = []

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Ust ozet karti: kac guncelleme oldugu tek bakista gorunur.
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
                        Text(String(format: NSLocalizedString("UPDATES_COUNT %d", comment: ""), updateApps.count))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    if !repoManager.hasFinishedFetchingRepos {
                        ProgressView()
                            .scaleEffect(0.8)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color(UIColor.secondarySystemGroupedBackground))

                if #available(iOS 15.0, *) {
                    AppListView(apps: filteredApps, showFullMode: showFullMode, emptyText: "NO_UPDATES")
                        .searchable(text: $searchText, prompt: Text("SEARCH"))
                        .refreshable { await performRefresh() }
                } else {
                    SearchBar(searchText: $searchText)
                    AppListView(apps: filteredApps, showFullMode: showFullMode, emptyText: "NO_UPDATES")
                }
            }
            .navigationTitle("UPDATES_TAB")
            .navigationViewStyle(.stack)
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    NavigationLink(destination: SettingsView()) {
                        Image(systemName: "slider.horizontal.3")
                    }
                    Button(action: { showFullMode.toggle() }) {
                        Image(systemName: showFullMode ? "info.circle.fill" : "info.circle")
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
            .onChange(of: repoManager.allApps) { _ in recompute() }
            .onChange(of: repoManager.hasFinishedFetchingRepos) { _ in recompute() }
            .onChange(of: repoManager.storeMinimumOS) { _ in recompute() }
            .onChange(of: repoManager.InstalledApps) { _ in recompute() }
            .onChange(of: hiddenApps.entries) { _ in recompute() }
            .onChange(of: hiddenApps.names) { _ in recompute() }
        }
        .navigationViewStyle(.stack)
    }

    private var filteredApps: [Application] {
        guard !searchText.isEmpty else { return updateApps }
        return updateApps.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    // Guncelleme listesi yalnizca depo/cihaz/gizli durumu degistiginde hesaplanir.
    private func recompute() {
        updateApps = repoManager.allApps
            .filter { repoManager.isUpdateAvailable($0) }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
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
                ToolbarItemGroup(placement: .topBarLeading) {
                    Button(action: { showFullMode.toggle() }) {
                        Image(systemName: showFullMode ? "info.circle.fill" : "info.circle")
                    }
                }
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
            .onChange(of: repoManager.hasFinishedFetchingRepos) { _ in recompute() }
            .onChange(of: repoManager.storeMinimumOS) { _ in recompute() }
            .onChange(of: repoManager.InstalledApps) { _ in recompute() }
            .onChange(of: hiddenApps.entries) { _ in recompute() }
            .onChange(of: hiddenApps.names) { _ in recompute() }
        }
        .navigationViewStyle(.stack)
    }

    // Gozat artik yalnizca "Tum Uygulamalar"i gosterir; guncellemeler kendi
    // alt sekmesindedir. Gizli uygulamalar her iki sekmede de cikarilir.
    private func recompute() {
        otherApps = repoManager.allApps.filter {
            !hiddenApps.isHidden($0.name, bundleId: $0.bundleIdentifier) &&
            !repoManager.isUpdateAvailable($0)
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
