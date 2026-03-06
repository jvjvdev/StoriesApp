import Foundation

extension StoriesFeedViewModel {
    struct StoryUserState: Codable, Equatable, Sendable {
        let storyID: String
        var isSeen: Bool
        var isLiked: Bool
        var lastSeenAt: Date?
    }
}
