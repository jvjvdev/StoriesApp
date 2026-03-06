import Foundation

extension StoriesContainer {
    struct StoryFeedEntry: Identifiable, Equatable, Sendable {
        let id: String
        let storyID: String
        let pageIndex: Int
        let item: StoryItem
    }
}
