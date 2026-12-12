import SwiftUI
import WidgetKit

struct SchoolWidgetView: View {
    var entry: MessageEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("School Widget")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(entry.message)
                .font(.body)
                .lineLimit(3)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding()
    }
}
