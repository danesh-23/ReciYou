//
//  InstructionRow.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-15.
//

import SwiftUI

struct InstructionRowView: View {
    let instruction: Instruction

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
                Text("\(instruction.step)")
                    .font(.subheadline)
                    .bold()
                    .foregroundStyle(.blue)
                    .padding()
                    .overlay(.blue.opacity(0.2), in: .circle)

            Text(instruction.text)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

#Preview("Single line") {
    InstructionRowView(instruction: .init(step: 3, text: "Add 123 litres of milk"))
}

#Preview("Multi line") {
    InstructionRowView(instruction: .init(step: 3, text: "Add more and more and more and more and moreeeeeeeeee litres of milk"))
}
