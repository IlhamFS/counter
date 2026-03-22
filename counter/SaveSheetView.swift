//
//  SaveSheetView.swift
//  counter
//

import SwiftUI

struct SaveSheetView: View {
    let currentCount: Int
    let suggestedName: String
    let onSave: (String) -> Void
    let onCancel: () -> Void

    @State private var name: String
    @FocusState private var nameFieldFocused: Bool

    init(
        currentCount: Int,
        suggestedName: String,
        onSave: @escaping (String) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.currentCount = currentCount
        self.suggestedName = suggestedName
        self.onSave = onSave
        self.onCancel = onCancel
        _name = State(initialValue: suggestedName == "Generic counter" ? "" : suggestedName)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Sheet handle
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.black.opacity(0.12))
                .frame(width: 36, height: 4)
                .frame(maxWidth: .infinity)
                .padding(.top, 12)
                .padding(.bottom, 16)

            Text("Save counter")
                .font(.system(size: 16, weight: .semibold))
                .padding(.bottom, 20)

            Text("COUNTER NAME")
                .font(.system(size: 11, weight: .medium))
                .kerning(0.7)
                .foregroundStyle(.secondary)
                .padding(.bottom, 6)

            TextField("e.g. Push-up challenge", text: $name)
                .font(.system(size: 14))
                .padding(.horizontal, 12)
                .frame(height: 42)
                .background(Color("Surface2"), in: RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(nameFieldFocused ? Color("AccentPurple") : Color.clear, lineWidth: 1.5)
                )
                .focused($nameFieldFocused)
                .padding(.bottom, 20)

            Button("Save — \(currentCount) counts") {
                onSave(name.trimmingCharacters(in: .whitespaces).isEmpty ? "Untitled" : name)
            }
            .buttonStyle(PrimaryButtonStyle(color: Color("AccentPurple")))

            Button("Cancel", action: onCancel)
                .buttonStyle(SecondaryButtonStyle())
                .padding(.top, 10)

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 28)
        .onAppear { nameFieldFocused = true }
        .presentationDetents([.height(300)])
        .presentationDragIndicator(.hidden)
    }
}
