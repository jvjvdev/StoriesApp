import Foundation

struct StoryItem: Equatable, Sendable {
    let content: StoryContent
    let isSeen: Bool
    let isLiked: Bool
}
