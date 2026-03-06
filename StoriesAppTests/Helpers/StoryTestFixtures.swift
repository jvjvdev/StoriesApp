import Foundation
@testable import StoriesApp

enum StoryTestFixtures {

    static func makeStoryContent(
        id: String = "story-1",
        slideCount: Int = 1
    ) -> StoriesFeedViewModel.StoryContent {
        let base = URL(string: "https://example.com/media/\(id)")!
        let urls = (0..<max(1, slideCount)).map { base.appendingPathComponent("\($0).jpg") }
        return StoriesFeedViewModel.StoryContent(
            id: id,
            userName: "User \(id)",
            avatarURL: URL(string: "https://example.com/avatar/\(id).jpg")!,
            mediaURLs: urls,
            timestamp: Date(timeIntervalSince1970: 0)
        )
    }

    static func makeStoryUserState(
        storyID: String,
        isSeen: Bool = false,
        isLiked: Bool = false
    ) -> StoriesFeedViewModel.StoryUserState {
        StoriesFeedViewModel.StoryUserState(storyID: storyID, isSeen: isSeen, isLiked: isLiked, lastSeenAt: nil)
    }

    static func makeStoryDTO(id: String = "dto-1", slideCount: Int = 1) throws -> StoryDTO {
        let mediaURLsJSON: String
        if slideCount == 1 {
            mediaURLsJSON = """
            "mediaURL": "https://example.com/media/\(id)/0.jpg"
            """
        } else {
            let urls = (0..<slideCount)
                .map { "\"https://example.com/media/\(id)/\($0).jpg\"" }
                .joined(separator: ", ")
            mediaURLsJSON = """
            "mediaURLs": [\(urls)]
            """
        }

        let json = """
        {
            "id": "\(id)",
            "userName": "User \(id)",
            "avatarURL": "https://example.com/avatar/\(id).jpg",
            "timestamp": "2024-01-01T00:00:00Z",
            \(mediaURLsJSON)
        }
        """.data(using: .utf8)!

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(StoryDTO.self, from: json)
    }
}
