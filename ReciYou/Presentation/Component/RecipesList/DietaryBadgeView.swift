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
            return switch self {
            case .small: .caption2
            case .regular: .caption
            }
        }

        var iconSize: CGFloat {
            return switch self {
            case .small: 10
            case .regular: 12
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
        return switch attribute {
        case .vegetarian, .vegan: .green
        case .glutenFree: .orange
        case .dairyFree: .blue
        case .nutFree: .brown
        case .lowCarb, .keto, .paleo: .purple
        }
    }
}

#Preview("Blue Regular size") {
    DietaryBadgeView(attribute: .dairyFree, size: .regular)
}

#Preview("Blue Small size") {
    DietaryBadgeView(attribute: .dairyFree, size: .regular)
}

#Preview("Green Regular size") {
    DietaryBadgeView(attribute: .vegetarian, size: .regular)
}

#Preview("Green Small size") {
    DietaryBadgeView(attribute: .vegetarian, size: .regular)
}
