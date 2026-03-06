import Foundation

protocol StoryContentDataSource: Sendable {
    func loadStories() async throws -> [StoryDTO]
}

struct LocalJSONStoryContentDataSource: StoryContentDataSource {
    let bundle: Bundle
    let fileName: String

    init(bundle: Bundle = .main, fileName: String = "stories") {
        self.bundle = bundle
        self.fileName = fileName
    }

    func loadStories() async throws -> [StoryDTO] {
        guard let url = bundle.url(forResource: fileName, withExtension: "json") else {
            throw StoryDataError.fileNotFound(fileName: fileName)
        }
        return try await Task.detached(priority: .userInitiated) {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([StoryDTO].self, from: data)
        }.value
    }
}

struct RemoteStoryContentDataSource: StoryContentDataSource {
    let apiClient: any StoryContentAPIClient

    init(apiClient: any StoryContentAPIClient) {
        self.apiClient = apiClient
    }

    func loadStories() async throws -> [StoryDTO] {
        try await apiClient.fetchStories()
    }
}

enum StoryDataError: Error, LocalizedError, Equatable {
    case fileNotFound(fileName: String)
    case emptyDataset

    var errorDescription: String? {
        switch self {
        case .fileNotFound(let fileName):
            return "Could not find \(fileName).json."
        case .emptyDataset:
            return "No stories were found."
        }
    }
}
