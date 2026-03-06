import Foundation

extension StoriesFeedViewModel {
    struct StoryContent: Identifiable, Equatable, Sendable {
        let id: String
        let userName: String
        let avatarURL: URL
        let mediaURLs: [URL]
        let timestamp: Date
    }

    struct StoryFeedEntry: Identifiable, Equatable, Sendable {
        let id: String
        let storyID: String
        let pageIndex: Int
        let item: StoryItem

        static func makeID(pageIndex: Int, storyID: String, storyOffset: Int, slideIndex: Int) -> String {
            "page-\(pageIndex)-story-\(storyID)-offset-\(storyOffset)-slide-\(slideIndex)"
        }
    }

    struct StoryItem: Equatable, Sendable {
        let content: StoryContent
        let mediaURL: URL
        let isSeen: Bool
        let isLiked: Bool
    }

    struct StoryUserState: Codable, Equatable, Sendable {
        let storyID: String
        var isSeen: Bool
        var isLiked: Bool
        var lastSeenAt: Date?
    }
}


