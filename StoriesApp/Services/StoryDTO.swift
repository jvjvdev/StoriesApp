import Foundation

struct StoryDTO: Decodable, Equatable {
    let id: String
    let userName: String
    let avatarURL: URL
    /// Ordered list of image URLs for this story (multiple slides per bubble).
    let mediaURLs: [URL]
    let timestamp: Date

    enum CodingKeys: String, CodingKey {
        case id, userName, avatarURL, timestamp
        case mediaURL
        case mediaURLs
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        userName = try c.decode(String.self, forKey: .userName)
        avatarURL = try c.decode(URL.self, forKey: .avatarURL)
        timestamp = try c.decode(Date.self, forKey: .timestamp)
        if let urls = try c.decodeIfPresent([URL].self, forKey: .mediaURLs) {
            mediaURLs = urls.isEmpty ? [try c.decode(URL.self, forKey: .mediaURL)] : urls
        } else {
            mediaURLs = [try c.decode(URL.self, forKey: .mediaURL)]
        }
    }
}
