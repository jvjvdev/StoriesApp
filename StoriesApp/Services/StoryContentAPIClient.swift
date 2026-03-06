import Foundation

enum StoryContentAPIError: Error, LocalizedError {
    case notImplemented
    case network(underlying: Error)
    case decoding(underlying: Error)

    var errorDescription: String? {
        switch self {
        case .notImplemented:
            return "API client is not implemented."
        case .network(let underlying):
            return underlying.localizedDescription
        case .decoding(let underlying):
            return underlying.localizedDescription
        }
    }
}

protocol StoryContentAPIClient: Sendable {
    func fetchStories() async throws -> [StoryDTO]
}

struct DefaultStoryContentAPIClient: StoryContentAPIClient {
    func fetchStories() async throws -> [StoryDTO] {
        throw StoryContentAPIError.notImplemented
    }
}
