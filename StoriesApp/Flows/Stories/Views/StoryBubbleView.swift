import SwiftUI

struct StoryBubbleView: View {
    let entry: StoriesFeedViewModel.StoryFeedEntry
    let onTap: () -> Void
    let onAppear: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .strokeBorder(ringStyle, lineWidth: 3)
                        .frame(width: 74, height: 74)

                    RemoteImageView(url: entry.item.content.avatarURL)
                        .frame(width: 64, height: 64)
                        .clipShape(Circle())
                }

                Text(entry.item.content.userName)
                    .font(.caption)
                    .lineLimit(1)
                    .frame(width: 78)
            }
        }
        .buttonStyle(.plain)
        .onAppear(perform: onAppear)
        .accessibilityIdentifier("stories.bubble.\(entry.storyID)")
        .accessibilityValue(entry.item.isSeen ? "seen" : "unseen")
    }

    private var ringStyle: AnyShapeStyle {
        if entry.item.isSeen {
            return AnyShapeStyle(Color.gray.opacity(0.5))
        }

        return AnyShapeStyle(
            AngularGradient(
                gradient: Gradient(colors: [.orange, .pink, .purple, .orange]),
                center: .center
            )
        )
    }
}
