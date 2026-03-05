import SwiftUI

struct StoryProgressView: View {
    let totalCount: Int
    let currentIndex: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<max(totalCount, 0), id: \.self) { index in
                Capsule()
                    .fill(index <= currentIndex ? Color.white : Color.white.opacity(0.35))
                    .frame(height: 3)
            }
        }
    }
}
