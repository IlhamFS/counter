//
//  Styles.swift
//  counter
//

import SwiftUI

// MARK: - Button Styles

struct PrimaryButtonStyle: ButtonStyle {
    let color: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .background(color.opacity(configuration.isPressed ? 0.8 : 1.0), in: Capsule())
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Color.black)
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .background(Color("Surface2").opacity(configuration.isPressed ? 0.7 : 1.0), in: Capsule())
    }
}

struct StepButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(Color.black)
            .frame(width: 28, height: 28)
            .background(Color.white, in: Circle())
            .overlay(Circle().stroke(Color.black.opacity(0.08), lineWidth: 1))
            .opacity(configuration.isPressed ? 0.6 : 1.0)
    }
}

// MARK: - Progress Bar

struct ProgressBarView: View {
    let fraction: Double
    let isCompleted: Bool

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text("Progress")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(fraction * 100))%")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(isCompleted ? Color("CompletionGreen") : Color("AccentPurple"))
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color("Surface2"))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(isCompleted ? Color("CompletionGreen") : Color("AccentPurple"))
                        .frame(width: geo.size.width * fraction)
                        .animation(.easeInOut(duration: 0.3), value: fraction)
                }
            }
            .frame(height: 6)
        }
    }
}

// MARK: - Badge

enum BadgeStyle {
    case goal, done
}

struct BadgeView: View {
    let text: String
    let style: BadgeStyle

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .medium))
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(
                style == .done ? Color("BadgeDoneBg") : Color("BadgeGoalBg"),
                in: Capsule()
            )
            .foregroundStyle(style == .done ? Color("CompletionGreen") : Color("AccentPurple"))
    }
}
