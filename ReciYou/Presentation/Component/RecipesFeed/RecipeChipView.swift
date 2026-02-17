//
//  RecipesChipView.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-17.
//

import SwiftUI

// MARK: - RecipeChipView

struct RecipeChipView: View {
    let recipe: FeedRecipeSummary

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "fork.knife.circle.fill")
                .font(.caption)
                .foregroundStyle(.orange)

            VStack(alignment: .leading, spacing: 1) {
                Text(recipe.title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    if let totalTime = recipe.totalTime {
                        Label("\(totalTime) min", systemImage: "clock")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    if let difficulty = recipe.difficulty {
                        Text(difficulty.capitalized)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(.orange.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(.orange.opacity(0.2), lineWidth: 1)
        )
    }
}

#Preview {
    RecipeChipView(recipe: .mockVegan)
}
