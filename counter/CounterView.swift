//
//  CounterView.swift
//  counter
//

import SwiftUI
import SwiftData
import Observation

// MARK: - Counter Session (in-memory state)

@Observable
final class CounterSession {
    var name: String = "Generic counter"
    var count: Int = 0
    var stepSize: Int = 1
    var maxCount: Int? = nil

    var isCustom: Bool { maxCount != nil }

    var isCompleted: Bool {
        guard let max = maxCount else { return false }
        return count >= max
    }

    var progressFraction: Double? {
        guard let max = maxCount, max > 0 else { return nil }
        return min(Double(count) / Double(max), 1.0)
    }

    func tap() {
        guard !isCompleted else { return }
        if let max = maxCount {
            count = min(count + stepSize, max)
        } else {
            count += stepSize
        }
    }

    func reset() {
        count = 0
    }

    func load(from counter: Counter) {
        name = counter.name
        count = counter.count
        stepSize = counter.stepSize
        maxCount = counter.maxCount
    }

    func loadGeneric() {
        name = "Generic counter"
        count = 0
        stepSize = 1
        maxCount = nil
    }
}

// MARK: - Counter View

struct CounterView: View {
    let switchToSaved: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Counter.savedAt, order: .reverse) private var savedCounters: [Counter]

    @State private var session = CounterSession()
    @State private var showSaveSheet = false
    @State private var showCreateSheet = false
    @State private var tapScale: CGFloat = 1.0

    private var recentCounters: [Counter] {
        Array(savedCounters.prefix(5))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    if !recentCounters.isEmpty {
                        recentStrip
                            .padding(.top, 8)
                            .padding(.bottom, 20)
                    }

                    if session.isCompleted {
                        goalReachedState
                    } else {
                        counterDisplay
                        Spacer().frame(height: 24)
                        stepSizeRow
                            .padding(.horizontal, 20)
                        Spacer().frame(height: 28)
                        tapButton
                        Spacer().frame(height: 28)
                        actionRow
                            .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 32)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Counter")
                        .font(.system(size: 18, weight: .semibold))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showCreateSheet = true
                    } label: {
                        Image(systemName: "square.grid.2x2")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.white)
                            .frame(width: 30, height: 30)
                            .background(Color("AccentPurple"), in: Circle())
                    }
                }
            }
            .sheet(isPresented: $showSaveSheet) {
                SaveSheetView(
                    currentCount: session.count,
                    suggestedName: session.name,
                    onSave: { name in
                        let counter = Counter(
                            name: name,
                            count: session.count,
                            stepSize: session.stepSize,
                            maxCount: session.maxCount
                        )
                        modelContext.insert(counter)
                        showSaveSheet = false
                    },
                    onCancel: { showSaveSheet = false }
                )
            }
            .sheet(isPresented: $showCreateSheet) {
                CreateCounterSheetView { counter in
                    modelContext.insert(counter)
                    session.load(from: counter)
                }
            }
        }
    }

    // MARK: - Recent Strip

    private var recentStrip: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("RECENT")
                .font(.system(size: 11, weight: .medium))
                .kerning(0.8)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    // Generic counter chip
                    RecentChipView(
                        chipName: "Generic",
                        chipCount: nil,
                        isActive: !session.isCustom && session.name == "Generic counter"
                    ) {
                        session.loadGeneric()
                    }

                    ForEach(recentCounters) { counter in
                        RecentChipView(
                            chipName: counter.name,
                            chipCount: counter.count,
                            isActive: session.name == counter.name && session.maxCount == counter.maxCount
                        ) {
                            session.load(from: counter)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - Counter Display

    private var counterDisplay: some View {
        VStack(spacing: 6) {
            Text(session.name.uppercased())
                .font(.system(size: 12, weight: .medium))
                .kerning(1.2)
                .foregroundStyle(.secondary)

            Text("\(session.count)")
                .font(.system(size: 88, weight: .light).monospacedDigit())
                .foregroundStyle(session.isCustom ? Color("AccentPurple") : Color.primary)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.3), value: session.count)

            if let max = session.maxCount {
                Text("of \(max) goal")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            } else {
                Text("step +\(session.stepSize)")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }

            if let fraction = session.progressFraction {
                ProgressBarView(fraction: fraction, isCompleted: false)
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Step Size Row

    private var stepSizeRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Step size")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .foregroundColor(.black)
            }
            Spacer()
            HStack(spacing: 10) {
                Button {
                    if session.stepSize > 1 { session.stepSize -= 1 }
                } label: {
                    Text("−")
                }
                .buttonStyle(StepButtonStyle())
                .disabled(session.stepSize <= 1)

                Text("\(session.stepSize)")
                    .font(.system(size: 14, weight: .medium).monospacedDigit())
                    .frame(minWidth: 24, alignment: .center)
                    .foregroundColor(.black)

                Button {
                    session.stepSize += 1
                } label: {
                    Text("+")
                }
                .buttonStyle(StepButtonStyle())
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color("Surface2"), in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - TAP Button

    private var tapButton: some View {
        Button {
            withAnimation(.spring(response: 0.15, dampingFraction: 0.6)) {
                tapScale = 0.92
            }
            session.tap()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.2)) {
                    tapScale = 1.0
                }
            }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: "arrow.down")
                    .font(.system(size: 16, weight: .medium))
                    .opacity(0.7)
                Text("TAP")
                    .font(.system(size: 13, weight: .semibold))
                    .kerning(0.5)
            }
            .foregroundStyle(.black)
            .frame(width: 136, height: 136)
            .background(tapButtonColor, in: Circle())
        }
        .buttonStyle(.plain)
        .scaleEffect(tapScale)
        .disabled(session.isCompleted)
    }

    private var tapButtonColor: Color {
        if session.isCustom {
            return Color("AccentPurple")
        }
        return Color.primary
    }

    // MARK: - Action Row

    private var actionRow: some View {
        HStack(spacing: 10) {
            Button("Reset") {
                withAnimation { session.reset() }
            }
            .buttonStyle(SecondaryButtonStyle())

            Button("Save") {
                showSaveSheet = true
            }
            .buttonStyle(PrimaryButtonStyle(color: Color("AccentPurple")))
        }
    }

    // MARK: - Goal Reached State

    private var goalReachedState: some View {
        VStack(spacing: 16) {
            Spacer().frame(height: 12)

            Text(session.name.uppercased())
                .font(.system(size: 12, weight: .medium))
                .kerning(1.2)
                .foregroundStyle(.secondary)

            Text("\(session.count)")
                .font(.system(size: 88, weight: .light).monospacedDigit())
                .foregroundStyle(Color("CompletionGreen"))
                .contentTransition(.numericText())

            ProgressBarView(fraction: 1.0, isCompleted: true)
                .padding(.horizontal, 20)

            Spacer().frame(height: 8)

            ZStack {
                Circle()
                    .fill(Color("CompletionGreen").opacity(0.12))
                    .frame(width: 80, height: 80)
                Text("✓")
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(Color("CompletionGreen"))
            }

            Text("Goal reached!")
                .font(.system(size: 18, weight: .semibold))

            Text("You hit \(session.count). Counter is now locked.")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Spacer().frame(height: 12)

            VStack(spacing: 10) {
                Button("Reset & start over") {
                    withAnimation { session.reset() }
                }
                .buttonStyle(PrimaryButtonStyle(color: Color("AccentPurple")))

                Button("Go to saved list") {
                    switchToSaved()
                }
                .buttonStyle(SecondaryButtonStyle())
            }
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Recent Chip

struct RecentChipView: View {
    let chipName: String
    let chipCount: Int?
    let isActive: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 2) {
                Text(chipName)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.black)
                    .lineLimit(1)
                if let count = chipCount {
                    Text("\(count)")
                        .font(.system(size: 18, weight: .medium).monospacedDigit())
                        .foregroundStyle(Color("AccentPurple"))
                } else {
                    Text("0")
                        .font(.system(size: 18, weight: .medium).monospacedDigit())
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(minWidth: 80, alignment: .leading)
            .background(
                isActive ? Color("ChipActive") : Color("Surface2"),
                in: RoundedRectangle(cornerRadius: 12)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isActive ? Color("AccentLight") : Color.black.opacity(0.06),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
