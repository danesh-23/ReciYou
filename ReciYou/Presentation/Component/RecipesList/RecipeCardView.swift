//
//  RecipeCard.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-15.
//

import SwiftUI

// MARK: - Recipe Card Component
struct RecipeCardView: View {
    let recipe: Recipe

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AsyncImage(url: recipe.imageURL.flatMap { URL(string: $0) }) { phase in
                switch phase {
                case .empty: loadingPlaceholder
                case .success(let image): image.resizable().scaledToFill()
                case .failure: errorPlaceholder
                @unknown default: errorPlaceholder
                }
            }
            .frame(width: 150, height: 150)
            .aspectRatio(1, contentMode: .fill)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text(recipe.title)
                    .font(.headline)

                Text("\(recipe.servings) servings")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let totalTime = recipe.totalTime {
                    Label("\(totalTime) min", systemImage: "clock")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                // Dietary badges
                if !recipe.dietaryAttributes.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(recipe.dietaryAttributes.prefix(3), id: \.self) { attribute in
                                DietaryBadgeView(attribute: attribute, size: .small)
                            }
                        }
                    }
                }
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .primary.opacity(0.2), radius: 4, y: 2)
    }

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

#Preview {
    RecipeCardView(recipe: .mock)
}
