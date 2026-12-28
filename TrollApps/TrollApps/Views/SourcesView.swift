//
//  SourcesView.swift
//  TrollApps
//
//  Created by Анохин Юрий on 15.11.2022.
//

import SwiftUI

struct SourcesView: View {
    @State private var repos: [RepoMemory] = []
    @State private var badRepos: [BadRepoMemory] = []

    @EnvironmentObject var repoManager: RepositoryManager
    @EnvironmentObject var alertManager: AlertManager

    @State private var repoMultiSelection = Set<UUID>()
    @State private var failedMultiSelection = Set<UUID>()
    
    @State private var showFailed: Bool = false
    @State private var editMode: EditMode = .inactive
        
    var body: some View {
        NavigationView {
            if !showFailed {
                List(selection: $repoMultiSelection) {
                    ForEach(repos.sorted(by: { $0.data.name ?? "UNNAMED_REPO" < $1.data.name ?? "UNNAMED_REPO" })) { repo in
                        RepoCell(repo: repo, removeRepos: removeRepos)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
                }
                .listStyle(PlainListStyle())
                .background(Color(UIColor.systemGroupedBackground))
                .navigationTitle("REPOS")
                .onDisappear {
                    repoMultiSelection.removeAll()
                }
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        if editMode == .inactive {
                            Button("EDIT") { editMode = .active }
                        } else {
                            Button("DONE") { editMode = .inactive }
                        }
                    }
                    ToolbarItem(placement: .topBarLeading) {
                        if repoMultiSelection.count == 0 && badRepos.count > 0 {
                            Button(action: { showFailed.toggle() }) {
                                Image(systemName: "exclamationmark.triangle")
                                    .foregroundColor(.pink)
                            }
                        }
                    }
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        if repoMultiSelection.count > 0 {
                            // Metin (satir satir URL) olarak disa aktar.
                            Button(action: {
                                let selectedUrls = repos.filter { repoMultiSelection.contains($0.id) }.map { $0.url }
                                UIPasteboard.general.string = selectedUrls.joined(separator: "\n")
                                alertManager.showAlert(
                                    title: Text(LocalizedStringKey("COPIED_REPOS_TO_CLIPBOARD")),
                                    body: Text("")
                                )
                            }) {
                                Image(systemName: "doc.text")
                            }
                            // Klasik repo[] (base64) disa aktar.
                            Button(action: {
                                let selectedUrls = repos.filter { repoMultiSelection.contains($0.id) }.map { $0.url }
                                UIPasteboard.general.string = reposEncode(reposUrl: selectedUrls)
                                alertManager.showAlert(
                                    title: Text(LocalizedStringKey("COPIED_REPOS_TO_CLIPBOARD")),
                                    body: Text("")
                                )
                            }) {
                                Text("EXPORT")
                            }
                            Button(action: {
                                removeRepos(repoIds: repoMultiSelection)
                            }) {
                                Text("DELETE")
                                    .foregroundColor(.pink)
                            }
                        } else {
                            // Ice aktar: metin / coklu URL / repo[] paketi yapistirilir.
                            NavigationLink(destination: AddSourceView(onDismiss: {
                                updateUI()
                            }, prefillFromClipboard: true)) {
                                Image(systemName: "square.and.arrow.down")
                            }
                            NavigationLink(destination: AddSourceView(onDismiss: {
                                updateUI()
                            })) {
                                Image(systemName: "plus")
                            }
                        }
                    }
                }
                .environment(\.editMode, $editMode)
            } else if badRepos.count > 0 {
                List(badRepos, selection: $failedMultiSelection) { badRepo in
                    BadRepoCell(badRepo: badRepo, removeBadRepos: removeBadRepos)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
                .listStyle(PlainListStyle())
                .background(Color(UIColor.systemGroupedBackground))
                .navigationTitle("BROKEN_REPOS")
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        if editMode == .inactive {
                            Button("EDIT") { editMode = .active }
                        } else {
                            Button("DONE") { editMode = .inactive }
                        }
                    }
                    ToolbarItem(placement: .topBarLeading) {
                        if failedMultiSelection.count == 0 {
                            Button(action: { showFailed.toggle() }) {
                                Image(systemName: "arrow.backward")
                            }
                        }
                    }
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        if failedMultiSelection.count > 0 {
                            Button(action: {
                                let selectedUrls = badRepos.filter { failedMultiSelection.contains($0.id) }.map { $0.url }
                                UIPasteboard.general.string = selectedUrls.joined(separator: "\n")
                                alertManager.showAlert(
                                    title: Text(LocalizedStringKey("COPIED_REPOS_TO_CLIPBOARD")),
                                    body: Text("")
                                )
                            }) {
                                Image(systemName: "doc.text")
                            }
                            Button(action: {
                                removeBadRepos(badRepoIds: failedMultiSelection)
                            }) {
                                Text("DELETE")
                                    .foregroundColor(.pink)
                            }
                        } else {
                            NavigationLink(destination: AddSourceView(onDismiss: {
                                updateUI()
                            }, prefillFromClipboard: true)) {
                                Image(systemName: "square.and.arrow.down")
                            }
                        }
                    }
                }
                .environment(\.editMode, $editMode)
            }
        }
        .navigationViewStyle(.stack)
        .onAppear {
            if !repoManager.hasFetchedRepos {
                repoManager.fetchRepos()
            }
            updateUI()
        }
        .onOpenURL { url in
            if url.absoluteString.hasPrefix("trollapps://add?url=") {
                if let repoURL = url.queryParameters?["url"], !repoURL.isEmpty {
                    let urls = parseSourceURLs(from: repoURL)
                    let existing = Set(repoManager.RepoList.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() })
                    let newUrls = urls.filter { !existing.contains($0.lowercased()) }
                    if urls.isEmpty {
                        alertManager.showAlert(
                            title: Text(LocalizedStringKey("NO_VALID_SOURCES")),
                            body: Text(LocalizedStringKey("BULK_ADD_TOOLTIP"))
                        )
                    } else if newUrls.count != urls.count {
                        alertManager.showAlert(
                            title: Text(LocalizedStringKey("DUPLICATE_REPO")),
                            body: Text(LocalizedStringKey("ALREADY_ON_REPO_LIST"))
                        )
                    } else if newUrls.count > 1 {
                        alertManager.showAlert(
                            title: Text(String(format: NSLocalizedString("CONFIRM_BULK_ADD %d", comment: ""), newUrls.count)),
                            body: Text("BULK_ADD_CONFIRM_TOOLTIP"),
                            showButtons: false
                        )
                        repoManager.addRepos(newUrls, alertManager: alertManager) { added, failed in
                            alertManager.isAlertPresented = false
                            updateUI()
                            alertManager.showAlert(
                                title: Text(LocalizedStringKey("SUCCESS")),
                                body: Text(String(format: NSLocalizedString("ADDED_REPOS_SUMMARY %d %d", comment: ""), added, failed))
                            )
                        }
                    } else {
                        alertManager.showAlert(
                            title: Text(LocalizedStringKey("ADDING_REPO")),
                            body: Text(LocalizedStringKey("PLEASE_WAIT")),
                            showButtons: false
                        )
                        repoManager.addRepos(newUrls, alertManager: alertManager) { _, _ in
                            alertManager.isAlertPresented = false
                            updateUI()
                        }
                    }
                }
            }
        }
        .onChange(of: repoManager.hasFinishedFetchingRepos) { _ in
            updateUI()
        }
    }
    
    func removeRepos(repoIds: Set<UUID>) {
        repoManager.removeRepos(repoIds: repoIds)
        updateUI()
    }
    
    func removeBadRepos(badRepoIds: Set<UUID>) {
        repoManager.removeBadRepos(repoIds: badRepoIds)
        updateUI()
        
        if badRepos.count == 0 {
            showFailed = false
        }
    }
    
    func updateUI() {
        repos = repoManager.ReposData
        badRepos = repoManager.BadRepos
    }
}
