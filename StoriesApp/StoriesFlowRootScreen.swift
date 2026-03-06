import SwiftUI

struct StoriesFlowRootScreen: View {
    private let listViewModel: StoryListViewModel

    init() {
        let contentDataSource = LocalJSONStoryContentDataSource()
        let repository = DefaultStoryRepository(dataSource: contentDataSource)
        let defaults = StoriesFlowRootScreen.makeUserDefaults()
        let stateDataSource = UserDefaultsStoryStateDataSource(defaults: defaults)
        let stateRepository = DefaultStoryStateRepository(dataSource: stateDataSource)
        let container = StoriesFeedViewModel(repository: repository, stateStore: stateRepository)
        let prefetcher = URLSessionImagePrefetcher()
        self.listViewModel = StoryListViewModel(feedViewModel: container, imagePrefetcher: prefetcher)
    }

    var body: some View {
        StoryListScreen(viewModel: listViewModel)
    }

    private static func makeUserDefaults() -> UserDefaults {
        let arguments = ProcessInfo.processInfo.arguments
        if let index = arguments.firstIndex(of: "-story-state-suite"),
           arguments.indices.contains(index + 1) {
            let suiteName = arguments[index + 1]
            if let userDefaults = UserDefaults(suiteName: suiteName) {
                return userDefaults
            }
        }

        return .standard
    }
}
