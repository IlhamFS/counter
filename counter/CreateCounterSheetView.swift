//
//  CreateCounterSheetView.swift
//  counter
//

import SwiftUI

struct CreateCounterSheetView: View {
    let onCreate: (Counter) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var maxCountText: String = ""
    @State private var stepSizeText: String = "1"
    @FocusState private var focusedField: Field?

    enum Field { case name, maxCount, stepSize }

    private var maxCountValue: Int? {
        guard let v = Int(maxCountText), v > 0 else { return nil }
        return v
    }

    private var stepSizeValue: Int {
        max(1, Int(stepSizeText) ?? 1)
    }

    private var previewText: String {
        if let max = maxCountValue {
            return "Count from 0 to \(max), +\(stepSizeValue) each tap"
        } else {
            return "Count from 0 without a goal, +\(stepSizeValue) each tap"
        }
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

            Text("Create custom counter")
                .font(.system(size: 16, weight: .semibold))
                .padding(.bottom, 20)

            // Name field
            fieldLabel("COUNTER NAME")
            TextField("e.g. Push-up challenge", text: $name)
                .font(.system(size: 14))
                .padding(.horizontal, 12)
                .frame(height: 42)
                .background(Color("Surface2"), in: RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(focusedField == .name ? Color("AccentPurple") : Color.clear, lineWidth: 1.5)
                )
                .focused($focusedField, equals: .name)
                .padding(.bottom, 14)

            // Max count + step size
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 6) {
                    fieldLabel("MAX COUNT")
                    TextField("e.g. 100", text: $maxCountText)
                        .font(.system(size: 14))
                        .keyboardType(.numberPad)
                        .padding(.horizontal, 12)
                        .frame(height: 42)
                        .background(Color("Surface2"), in: RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(focusedField == .maxCount ? Color("AccentPurple") : Color.clear, lineWidth: 1.5)
                        )
                        .focused($focusedField, equals: .maxCount)
                }

                VStack(alignment: .leading, spacing: 6) {
                    fieldLabel("STEP SIZE")
                    TextField("1", text: $stepSizeText)
                        .font(.system(size: 14))
                        .keyboardType(.numberPad)
                        .padding(.horizontal, 12)
                        .frame(height: 42)
                        .background(Color("Surface2"), in: RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(focusedField == .stepSize ? Color("AccentPurple") : Color.clear, lineWidth: 1.5)
                        )
                        .focused($focusedField, equals: .stepSize)
                }
            }
            .padding(.bottom, 14)

            // Live preview
            VStack(alignment: .leading, spacing: 4) {
                Text("Preview")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Text(previewText)
                    .font(.system(size: 13))
                    .animation(.easeInOut(duration: 0.2), value: previewText)
            }
            .padding(EdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color("Surface2"), in: RoundedRectangle(cornerRadius: 10))
            .padding(.bottom, 20)

            Button("Create counter") {
                let counter = Counter(
                    name: name.trimmingCharacters(in: .whitespaces).isEmpty ? "Custom counter" : name,
                    count: 0,
                    stepSize: stepSizeValue,
                    maxCount: maxCountValue
                )
                onCreate(counter)
                dismiss()
            }
            .buttonStyle(PrimaryButtonStyle(color: Color("AccentPurple")))

            Button("Cancel") { dismiss() }
                .buttonStyle(SecondaryButtonStyle())
                .padding(.top, 10)

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 28)
        .presentationDetents([.height(460)])
        .presentationDragIndicator(.hidden)
    }

    @ViewBuilder
    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .medium))
            .kerning(0.7)
            .foregroundStyle(.secondary)
            .padding(.bottom, 6)
    }
}
