import Foundation
@testable import StoriesApp

final class MockStoryRepository: StoryRepository {
    var stubbedResult: Result<[StoriesFeedViewModel.StoryContent], Error> = .success([])
    private(set) var loadCallCount = 0

    func loadStoryContent() async throws -> [StoriesFeedViewModel.StoryContent] {
        loadCallCount += 1
        return try stubbedResult.get()
    }
}
