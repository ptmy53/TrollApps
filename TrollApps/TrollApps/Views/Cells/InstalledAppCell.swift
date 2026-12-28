//
//  InstalledAppCell.swift
//  TrollApps
//
//  Created by Cleopatra on 2023-12-16.
//

import SwiftUI

struct InstalledAppCell: View {
    let app : BundledApp
    let refreshApps: () -> Void

    @EnvironmentObject var alertManager: AlertManager

    var body: some View {
        HStack(alignment: .top) {
            Image(uiImage: app.icon)
                .resizable()
                .frame(width: 50, height: 50)
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                .padding(.trailing, 10)
            VStack(alignment: .leading, spacing: 2) {
                Text(app.name)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                Text(app.id)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                CollapsibleText(text: app.version , isExpanded: .constant(false), maxLines: 1)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
                                    
            let isMainBundle : Bool = app.id == Bundle.main.bundleIdentifier
            Button("OPEN") {
                if app.id != Bundle.main.bundleIdentifier {
                    OpenApp(app.id)
                }
            }
            .buttonStyle(AppStoreStyle(type: "gray", dissabled: isMainBundle))
            .disabled(isMainBundle)
            
        }
        .frame(maxWidth: .infinity)
        // Modern kart gorunumu: yuvarlak, surekli kose, sistem arka plan rengi.
        .padding(.init(top: 10, leading: 15, bottom: 10, trailing: 15))
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
        )
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .listRowBackground(Color.clear)
        .contextMenu
        {
            if(app.id != "com.opa334.TrollStore" && app.id != Bundle.main.bundleIdentifier) {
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
                }, label:
                {
                    Text("UNINSTALL_APP")
                })
            } else {
                Button("UNINSTALL_APP") {} .disabled(true)
            }
        }
    }
}
