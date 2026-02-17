//
//  Instruction.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-15.
//

import Foundation

// MARK: - Instruction
struct Instruction: Codable, Hashable, Identifiable, Sendable {
    let id: UUID
    let step: Int
    let text: String

    init(id: UUID = UUID(), step: Int, text: String) {
        self.id = id
        self.step = step
        self.text = text
    }
}
