//
//  RepoCell.swift
//  TrollApps
//
//  Created by Cleopatra on 2023-12-16.
//

import SwiftUI
import Kingfisher

struct RepoCell: View {
    @EnvironmentObject var userSettings: UserSettings
    
    let repo : RepoMemory
    let removeRepos: (Set<UUID>) -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            let iconSize : CGFloat = userSettings.compactRepoView ? 38 : 50
            
            Group {
                if let iconURL = repo.data.iconURL, !iconURL.isEmpty,
                   let url = URL(string: iconURL) {
                    KFImage(url)
                        .setProcessor(DownsamplingImageProcessor(size: CGSize(width: 120, height: 120)))
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                } else {
                    Image("MissingRepo")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                }
            }
            .frame(width: iconSize, height: iconSize)
            .clipShape(RoundedRectangle(cornerRadius: iconSize * 0.23, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: iconSize * 0.23, style: .continuous)
                    .stroke(Color.primary.opacity(0.06), lineWidth: 0.5)
            )
            
            VStack(alignment: .leading, spacing: 3) {
                Text(repo.data.name ?? "UNNAMED_REPO")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                if !userSettings.compactRepoView {
                    CollapsibleText(text: repo.url, isExpanded: .constant(false), maxLines: 2)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer(minLength: 6)
            
            Text("\(repo.data.apps.count)")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(Color("AccentColor"))
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(
                    Capsule().fill(Color("AccentColor").opacity(0.12))
                )
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
        )
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .listRowBackground(Color.clear)
        .background(
            NavigationLink("", destination: SourceView(repo: repo.data))
                .opacity(0)
        )
        // Yanliga gibi kaydirip silme ozelligi kaldirildi; silme yalnizca
        // bilincli olarak "Edit" veya uzun basma menusu ile yapilir.
        .contextMenu {
            Button(action: {
                UIPasteboard.general.string = repo.url
            }) {
                Label("COPY_REPO_URL", systemImage: "doc.on.doc")
            }
            Button(action: {
                UIPasteboard.general.string = reposEncode(reposUrl: [repo.url])
            }) {
                Label("COPY_REPO_BASE_URL", systemImage: "link")
            }
            Button(action: {
                removeRepos([repo.id])
            }) {
                Label("DELETE_REPO", systemImage: "trash")
            }
        }
    }
}
