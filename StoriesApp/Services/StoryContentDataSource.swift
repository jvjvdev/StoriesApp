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

    /// Reads and decodes the local JSON file on a background GCD thread to avoid blocking the cooperative thread pool.
    func loadStories() async throws -> [StoryDTO] {
        guard let url = bundle.url(forResource: fileName, withExtension: "json") else {
            throw StoryDataError.fileNotFound(fileName: fileName)
        }
        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    let data = try Data(contentsOf: url)
                    let decoder = JSONDecoder()
                    decoder.dateDecodingStrategy = .iso8601
                    let stories = try decoder.decode([StoryDTO].self, from: data)
                    continuation.resume(returning: stories)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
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
