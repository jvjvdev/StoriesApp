import Foundation

protocol StoryStateRepository {
    func loadStates() async -> [String: StoriesFeedViewModel.StoryUserState]
    func save(_ states: [String: StoriesFeedViewModel.StoryUserState]) async
}

final class DefaultStoryStateRepository: StoryStateRepository {
    private let dataSource: StoryStateDataSource

    init(dataSource: StoryStateDataSource) {
        self.dataSource = dataSource
    }

    func loadStates() async -> [String: StoriesFeedViewModel.StoryUserState] {
        await dataSource.loadStates()
    }

    func save(_ states: [String: StoriesFeedViewModel.StoryUserState]) async {
        await dataSource.save(states)
    }
}
