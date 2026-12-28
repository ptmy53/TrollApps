//
//  InstalledAppCell.swift
//  TrollApps
//
//  Created by Cleopatra on 2023-12-16.
//

import SwiftUI

struct InstalledAppCell: View {
    let app : BundledApp
    var storeInfo: AppStoreInfo? = nil
    let refreshApps: () -> Void

    @EnvironmentObject var alertManager: AlertManager
    @Environment(\.openURL) private var openURL

    // App Store'daki surum, kurulu surumden yeni mi?
    private var storeUpdateVersion: String? {
        guard let info = storeInfo, !info.version.isEmpty, info.version != "?" else { return nil }
        return compareVersions(info.version, app.version) ? info.version : nil
    }

    private var storeChecked: Bool {
        guard let info = storeInfo else { return false }
        return !info.version.isEmpty && info.version != "?"
    }

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(uiImage: app.icon)
                .resizable()
                .frame(width: 50, height: 50)
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .stroke(Color.primary.opacity(0.07), lineWidth: 0.5)
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(app.name)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                Text(app.id)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    // Kurulu surum rozeti
                    Text(app.version)
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(Color("AccentColor"))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color("AccentColor").opacity(0.12)))

                    if let updateVersion = storeUpdateVersion {
                        Text(String(format: NSLocalizedString("APP_STORE_UPDATE %@", comment: ""), updateVersion))
                            .font(.caption2.weight(.bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.green))
                    } else if storeChecked {
                        HStack(spacing: 3) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.caption2)
                            Text(storeInfo?.version == "" ? NSLocalizedString("NOT_ON_APP_STORE", comment: "") : NSLocalizedString("APP_STORE_UP_TO_DATE", comment: ""))
                                .font(.caption2.weight(.medium))
                        }
                        .foregroundColor(.secondary)
                    } else if app.isTrollStore == false {
                        Text("CHECKING_APP_STORE")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            Spacer(minLength: 6)

            trailingButton
        }
        .frame(maxWidth: .infinity)
        .padding(.init(top: 11, leading: 12, bottom: 11, trailing: 12))
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
        )
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .listRowBackground(Color.clear)
        .contextMenu {
            if let updateVersion = storeUpdateVersion, let urlString = storeInfo?.trackViewUrl, let url = URL(string: urlString) {
                Button(action: { openURL(url) }) {
                    Label(String(format: NSLocalizedString("APP_STORE_UPDATE %@", comment: ""), updateVersion), systemImage: "arrow.down.circle")
                }
            }
            if app.id != "com.opa334.TrollStore" && app.id != Bundle.main.bundleIdentifier {
                Button(action: {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: {
                        let uninstallIPAStatus = UninstallIPA(app.id)
                        
                        if(!uninstallIPAStatus.error) {
                            alertManager.showAlert(
                                title: Text(LocalizedStringKey("UNINSTALLED_APP \(app.name)")),
                                body: Text(LocalizedStringKey(""))
                            )
                            
                            refreshApps()
                        } else {
                            alertManager.showAlert(
                                title: Text(LocalizedStringKey(uninstallIPAStatus.message?.title ?? "")),
                                body: Text(LocalizedStringKey(uninstallIPAStatus.message?.body ?? ""))
                            )
                        }
                    })
                }, label: {
                    Text("UNINSTALL_APP")
                })
            } else {
                Button("UNINSTALL_APP") {} .disabled(true)
            }
        }
    }

    @ViewBuilder
    private var trailingButton: some View {
        let isMainBundle: Bool = app.id == Bundle.main.bundleIdentifier
        if storeUpdateVersion != nil, let urlString = storeInfo?.trackViewUrl, let url = URL(string: urlString) {
            // TrollStore disi uygulama icin guncelleme App Store'dan yapilir.
            Button("UPDATE") {
                openURL(url)
            }
            .buttonStyle(AppStoreStyle(type: "blue", dissabled: false))
        } else {
            Button("OPEN") {
                if !isMainBundle {
                    OpenApp(app.id)
                }
            }
            .buttonStyle(AppStoreStyle(type: "gray", dissabled: isMainBundle))
            .disabled(isMainBundle)
        }
    }
}
