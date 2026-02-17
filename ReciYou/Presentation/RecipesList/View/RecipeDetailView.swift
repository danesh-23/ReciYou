//
//  RecipeDetailView.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-14.
//

import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe
    @State private var selectedTab: DetailTab = .ingredients

    enum DetailTab: String, CaseIterable {
        case ingredients = "Ingredients"
        case instructions = "Instructions"
        case info = "Info"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerSection

                // Tabs
                Picker("Detail", selection: $selectedTab) {
                    ForEach(DetailTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)

                // Content based on selected tab
                Group {
                    switch selectedTab {
                    case .ingredients:
                        ingredientsSection
                    case .instructions:
                        instructionsSection
                    case .info:
                        infoSection
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 16)
        }
        .navigationTitle(recipe.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(spacing: 12) {
            AsyncImage(url: recipe.imageURL.flatMap { URL(string: $0) }) { phase in
                switch phase {
                case .empty: loadingPlaceholder
                case .success(let image): image.resizable()
                case .failure: errorPlaceholder
                @unknown default: errorPlaceholder
                }
            }
            .frame(maxWidth: .infinity, maxHeight: 300, alignment: .center)
            .aspectRatio(1, contentMode: .fill)
            .clipShape(RoundedRectangle(cornerRadius: 12))


            VStack(alignment: .leading, spacing: 8) {
                Text(recipe.title)
                    .font(.title)
                    .bold()

                Text(recipe.description)
                    .font(.body)
                    .foregroundStyle(.secondary)

                // Quick stats
                HStack(spacing: 20) {
                    Label("\(recipe.servings) servings", systemImage: "person.2")

                    if let totalTime = recipe.totalTime {
                        Label("\(totalTime) min", systemImage: "clock")
                    }
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)

                // Dietary badges
                if !recipe.dietaryAttributes.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(recipe.dietaryAttributes, id: \.self) { attribute in
                                DietaryBadgeView(attribute: attribute)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Ingredients Section

    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ingredients")
                .font(.title2)
                .bold()

            VStack(alignment: .leading, spacing: 8) {
                ForEach(recipe.ingredients) { ingredient in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 6))
                            .foregroundStyle(.secondary)
                            .padding(.top, 6)

                        Text(ingredient.displayText)
                            .font(.body)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Instructions Section

    private var instructionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Instructions")
                .font(.title2)
                .bold()

            VStack(alignment: .leading, spacing: 16) {
                ForEach(recipe.instructions) { instruction in
                    InstructionRowView(instruction: instruction)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Info Section

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recipe Information")
                .font(.title2)
                .bold()

            VStack(alignment: .leading, spacing: 12) {
                InfoRowView(label: "Servings", value: "\(recipe.servings)")

                if let prepTime = recipe.prepTime {
                    InfoRowView(label: "Prep Time", value: "\(prepTime) minutes")
                }

                if let cookTime = recipe.cookTime {
                    InfoRowView(label: "Cook Time", value: "\(cookTime) minutes")
                }

                if let totalTime = recipe.totalTime {
                    InfoRowView(label: "Total Time", value: "\(totalTime) minutes")
                }

                if !recipe.dietaryAttributes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Dietary Information")
                            .font(.subheadline)
                            .bold()

                        ForEach(recipe.dietaryAttributes, id: \.self) { attribute in
                            HStack {
                                Image(systemName: attribute.icon)
                                    .foregroundStyle(.green)
                                Text(attribute.displayName)
                            }
                            .font(.body)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension RecipeDetailView {
    private var loadingPlaceholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(.red)
            ProgressView()
                .tint(.white)
        }
    }

    private var errorPlaceholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(.green)
            Image(systemName: "photo")
                .font(.system(size: 40))
                .foregroundStyle(.gray.opacity(0.6))
        }
    }
}

// MARK: - Previews

#Preview("Recipe Detail") {
    RecipeDetailView(recipe: .mock)
}

#Preview("Vegan Recipe") {
    RecipeDetailView(recipe: .mockVegan)
}
