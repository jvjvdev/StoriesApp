import Foundation

extension StoryListViewModel {
    struct Model {
        var entries: [StoryFeedEntry] = []
        var isLoading = false
        var isEmpty = false
        var errorMessage: String?
        var hasLoadedOnce = false
    }
}
