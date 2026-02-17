//
//  InfoRow.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-15.
//

import SwiftUI

struct InfoRowView: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(value)
                .font(.body)
                .bold()
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    InfoRowView(label: "Info label", value: "Now, gimme its value")
}
