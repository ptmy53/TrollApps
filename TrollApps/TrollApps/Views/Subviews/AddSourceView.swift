//
//  AddSourceView.swift
//  TrollApps
//
//  Created by Cleopatra on 2023-12-16.
//

import SwiftUI

struct AddSourceView: View {
    @EnvironmentObject var repoManager: RepositoryManager
    @State var RepoURL = ""
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var alertManager: AlertManager
    @EnvironmentObject var userSettings: UserSettings

    @State private var showBulkConfirm = false
    @State private var pendingURLs: [String] = []
    @State private var isAdding = false

    var onDismiss: () -> Void
    var prefillFromClipboard: Bool = false

    private var parsedURLs: [String] {
        parseSourceURLs(from: RepoURL)
    }

    private var newURLs: [String] {
        let existing = Set(RepoURL_list.map { $0.lowercased() })
        return parsedURLs.filter { !existing.contains($0.lowercased()) }
    }

    private var RepoURL_list: [String] {
        repoManager.RepoList.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    }

    var body: some View {
        VStack(spacing: 0) {
            Form {
                Section(header: Text("ADD_REPOS"), footer: Text("ADD_REPOS_TOOLTIP")) {
                    ZStack(alignment: .topLeading) {
                        TextEditor(text: $RepoURL)
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .keyboardType(userSettings.addRepoKeyboardType)
                            .disableAutocorrection(true)
                            .autocapitalization(.none)
                            .frame(minHeight: 120, maxHeight: 220)
                            .padding(.horizontal, -4)
                        if RepoURL.isEmpty {
                            Text("REPO_URL")
                                .font(.system(size: 15, design: .rounded))
                                .foregroundColor(Color(.placeholderText))
                                .padding(.top, 8)
                                .padding(.leading, 1)
                                .allowsHitTesting(false)
                        }
                    }

                    if newURLs.count > 1 {
                        HStack(spacing: 6) {
                            Image(systemName: "link.badge.plus")
                                .font(.caption)
                                .foregroundColor(Color("AccentColor"))
                            Text(String(format: NSLocalizedString("SOURCES_READY %d", comment: ""), newURLs.count))
                                .font(.caption.weight(.semibold))
                                .foregroundColor(Color("AccentColor"))
                        }
                    }
                }

                Section {
                    Button(action: handleAdd) {
                        HStack {
                            Spacer()
                            Text("ADD_REPOS")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                            Spacer()
                        }
                    }
                    .disabled(newURLs.isEmpty || isAdding)
                    .listRowBackground(Color("AccentColor").opacity(newURLs.isEmpty || isAdding ? 0.25 : 1))
                    .foregroundColor(.white)

                    Button("ADD_REPO_FROM_CLIPBOARD") {
                        if let text = UIPasteboard.general.string, !text.isEmpty {
                            RepoURL = text
                            handleAdd()
                        }
                    }
                    .foregroundColor(Color("AccentColor"))
                } footer: {
                    Text("BULK_ADD_TOOLTIP")
                }
            }
            Spacer()
        }
        .navigationBarTitle("", displayMode: .inline)
        .navigationTitle("IMPORT_SOURCES")
        .onAppear {
            if prefillFromClipboard, RepoURL.isEmpty {
                RepoURL = UIPasteboard.general.string ?? ""
            }
        }
        .alert(isPresented: $showBulkConfirm) {
            Alert(
                title: Text(String(format: NSLocalizedString("CONFIRM_BULK_ADD %d", comment: ""), pendingURLs.count)),
                message: Text("BULK_ADD_CONFIRM_TOOLTIP"),
                primaryButton: .default(Text("YES")) { performAdd(pendingURLs) },
                secondaryButton: .cancel(Text("CANCEL"))
            )
        }
    }

    private func handleAdd() {
        let urls = newURLs
        guard !urls.isEmpty else {
            alertManager.showAlert(
                title: Text(LocalizedStringKey("DUPLICATE_REPO")),
                body: Text(LocalizedStringKey(parsedURLs.isEmpty ? "NO_VALID_SOURCES" : "ALREADY_ON_REPO_LIST"))
            )
            return
        }
        if urls.count == 1 {
            performAdd(urls)
        } else {
            // 20 kaynak yapistirildiginda once "20 kaynak eklenecek" diye sorar,
            // onaylaninca her birini ayri ayri ekler.
            pendingURLs = urls
            showBulkConfirm = true
        }
    }

    private func performAdd(_ urls: [String]) {
        guard !isAdding else { return }
        isAdding = true
        if urls.count > 1 {
            alertManager.showAlert(
                title: Text(LocalizedStringKey("ADDING_REPO")),
                body: Text(LocalizedStringKey("PLEASE_WAIT")),
                showButtons: false
            )
        }
        repoManager.addRepos(urls, alertManager: alertManager) { added, failed in
            isAdding = false
            alertManager.isAlertPresented = false
            RepoURL = ""
            presentationMode.wrappedValue.dismiss()
            onDismiss()
            if urls.count > 1 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    alertManager.showAlert(
                        title: Text(LocalizedStringKey("SUCCESS")),
                        body: Text(String(format: NSLocalizedString("ADDED_REPOS_SUMMARY %d %d", comment: ""), added, failed))
                    )
                }
            }
        }
    }
}
