import Foundation

extension StoriesFeedViewModel {
    struct StoryFeedEntry: Identifiable, Equatable, Sendable {
        let id: String
        let storyID: String
        let pageIndex: Int
        let item: StoryItem
    }
}
