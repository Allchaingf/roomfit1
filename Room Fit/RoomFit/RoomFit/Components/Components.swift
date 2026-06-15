import SwiftUI

// MARK: - Text Field
struct RFTextField: View {
    let label: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(RFFont.caption(.semibold))
                .foregroundColor(.rfTextSecondary)
            TextField(placeholder, text: $text)
                .font(RFFont.callout())
                .foregroundColor(.rfTextPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Color.rfCard)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.rfDivider, lineWidth: 1))
        }
    }
}

// MARK: - Number Field
struct RFNumberField: View {
    let label: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(RFFont.caption(.semibold))
                .foregroundColor(.rfTextSecondary)
            TextField(placeholder, text: $text)
                .keyboardType(.decimalPad)
                .font(RFFont.callout())
                .foregroundColor(.rfTextPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Color.rfCard)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.rfDivider, lineWidth: 1))
        }
    }
}

// MARK: - Text Area
struct RFTextArea: View {
    let label: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(RFFont.caption(.semibold))
                .foregroundColor(.rfTextSecondary)
            ZStack(alignment: .topLeading) {
                TextEditor(text: $text)
                    .font(RFFont.callout())
                    .foregroundColor(.rfTextPrimary)
                    .frame(minHeight: 80)
                    .padding(10)
                    .background(Color.rfCard)
                    .cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.rfDivider, lineWidth: 1))
                if text.isEmpty {
                    Text(placeholder)
                        .font(RFFont.callout())
                        .foregroundColor(.rfTextDisabled)
                        .padding(.horizontal, 14)
                        .padding(.top, 18)
                        .allowsHitTesting(false)
                }
            }
        }
    }
}

// MARK: - Picker Field
struct RFPickerField: View {
    let label: String
    let options: [String]
    @Binding var selected: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(RFFont.caption(.semibold))
                .foregroundColor(.rfTextSecondary)
            Menu {
                ForEach(options, id: \.self) { opt in
                    Button(opt) { selected = opt }
                }
            } label: {
                HStack {
                    Text(selected.isEmpty ? "Select..." : selected)
                        .font(RFFont.callout())
                        .foregroundColor(selected.isEmpty ? .rfTextDisabled : .rfTextPrimary)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 12))
                        .foregroundColor(.rfTextSecondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Color.rfCard)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.rfDivider, lineWidth: 1))
            }
        }
    }
}

// MARK: - Date Field
struct RFDateField: View {
    let label: String
    @Binding var date: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(RFFont.caption(.semibold))
                .foregroundColor(.rfTextSecondary)
            DatePicker("", selection: $date, displayedComponents: [.date])
                .labelsHidden()
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color.rfCard)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.rfDivider, lineWidth: 1))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Stepper Field
struct RFStepperField: View {
    let label: String
    @Binding var value: Int
    let range: ClosedRange<Int>

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(RFFont.caption(.semibold))
                .foregroundColor(.rfTextSecondary)
            HStack {
                Text("\(value)")
                    .font(RFFont.callout())
                    .foregroundColor(.rfTextPrimary)
                Spacer()
                Stepper("", value: $value, in: range)
                    .labelsHidden()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color.rfCard)
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.rfDivider, lineWidth: 1))
        }
    }
}

// MARK: - Slider Field
struct RFSliderField: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let unit: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(RFFont.caption(.semibold))
                    .foregroundColor(.rfTextSecondary)
                Spacer()
                Text("\(Int(value)) \(unit)")
                    .font(RFFont.caption(.semibold))
                    .foregroundColor(.rfAccent)
            }
            Slider(value: $value, in: range, step: 10)
                .accentColor(.rfAccent)
        }
        .padding(12)
        .background(Color.rfCard)
        .cornerRadius(12)
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(RFFont.subheadline(.semibold))
                .foregroundColor(isSelected ? .white : .rfTextSecondary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? Color.rfAccent : Color.rfCard)
                .cornerRadius(20)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(isSelected ? Color.clear : Color.rfDivider, lineWidth: 1))
        }
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Filter Toggle
struct FilterToggle: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(RFFont.subheadline(isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? .rfAccent : .rfTextSecondary)
                .padding(.bottom, 4)
                .overlay(Rectangle().frame(height: 2).foregroundColor(isSelected ? .rfAccent : .clear), alignment: .bottom)
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Save Confirm Toast
struct SaveConfirmToast: View {
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.rfSuccess)
            Text("Saved successfully")
                .font(RFFont.callout(.semibold))
                .foregroundColor(.rfTextPrimary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(Color.rfCard)
        .cornerRadius(14)
        .rfCardShadow()
        .padding(.top, 8)
    }
}
