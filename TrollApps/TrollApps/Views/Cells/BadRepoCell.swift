//
//  BadRepoCell.swift
//  TrollApps
//
//  Created by Cleopatra on 2023-12-16.
//

import SwiftUI

struct BadRepoCell: View {
    @EnvironmentObject var userSettings: UserSettings
    
    let badRepo : BadRepoMemory
    let removeBadRepos: (Set<UUID>) -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            let iconSize : CGFloat = userSettings.compactRepoView ? 38 : 50
            
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: iconSize * 0.45))
                .foregroundColor(.pink)
                .frame(width: iconSize, height: iconSize)
                .background(
                    RoundedRectangle(cornerRadius: iconSize * 0.23, style: .continuous)
                        .fill(Color.pink.opacity(0.12))
                )
            VStack(alignment: .leading, spacing: 3) {
                Text("UNABLE_TO_LOAD_REPO")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(.primary)
                if !userSettings.compactRepoView {
                    CollapsibleText(text: badRepo.url, isExpanded: .constant(false), maxLines: 2)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            Spacer()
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
        .contextMenu {
            Button(action: {
                UIPasteboard.general.string = badRepo.url
            }) {
                Label("COPY_REPO_URL", systemImage: "doc.on.doc")
            }
            Button(action: {
                UIPasteboard.general.string = reposEncode(reposUrl: [badRepo.url])
            }) {
                Label("COPY_REPO_BASE_URL", systemImage: "link")
            }
            Button(action: {
                removeBadRepos([badRepo.id])
            }) {
                Label("DELETE_REPO", systemImage: "trash")
            }
        }
    }
}
