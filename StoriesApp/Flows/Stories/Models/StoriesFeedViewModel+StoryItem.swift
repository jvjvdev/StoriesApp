import Foundation

extension StoriesFeedViewModel {
    struct StoryItem: Equatable, Sendable {
        let content: StoryContent
        /// Image URL for this slide (one entry in content.mediaURLs).
        let mediaURL: URL
        let isSeen: Bool
        let isLiked: Bool
    }
}
