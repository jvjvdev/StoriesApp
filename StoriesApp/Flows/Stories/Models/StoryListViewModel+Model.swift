import Foundation

extension StoryListViewModel {
    struct Model {
        var entries: [StoriesFeedViewModel.StoryFeedEntry] = []
        var isLoading = false
        var isEmpty = false
        var errorMessage: String?
        var hasLoadedOnce = false

        /// One entry per story (first slide) for the bubble rail.
        var bubbleEntries: [StoriesFeedViewModel.StoryFeedEntry] {
            var seen: Set<String> = []
            return entries.filter { seen.insert($0.storyID).inserted }
        }
    }
}
