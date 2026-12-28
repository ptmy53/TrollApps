//
//  AppCell.swift
//  TrollApps
//
//  Created by Cleopatra on 2023-12-16.
//

import SwiftUI
import Foundation
import Kingfisher

struct AppCell: View {
    let app : Application
    let showFullMode: Bool
    var repoName: String? = nil
    
    var body: some View {
        let compatibleIndex = compatibleVersionIndex(app.versions, appMinOSVersion: app.minOSVersion, appMaxOSVersion: app.maxOSVersion)
        let displayIndex = compatibleIndex ?? 0
        let hasDisplayVersion = app.versions?.indices.contains(displayIndex) ?? false
        let version = (hasDisplayVersion ? (app.versions?[displayIndex].version ?? "") : "")
        let devName = (app.developerName ?? "")
        
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Group {
                    if !app.iconURL.isEmpty, let url = URL(string: app.iconURL) {
                        KFImage(url)
                            .setProcessor(DownsamplingImageProcessor(size: CGSize(width: 120, height: 120)))
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } else {
                        Image("MissingApp")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    }
                }
                .frame(width: 52, height: 52)
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .stroke(Color.primary.opacity(0.07), lineWidth: 0.5)
                )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(app.name)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    if let repoName = repoName, !repoName.isEmpty {
                        HStack(spacing: 3) {
                            Image(systemName: "shippingbox.fill")
                                .font(.system(size: 9))
                            Text(repoName)
                                .font(.caption2.weight(.medium))
                                .lineLimit(1)
                        }
                        .foregroundColor(Color("AccentColor"))
                    }
                    if !devName.isEmpty {
                        CollapsibleText(text: devName, isExpanded: .constant(false), maxLines: 1)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    if !version.isEmpty {
                        Text(version)
                            .font(.caption2.weight(.medium))
                            .foregroundColor(Color("AccentColor"))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color("AccentColor").opacity(0.12)))
                    }
                }
                Spacer(minLength: 6)
                DynamicInstallButton(appDetails: app, selectedVersionIndex: compatibleIndex ?? 0, buttonStyle: "Main")
            }
            
            if showFullMode {
                let screenshots = app.screenshotURLs ?? []
                if !screenshots.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(screenshots.indices, id: \.self) { index in
                                if let url = URL(string: screenshots[index]) {
                                    KFImage(url)
                                        .setProcessor(DownsamplingImageProcessor(size: CGSize(width: 500, height: 500)))
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: 160, height: 250)
                                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                }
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
        .contextMenu {
            Button(action: {
                HiddenAppsManager.shared.hide(name: app.name, bundleId: app.bundleIdentifier)
            }) {
                Label("HIDE_APP", systemImage: "eye.slash")
            }
        }
        .background(
            NavigationLink("", destination: AppDetailsView(appDetails: app))
                .opacity(0)
        )
    }
}
