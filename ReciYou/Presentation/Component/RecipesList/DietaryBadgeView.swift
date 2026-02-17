//
//  DietaryBadgeView.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-15.
//

import SwiftUI

// MARK: - Dietary Badge Component
struct DietaryBadgeView: View {
    let attribute: DietaryAttribute
    var size: BadgeSize = .regular

    enum BadgeSize {
        case small, regular

        var font: Font {
            switch self {
            case .small: return .caption2
            case .regular: return .caption
            }
        }

        var iconSize: CGFloat {
            switch self {
            case .small: return 10
            case .regular: return 12
            }
        }
    }

    var body: some View {
        HStack(spacing: 2) {
            Image(systemName: attribute.icon)
                .font(.system(size: size.iconSize))

            if size == .regular {
                Text(attribute.displayName)
                    .font(size.font)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(badgeColor.opacity(0.2))
        .foregroundStyle(badgeColor)
        .clipShape(Capsule())
    }

    private var badgeColor: Color {
        switch attribute {
        case .vegetarian, .vegan: return .green
        case .glutenFree: return .orange
        case .dairyFree: return .blue
        case .nutFree: return .brown
        case .lowCarb, .keto, .paleo: return .purple
        }
    }
}
