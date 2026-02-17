//
//  RecipesListView.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-14.
//

import SwiftUI

struct RecipesListView: View {
    @State private var viewModel: RecipeListViewModel
    @State private var showFilters = false
    @State private var isSearchFocused = false

    init(viewModel: RecipeListViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        ZStack {
            switch viewModel.state {
            case .idle,
                    .loading where viewModel.recipes.isEmpty: loadingView

            case .loaded where viewModel.recipes.isEmpty: emptyStateView

            case .loaded, .loading: recipeGridView

            case .error(let message): errorView(message: message)
            }
        }
        .searchable(
            text: $viewModel.searchCriteria.query,
            isPresented: $isSearchFocused,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search recipes / ingredients"
        )
        .onChange(of: viewModel.searchCriteria.query) { _, newValue in
            viewModel.updateSearchQuery(newValue)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                filterButton
            }
        }
        .navigationTitle("Recipes List")
        .toolbarTitleDisplayMode(.inline)
        .sheet(isPresented: $showFilters) {
            FilterView(viewModel: viewModel)
        }
        .task {
            if case .idle = viewModel.state {
                await viewModel.loadRecipes()
            }
        }

    }

    // MARK: - Subviews

    private var recipeGridView: some View {
        ScrollView {
            if viewModel.hasActiveFilters {
                activeFiltersFooter
            }

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), alignment: .top),
                    GridItem(.flexible(), alignment: .top)
                ],
                spacing: 16
            ) {
                ForEach(viewModel.recipes) { recipe in
                    RecipeCardView(recipe: recipe)
                        .onTapGesture {
                            viewModel.navigateToRecipeDetails(for: recipe)
                        }
                }
            }
        }
        .overlay(alignment: .bottom) {
            if viewModel.isLoading {
                ProgressView()
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private var activeFiltersFooter: some View {
        VStack(spacing: 8) {
            Text("\(viewModel.recipes.count) recipe\(viewModel.recipes.count == 1 ? "" : "s") found")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button(action: { viewModel.clearFilters() }) {
                Label("Clear Filters", systemImage: "xmark.circle.fill")
                    .font(.subheadline)
            }
            .buttonStyle(.bordered)
        }
    }

    private var filterButton: some View {
        Button(action: {
            showFilters = true
        }) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "line.3.horizontal.decrease.circle")
                    .font(.title3)

                if viewModel.hasActiveFilters {
                    Circle()
                        .fill(.red)
                        .frame(width: 8, height: 8)
                        .offset(x: 2, y: -2)
                }
            }
        }
    }

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Loading recipes...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("No Recipes Found", systemImage: "magnifyingglass")
        } description: {
            if viewModel.hasActiveFilters {
                Text("Try adjusting your filters")
            } else {
                Text("No recipes available")
            }
        } actions: {
            if viewModel.hasActiveFilters {
                Button("Clear Filters") {
                    viewModel.clearFilters()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    private func errorView(message: String) -> some View {
        ContentUnavailableView {
            Label("Error Loading Recipes", systemImage: "exclamationmark.triangle")
        } description: {
            Text(message)
        } actions: {
            Button("Retry") {
                Task {
                    await viewModel.retry()
                }
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

// MARK: - Previews
#Preview("Recipe List") {
    RecipesListView(
        viewModel: RecipeListViewModel(
            repository: MockRecipesListRepository(recipesToReturn: [.mock, .mockVegan]), navigationService: MockNavigationService()
        )
    )
}

#Preview("Loading State") {
    RecipesListView(
        viewModel: {
            let vm = RecipeListViewModel(repository: MockRecipesListRepository(), navigationService: MockNavigationService())
            return vm
        }()
    )
}

#Preview("Empty State") {
    RecipesListView(
        viewModel: {
            let vm = RecipeListViewModel(repository: MockRecipesListRepository(recipesToReturn: []), navigationService: MockNavigationService())
            Task {
                await vm.loadRecipes()
            }
            return vm
        }()
    )
}
