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
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(.blue.opacity(0.2))
                    .frame(width: 32, height: 32)

                Text("\(instruction.step)")
                    .font(.subheadline)
                    .bold()
                    .foregroundStyle(.blue)
            }

            Text(instruction.text)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
