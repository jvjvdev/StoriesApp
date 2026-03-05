import Foundation

struct StoryContent: Identifiable, Equatable, Sendable {
    let id: String
    let userName: String
    let avatarURL: URL
    let mediaURL: URL
    let timestamp: Date
}
