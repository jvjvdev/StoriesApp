import Foundation

extension StoriesFeedViewModel {
    struct StoryContent: Identifiable, Equatable, Sendable {
        let id: String
        let userName: String
        let avatarURL: URL
        /// Ordered list of image URLs (one per slide) for this story.
        let mediaURLs: [URL]
        let timestamp: Date
    }
}
