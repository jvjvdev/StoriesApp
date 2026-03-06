import Foundation

protocol StoryRepository {
    func loadStoryContent() async throws -> [StoriesContainer.StoryContent]
}

struct DefaultStoryRepository: StoryRepository {
    let dataSource: StoryContentDataSource

    init(dataSource: StoryContentDataSource) {
        self.dataSource = dataSource
    }

    func loadStoryContent() async throws -> [StoriesContainer.StoryContent] {
        let dtos = try await dataSource.loadStories()
        guard !dtos.isEmpty else {
            throw StoryDataError.emptyDataset
        }

        return dtos.map {
            StoriesContainer.StoryContent(
                id: $0.id,
                userName: $0.userName,
                avatarURL: $0.avatarURL,
                mediaURLs: $0.mediaURLs,
                timestamp: $0.timestamp
            )
        }
    }
}
