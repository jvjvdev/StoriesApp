import Foundation
@testable import StoriesApp

struct MockStoryContentDataSource: StoryContentDataSource {
    var stubbedResult: Result<[StoryDTO], Error> = .success([])

    func loadStories() async throws -> [StoryDTO] {
        try stubbedResult.get()
    }
}
