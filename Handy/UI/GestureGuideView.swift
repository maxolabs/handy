import SwiftUI

struct GestureGuideView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Gesture Guide")
                .font(.headline)
                .padding(.bottom, 12)

            ForEach(ActionMapper.allMappings, id: \.gesture) { mapping in
                HStack(spacing: 12) {
                    Image(systemName: mapping.gesture.icon)
                        .font(.system(size: 20))
                        .frame(width: 32, alignment: .center)
                        .foregroundStyle(.blue)

                    VStack(alignment: .leading, spacing: 1) {
                        Text(mapping.gesture.rawValue)
                            .font(.system(.body, weight: .medium))
                        Text(mapping.action)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()
                }
                .padding(.vertical, 8)

                if mapping.gesture != ActionMapper.allMappings.last?.gesture {
                    Divider()
                }
            }
        }
        .padding(16)
        .frame(width: 260)
    }
}
