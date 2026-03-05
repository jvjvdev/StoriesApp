import Foundation

struct StoryDTO: Decodable, Equatable {
    let id: String
    let userName: String
    let avatarURL: URL
    let mediaURL: URL
    let timestamp: Date
}
