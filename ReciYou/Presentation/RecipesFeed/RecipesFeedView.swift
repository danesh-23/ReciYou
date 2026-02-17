//
//  RecipesFeedView.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-17.
//

import SwiftUI

// MARK: - RecipeFeedView

struct RecipeFeedView: View {
    @State var viewModel: RecipeFeedViewModel

    var body: some View {
        Group {
            switch viewModel.state {
            case .idle:
                Color.clear
                    .task {
                        await viewModel.loadFeed()
                    }

            case .loading:
                loadMoreIndicator

            case .loaded, .loadingMore:
                feedContent

            case .error(let message):
                FeedErrorView(message: message) {
                    Task {
                        await viewModel.retry()
                    }
                }
            }
        }
        .navigationTitle("Recipes Feed")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task {
                        await viewModel.refresh()
                    }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
            }
        }
    }

    private var feedContent: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(viewModel.posts) { post in
                    FeedPostCardView(
                        post: post,
                        onAuthorTapped: {
                            viewModel.navigateToAuthorProfile(for: $0)
                        },
                        onRecipeTapped: {
                            viewModel.navigateToRecipeDetail(for: $0)
                        },
                        onPostTapped: {
                            viewModel.navigateToPostDetail(for: $0)
                        }
                    )
                    .padding(.horizontal)
                    .onAppear {
                        viewModel.loadMoreIfNeeded(for: post)
                    }
                }

                if viewModel.isLoadingMore {
                    loadMoreIndicator
                }
            }
            .padding(.vertical, 12)
        }
        .refreshable {
            await viewModel.refresh()
        }
        .background(Color(.systemGroupedBackground))
    }

    private var loadMoreIndicator: some View {
        HStack {
            ProgressView()
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 20)
        }
    }
}
