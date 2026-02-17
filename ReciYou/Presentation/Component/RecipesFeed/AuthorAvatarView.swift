//
//  AuthorAvatarView.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-17.
//

import SwiftUI

// MARK: - AuthorAvatarView

struct AuthorAvatarView: View {
    let author: FeedAuthor

    var body: some View {
        Group {
            if let urlString = author.avatarURL, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        fallbackAvatar
                    }
                }
            } else {
                fallbackAvatar
            }
        }
        .frame(width: 36, height: 36)
        .clipShape(Circle())
        .overlay(Circle().stroke(.quaternary, lineWidth: 1))
    }

    private var fallbackAvatar: some View {
        Circle()
            .fill(.secondary.opacity(0.2))
            .overlay {
                Text(author.displayName.prefix(1).uppercased())
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
            }
    }
}

#Preview {
    AuthorAvatarView(author: .mockChef)
}
