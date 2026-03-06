import Foundation

protocol StoryRepository {
    func loadStoryContent() async throws -> [StoryContent]
}

struct DefaultStoryRepository: StoryRepository {
    let dataSource: StoryContentDataSource

    init(dataSource: StoryContentDataSource) {
        self.dataSource = dataSource
    }

    func loadStoryContent() async throws -> [StoryContent] {
        let dtos = try await dataSource.loadStories()
        guard !dtos.isEmpty else {
            throw StoryDataError.emptyDataset
        }

        return dtos.map {
            StoryContent(
                id: $0.id,
                userName: $0.userName,
                avatarURL: $0.avatarURL,
                mediaURL: $0.mediaURL,
                timestamp: $0.timestamp
            )
        }
    }
}
