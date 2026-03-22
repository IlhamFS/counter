//
//  Counter.swift
//  counter
//

import Foundation
import SwiftData

@Model
final class Counter {
    var id: UUID
    var name: String
    var count: Int
    var stepSize: Int
    var maxCount: Int?
    var savedAt: Date
    var lastUpdatedAt: Date

    var isCompleted: Bool {
        guard let max = maxCount else { return false }
        return count >= max
    }

    var progressFraction: Double? {
        guard let max = maxCount, max > 0 else { return nil }
        return min(Double(count) / Double(max), 1.0)
    }

    init(
        name: String,
        count: Int = 0,
        stepSize: Int = 1,
        maxCount: Int? = nil,
        savedAt: Date = Date()
    ) {
        self.id = UUID()
        self.name = name
        self.count = count
        self.stepSize = stepSize
        self.maxCount = maxCount
        self.savedAt = savedAt
        self.lastUpdatedAt = savedAt
    }
}
