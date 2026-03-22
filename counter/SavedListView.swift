//
//  SavedListView.swift
//  counter
//

import SwiftUI
import SwiftData

struct SavedListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Counter.savedAt, order: .reverse) private var counters: [Counter]
    @State private var showCreateSheet = false

    private var groupedCounters: [(label: String, counters: [Counter])] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!

        let groups = Dictionary(grouping: counters) { counter in
            calendar.startOfDay(for: counter.savedAt)
        }

        return groups.keys.sorted(by: >).map { day in
            let label: String
            if calendar.isDate(day, inSameDayAs: today) {
                label = "Today — " + day.formatted(.dateTime.month(.abbreviated).day())
            } else if calendar.isDate(day, inSameDayAs: yesterday) {
                label = "Yesterday — " + day.formatted(.dateTime.month(.abbreviated).day())
            } else {
                label = day.formatted(.dateTime.month(.abbreviated).day().year())
            }
            let sorted = groups[day]!.sorted { $0.savedAt > $1.savedAt }
            return (label, sorted)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if counters.isEmpty {
                    emptyState
                } else {
                    list
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Saved")
                        .font(.system(size: 18, weight: .semibold))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showCreateSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 30, height: 30)
                            .background(Color("AccentPurple"), in: Circle())
                    }
                }
            }
            .sheet(isPresented: $showCreateSheet) {
                CreateCounterSheetView { counter in
                    modelContext.insert(counter)
                }
            }
        }
    }

    private var list: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(groupedCounters, id: \.label) { group in
                    Text(group.label.uppercased())
                        .font(.system(size: 11, weight: .medium))
                        .kerning(0.8)
                        .foregroundStyle(.secondary)
                        .padding(.top, 20)
                        .padding(.bottom, 8)

                    ForEach(group.counters) { counter in
                        SavedCounterRowView(counter: counter)
                        Divider()
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray")
                .font(.system(size: 40))
                .foregroundStyle(.tertiary)
            Text("No saved counters")
                .font(.system(size: 16, weight: .medium))
            Text("Save a counter from the Counter tab\nor create one here.")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Saved Counter Row

struct SavedCounterRowView: View {
    let counter: Counter

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(counter.name)
                        .font(.system(size: 14, weight: .medium))
                        .lineLimit(1)
                    if counter.isCompleted {
                        BadgeView(text: "✓ Done", style: .done)
                    } else if counter.maxCount != nil {
                        BadgeView(text: "Goal: \(counter.maxCount!)", style: .goal)
                    }
                }
                Text(rowMetaText)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 5) {
                Text("\(counter.count)")
                    .font(.system(size: 20, weight: .medium).monospacedDigit())
                    .foregroundStyle(counter.isCompleted ? Color("CompletionGreen") : Color("AccentPurple"))

                if counter.maxCount != nil, let fraction = counter.progressFraction {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color("Surface2"))
                            RoundedRectangle(cornerRadius: 3)
                                .fill(counter.isCompleted ? Color("CompletionGreen") : Color("AccentPurple"))
                                .frame(width: geo.size.width * fraction)
                        }
                    }
                    .frame(width: 60, height: 3)
                }
            }
        }
        .padding(.vertical, 12)
    }

    private var rowMetaText: String {
        if counter.isCompleted {
            return "Completed · goal \(counter.maxCount ?? 0)"
        }
        let relative = counter.lastUpdatedAt.formatted(.relative(presentation: .numeric))
        if counter.maxCount != nil {
            return "Updated \(relative) · step +\(counter.stepSize)"
        }
        return "Saved \(relative) · step +\(counter.stepSize)"
    }
}
