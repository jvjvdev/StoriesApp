import Foundation

extension StoryViewerViewModel {
    struct Model {
        var entries: [StoryFeedEntry] = []
        var currentIndex: Int = 0
        var startingFeedEntryID: String = ""

        var currentEntry: StoryFeedEntry? {
            guard entries.indices.contains(currentIndex) else { return nil }
            return entries[currentIndex]
        }
    }
}
