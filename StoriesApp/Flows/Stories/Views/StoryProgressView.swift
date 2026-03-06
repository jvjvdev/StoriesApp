import SwiftUI

struct StoryProgressView: View {
    let totalCount: Int
    let currentIndex: Int
    var progressInCurrentSegment: Double = 0

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<max(totalCount, 0), id: \.self) { index in
                if index == currentIndex {
                    GeometryReader { geo in
                        Capsule()
                            .fill(Color.white.opacity(0.35))
                        Capsule()
                            .fill(Color.white)
                            .frame(width: geo.size.width * progressInCurrentSegment)
                    }
                    .frame(height: 3)
                } else {
                    Capsule()
                        .fill(index < currentIndex ? Color.white : Color.white.opacity(0.35))
                        .frame(height: 3)
                }
            }
        }
    }
}
