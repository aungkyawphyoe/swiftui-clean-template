import SwiftUI

struct SegmentedPickerView<Option: Hashable>: View where Option: RawRepresentable, Option.RawValue == String {
    @Binding var selection: Option
    let options: [Option]

    var body: some View {
        Picker("Selection", selection: $selection) {
            ForEach(options, id: \.self) { option in
                Text(option.rawValue.capitalized)
                    .tag(option)
            }
        }
        .pickerStyle(.segmented)
    }
}

// MARK: - Type-erased Options

struct SimpleSegmentedPicker: View {
    @Binding var selection: String
    let options: [String]

    var body: some View {
        Picker("Selection", selection: $selection) {
            ForEach(options, id: \.self) { option in
                Text(option).tag(option)
            }
        }
        .pickerStyle(.segmented)
    }
}

#Preview(traits: .sizeThatFitsLayout) {
    struct Preview: View {
        @State var selection = "Day"
        var body: some View {
            SimpleSegmentedPicker(selection: $selection, options: ["Day", "Week", "Month"])
                .padding()
        }
    }
    return Preview()
}
