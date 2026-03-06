import Foundation
@testable import StoriesApp

final class MockStoryStateRepository: StoryStateRepository {
    var stubbedStates: [String: StoriesFeedViewModel.StoryUserState] = [:]
    private(set) var saveCallCount = 0
    private(set) var lastSavedStates: [String: StoriesFeedViewModel.StoryUserState] = [:]

    func loadStates() async -> [String: StoriesFeedViewModel.StoryUserState] {
        stubbedStates
    }

    func save(_ states: [String: StoriesFeedViewModel.StoryUserState]) async {
        saveCallCount += 1
        lastSavedStates = states
    }
}
