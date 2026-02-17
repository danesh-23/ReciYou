//
//  FeedPostCardView.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-17.
//

import SwiftUI

// MARK: - FeedPostCard

struct FeedPostCardView: View {
    let post: FeedPost
    var onAuthorTapped: ((FeedAuthor) -> Void)? = nil
    var onRecipeTapped: ((FeedRecipeSummary) -> Void)? = nil
    var onPostTapped: ((FeedPost) -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            authorHeader
            postImage
            recipeChip
            captionAndMeta
        }
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
        .contentShape(RoundedRectangle(cornerRadius: 16))
        .onTapGesture {
            onPostTapped?(post)
        }
    }

    private var authorHeader: some View {
        HStack(spacing: 10) {
            AuthorAvatarView(author: post.author)
                .onTapGesture {
                    onAuthorTapped?(post.author)
                }

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(post.author.displayName)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)

                    if post.author.isVerified {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.caption)
                            .foregroundStyle(.blue)
                    }
                }

                Text(post.formattedTimeAgo)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }

    @ViewBuilder
    private var postImage: some View {
        if let imageURL = post.imageURL {
            AsyncImage(url: URL(string: imageURL)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .empty:
                    imagePlaceholder
                case .failure:
                    imagePlaceholder
                @unknown default:
                    imagePlaceholder
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 220)
            .clipped()
        }
    }

    private var imagePlaceholder: some View {
        Rectangle()
            .fill(.quaternary)
            .overlay {
                Image(systemName: "fork.knife")
                    .font(.largeTitle)
                    .foregroundStyle(.tertiary)
            }
    }

    private var recipeChip: some View {
        Button {
            onRecipeTapped?(post.recipe)
        } label: {
            RecipeChipView(recipe: post.recipe)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 14)
        .padding(.top, 12)
    }

    private var captionAndMeta: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let caption = post.caption {
                Text(caption)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .lineLimit(3)
            }

            HStack(spacing: 16) {
                Label("\(post.likes)", systemImage: post.isLikedByCurrentUser ? "heart.fill" : "heart")
                    .font(.caption)
                    .foregroundStyle(post.isLikedByCurrentUser ? .red : .secondary)

                Label("\(post.commentCount)", systemImage: "bubble.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                if !post.tags.isEmpty {
                    Text(post.tags.prefix(2).map { "#\($0)" }.joined(separator: " "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        VStack(spacing: 16) {
            FeedPostCardView(post: .mock)
            FeedPostCardView(post: .mockVegan)
        }
        .padding()
    }
    .background(Color(.systemGroupedBackground))
}
